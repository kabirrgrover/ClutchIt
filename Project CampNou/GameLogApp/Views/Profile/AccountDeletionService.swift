//
//  AccountDeletionService.swift
//  CampNou
//
//  Comprehensive account deletion service that removes all user data
//  For App Store compliance - Guideline 5.1.1
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage
import FirebaseFunctions

@MainActor
final class AccountDeletionService {
    static let shared = AccountDeletionService()
    private init() {}
    
    private let db = Firestore.firestore()
    private let storage = Storage.storage()
    private let functions = Functions.functions()
    
    enum DeletionError: LocalizedError {
        case notAuthenticated
        case recentSignInRequired
        case deletionFailed(String)
        case partialDeletion(String)
        
        var errorDescription: String? {
            switch self {
            case .notAuthenticated:
                return "You must be signed in to delete your account."
            case .recentSignInRequired:
                return "For security, please sign out and sign back in, then try deleting your account again."
            case .deletionFailed(let message):
                return "Account deletion failed: \(message)"
            case .partialDeletion(let message):
                return "Account deleted, but some data cleanup may be incomplete: \(message)"
            }
        }
    }
    
    /// Export user data before deletion (GDPR compliance)
    func exportUserData() async throws -> URL {
        guard let user = Auth.auth().currentUser else {
            throw DeletionError.notAuthenticated
        }
        
        let userId = user.uid
        var exportData: [String: Any] = [
            "exportDate": ISO8601DateFormatter().string(from: Date()),
            "userId": userId
        ]
        
        // Export user profile
        do {
            let userDoc = try await db.collection("users").document(userId).getDocument()
            if let userData = userDoc.data() {
                exportData["profile"] = userData
            }
        } catch {
            print("Failed to export profile: \(error)")
        }
        
        // Export diary entries
        do {
            let diaryDocs = try await db.collection("users")
                .document(userId)
                .collection("diary")
                .getDocuments()
            
            exportData["diary"] = diaryDocs.documents.map { $0.data() }
        } catch {
            print("Failed to export diary: \(error)")
        }
        
        // Export lists
        do {
            let listsDocs = try await db.collection("users")
                .document(userId)
                .collection("gameLists")
                .getDocuments()
            
            exportData["lists"] = listsDocs.documents.map { $0.data() }
        } catch {
            print("Failed to export lists: \(error)")
        }
        
        // Export social connections
        do {
            let followingDocs = try await db.collection("users")
                .document(userId)
                .collection("following")
                .getDocuments()
            
            let followersDocs = try await db.collection("users")
                .document(userId)
                .collection("followers")
                .getDocuments()
            
            exportData["social"] = [
                "following": followingDocs.documents.map { $0.data() },
                "followers": followersDocs.documents.map { $0.data() }
            ]
        } catch {
            print("Failed to export social data: \(error)")
        }
        
        // Create JSON file
        let jsonData = try JSONSerialization.data(withJSONObject: exportData, options: .prettyPrinted)
        
        // Save to temporary file
        let tempDir = FileManager.default.temporaryDirectory
        let exportURL = tempDir.appendingPathComponent("ClutchIt_UserData_\(userId)_\(Date().timeIntervalSince1970).json")
        
        try jsonData.write(to: exportURL)
        print("User data exported to: \(exportURL)")
        return exportURL
    }
    
    /// Completely delete user account and all associated data
    func deleteAccount() async throws {
        guard let user = Auth.auth().currentUser else {
            throw DeletionError.notAuthenticated
        }
        
        let userId = user.uid
        print("Starting comprehensive account deletion for user: \(userId)")
        
        var errors: [Error] = []
        
        // Step 1: Clear local data first
        print("Clearing local data...")
        GameStore.shared.detach()
        
        // Step 2: Delete user data via Cloud Function (if available)
        // This handles complex cleanup like removing user from other users' followers/following
        do {
            print("Calling Cloud Function for data cleanup...")
            _ = try await functions.httpsCallable("deleteUserData").call(["userId": userId])
            print("Cloud Function cleanup completed")
        } catch {
            print("Cloud Function cleanup failed (will attempt manual cleanup): \(error)")
            // Continue with manual cleanup
            do {
                try await deleteFirestoreDataManually(userId: userId)
            } catch {
                errors.append(error)
            }
        }
        
        // Step 3: Delete user files from Storage
        do {
            print("Deleting Storage files...")
            await deleteStorageData(for: userId)
        } catch {
            print("Storage deletion error: \(error)")
            errors.append(error)
        }
        
        // Step 4: Clear local cache
        do {
            try await Firestore.firestore().clearPersistence()
        } catch {
            print("Cache clear error (non-critical): \(error)")
        }
        
        // Step 5: Delete Firebase Auth account (must be last)
        do {
            print("Deleting Firebase Auth account...")
            try await user.delete()
            print("Firebase Auth account deleted successfully")
        } catch let authError as NSError {
            print("Auth deletion error: \(authError)")
            
            // Handle specific auth errors
            if authError.domain == "FIRAuthErrorDomain" && authError.code == 17014 {
                throw DeletionError.recentSignInRequired
            } else {
                throw DeletionError.deletionFailed(authError.localizedDescription)
            }
        }
        
        // Report any non-critical errors
        if !errors.isEmpty && errors.count < 3 {
            let errorMessages = errors.map { $0.localizedDescription }.joined(separator: "; ")
            throw DeletionError.partialDeletion(errorMessages)
        } else if errors.count >= 3 {
            let errorMessages = errors.map { $0.localizedDescription }.joined(separator: "; ")
            throw DeletionError.deletionFailed(errorMessages)
        }
        
        print("Account deletion completed successfully")
    }
    
    // MARK: - Private Methods
    
    private func deleteFirestoreDataManually(userId: String) async throws {
        print("Starting manual Firestore cleanup...")
        
        // Delete user document and subcollections
        let userRef = db.collection("users").document(userId)
        
        // List of subcollections to delete
        let subcollections = [
            "diary", "gameLists", "following", "followers", 
            "notifications", "followRequests", "outgoingRequests", 
            "shareRequests", "meta", "blockedUsers"
        ]
        
        // Delete subcollections in batches
        for subcollection in subcollections {
            try await deleteCollection(userRef.collection(subcollection))
        }
        
        // Clean up user references in other collections
        try await cleanupUserReferences(userId: userId)
        
        // Delete main user document
        try await userRef.delete()
        
        print("Manual Firestore cleanup completed")
    }
    
    private func deleteCollection(_ collection: CollectionReference) async throws {
        let batchSize = 100
        var deletedCount = 0
        
        while true {
            let snapshot = try await collection.limit(to: batchSize).getDocuments()
            
            if snapshot.documents.isEmpty {
                break
            }
            
            let batch = db.batch()
            for document in snapshot.documents {
                batch.deleteDocument(document.reference)
            }
            
            try await batch.commit()
            deletedCount += snapshot.documents.count
            
            if snapshot.documents.count < batchSize {
                break
            }
        }
        
        print("Deleted \(deletedCount) documents from \(collection.path)")
    }
    
    private func cleanupUserReferences(userId: String) async throws {
        print("Cleaning up user references...")
        
        // Remove user from other users' following/followers lists
        // This is complex and best handled by Cloud Functions, but we'll do basic cleanup
        
        do {
            // Find users who follow this user
            let followersQuery = try await db.collectionGroup("following")
                .whereField(FieldPath.documentID(), isEqualTo: userId)
                .limit(to: 100)
                .getDocuments()
            
            let batch = db.batch()
            
            for doc in followersQuery.documents {
                // Remove from their following list
                batch.deleteDocument(doc.reference)
                
                // Extract the user ID from the path and remove from this user's followers
                let pathComponents = doc.reference.path.components(separatedBy: "/")
                if pathComponents.count >= 4 {
                    let followerId = pathComponents[1] // users/{followerId}/following/{userId}
                    let followerRef = db.collection("users").document(userId).collection("followers").document(followerId)
                    batch.deleteDocument(followerRef)
                }
            }
            
            if !followersQuery.documents.isEmpty {
                try await batch.commit()
                print("Cleaned up \(followersQuery.documents.count) social connections")
            }
            
        } catch {
            print("Reference cleanup error: \(error)")
            // Don't throw - this is cleanup, not critical
        }
        
        // Remove from shared lists
        do {
            let sharedListsQuery = try await db.collection("sharedLists")
                .whereField("members.\(userId)", isGreaterThan: "")
                .limit(to: 50)
                .getDocuments()
            
            let batch = db.batch()
            
            for doc in sharedListsQuery.documents {
                var data = doc.data()
                if var members = data["members"] as? [String: String] {
                    members.removeValue(forKey: userId)
                    data["members"] = members
                    
                    if members.isEmpty {
                        // Delete the shared list if no members remain
                        batch.deleteDocument(doc.reference)
                    } else {
                        batch.updateData(data, forDocument: doc.reference)
                    }
                }
            }
            
            if !sharedListsQuery.documents.isEmpty {
                try await batch.commit()
                print("Cleaned up \(sharedListsQuery.documents.count) shared lists")
            }
            
        } catch {
            print("Shared lists cleanup error: \(error)")
        }
    }
    
    private func deleteStorageData(for userId: String) async {
        do {
            // Delete profile images
            let profileImagesRef = storage.reference()
                .child("profile_images")
                .child(userId)
            
            let result = try await profileImagesRef.listAll()
            
            // Delete all files in parallel
            await withTaskGroup(of: Void.self) { group in
                for item in result.items {
                    group.addTask {
                        do {
                            try await item.delete()
                            print("Deleted storage file: \(item.name)")
                        } catch {
                            print("Failed to delete storage file \(item.name): \(error)")
                        }
                    }
                }
            }
            
            print("Storage cleanup completed")
            
        } catch {
            print("Storage cleanup error: \(error)")
            // Don't throw - storage cleanup failure shouldn't prevent account deletion
        }
    }
}
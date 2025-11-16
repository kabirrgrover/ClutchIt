//
//  FollowRequestRepository.swift
//  CampNou
//
//  Repository for managing follow requests and user profiles
//  Created: July 14, 2025
//

import Foundation
import Combine
import FirebaseFirestore
import FirebaseAuth

protocol FollowRequestRepository {
    var followRequestsPublisher: AnyPublisher<[FollowRequest], Never> { get }
    var notificationsPublisher: AnyPublisher<[AppNotification], Never> { get }
    
    func sendFollowRequest(to userId: String, userName: String) async throws
    func acceptFollowRequest(_ request: FollowRequest) async throws
    func declineFollowRequest(_ request: FollowRequest) async throws
    func cancelFollowRequest(to userId: String) async throws
    func unfollowUser(_ userId: String) async throws
    
    func fetchUserProfile(_ userId: String) async throws -> UserProfile
    func getFollowStatus(for userId: String) async throws -> FollowStatus
    func markNotificationAsRead(_ notificationId: String) async throws
}

final class FirestoreFollowRequestRepository: FollowRequestRepository {
    private let db = Firestore.firestore()
    private let currentUserId: String
    
    // Publishers
    private let followRequestsSubject = CurrentValueSubject<[FollowRequest], Never>([])
    private let notificationsSubject = CurrentValueSubject<[AppNotification], Never>([])
    
    // Listeners
    private var followRequestsListener: ListenerRegistration?
    private var notificationsListener: ListenerRegistration?
    
    var followRequestsPublisher: AnyPublisher<[FollowRequest], Never> {
        followRequestsSubject.eraseToAnyPublisher()
    }
    
    var notificationsPublisher: AnyPublisher<[AppNotification], Never> {
        notificationsSubject.eraseToAnyPublisher()
    }
    
    init(currentUserId: String) {
        self.currentUserId = currentUserId
        setupListeners()
    }
    
    deinit {
        followRequestsListener?.remove()
        notificationsListener?.remove()
    }
    
    // MARK: - Follow Request Management
    
    func sendFollowRequest(to userId: String, userName: String) async throws {
        let currentUser = Auth.auth().currentUser
        guard let currentUser = currentUser else { throw AuthError.userNotFound }
        
        // Create follow request
        let request = FollowRequest(
            fromUserId: currentUserId,
            fromUserName: currentUser.displayName ?? "Someone",
            fromUserAvatar: currentUser.photoURL?.absoluteString,
            toUserId: userId,
            toUserName: userName
        )
        
        // Save follow request
        let requestData = try Firestore.Encoder().encode(request)
        let requestRef = try await db.collection("followRequests")
            .addDocument(data: requestData)
        
        // Create notification for the target user
        let notification = AppNotification(
            userId: userId,
            type: .followRequest,
            title: "New Follow Request",
            body: "\(currentUser.displayName ?? "Someone") wants to follow you",
            fromUserId: currentUserId,
            fromUserName: currentUser.displayName ?? "Someone",
            fromUserAvatar: currentUser.photoURL?.absoluteString,
            relatedId: requestRef.documentID
        )
        
        let notificationData = try Firestore.Encoder().encode(notification)
        try await db.collection("notifications")
            .addDocument(data: notificationData)
        
        print("✅ Follow request sent to \(userName)")
    }
    
    func acceptFollowRequest(_ request: FollowRequest) async throws {
        // 1. Update request status
        guard let requestId = request.id else { return }
        try await db.collection("followRequests")
            .document(requestId)
            .updateData([
                "status": FollowRequestStatus.accepted.rawValue,
                "respondedAt": Timestamp(date: Date())
            ])
        
        // 2. Add to following/followers (use existing mirror functions)
        let followData: [String: Any] = [
            "displayName": request.fromUserName,
            "avatarURL": request.fromUserAvatar ?? "",
            "followedAt": Timestamp(date: Date())
        ]
        
        // Add requester to my followers
        try await db.collection("users")
            .document(currentUserId)
            .collection("social")
            .document("followers")
            .collection("list")
            .document(request.fromUserId)
            .setData(followData)
        
        // Add me to requester's following
        let myData: [String: Any] = [
            "displayName": request.toUserName,
            "avatarURL": Auth.auth().currentUser?.photoURL?.absoluteString ?? "",
            "followedAt": Timestamp(date: Date())
        ]
        
        try await db.collection("users")
            .document(request.fromUserId)
            .collection("social")
            .document("following")
            .collection("list")
            .document(currentUserId)
            .setData(myData)
        
        // 3. Create acceptance notification
        let notification = AppNotification(
            userId: request.fromUserId,
            type: .followAccepted,
            title: "Follow Request Accepted",
            body: "\(request.toUserName) accepted your follow request",
            fromUserId: currentUserId,
            fromUserName: request.toUserName,
            fromUserAvatar: Auth.auth().currentUser?.photoURL?.absoluteString
        )
        
        let notificationData = try Firestore.Encoder().encode(notification)
        try await db.collection("notifications")
            .addDocument(data: notificationData)
        
        print("✅ Follow request accepted")
    }
    
    func declineFollowRequest(_ request: FollowRequest) async throws {
        guard let requestId = request.id else { return }
        
        try await db.collection("followRequests")
            .document(requestId)
            .updateData([
                "status": FollowRequestStatus.declined.rawValue,
                "respondedAt": Timestamp(date: Date())
            ])
        
        print("✅ Follow request declined")
    }
    
    func cancelFollowRequest(to userId: String) async throws {
        // Find and delete pending request
        let snapshot = try await db.collection("followRequests")
            .whereField("fromUserId", isEqualTo: currentUserId)
            .whereField("toUserId", isEqualTo: userId)
            .whereField("status", isEqualTo: FollowRequestStatus.pending.rawValue)
            .getDocuments()
        
        for document in snapshot.documents {
            try await document.reference.delete()
        }
        
        print("✅ Follow request cancelled")
    }
    
    func unfollowUser(_ userId: String) async throws {
        // Remove from my following
        try await db.collection("users")
            .document(currentUserId)
            .collection("social")
            .document("following")
            .collection("list")
            .document(userId)
            .delete()
        
        // Remove from their followers
        try await db.collection("users")
            .document(userId)
            .collection("social")
            .document("followers")
            .collection("list")
            .document(currentUserId)
            .delete()
        
        print("✅ Unfollowed user")
    }
    
    // MARK: - User Profile
    
    func fetchUserProfile(_ userId: String) async throws -> UserProfile {
        let document = try await db.collection("users")
            .document(userId)
            .collection("meta")
            .document("profile")
            .getDocument()
        
        guard document.exists else {
            throw NSError(domain: "UserProfile", code: 404, 
                         userInfo: [NSLocalizedDescriptionKey: "User profile not found"])
        }
        
        var profile = try document.data(as: UserProfile.self)
        profile.followStatus = try await getFollowStatus(for: userId)
        return profile
    }
    
    func getFollowStatus(for userId: String) async throws -> FollowStatus {
        // Check if I'm following them
        let followingSnapshot = try await db.collection("users")
            .document(currentUserId)
            .collection("social")
            .document("following")
            .collection("list")
            .document(userId)
            .getDocument()
        
        let iAmFollowing = followingSnapshot.exists
        
        // Check if they're following me
        let followerSnapshot = try await db.collection("users")
            .document(currentUserId)
            .collection("social")
            .document("followers")
            .collection("list")
            .document(userId)
            .getDocument()
        
        let theyAreFollowing = followerSnapshot.exists
        
        // Check for pending request from me to them
        let pendingSnapshot = try await db.collection("followRequests")
            .whereField("fromUserId", isEqualTo: currentUserId)
            .whereField("toUserId", isEqualTo: userId)
            .whereField("status", isEqualTo: FollowRequestStatus.pending.rawValue)
            .getDocuments()
        
        let hasPendingRequest = !pendingSnapshot.documents.isEmpty
        
        // Determine status
        if iAmFollowing && theyAreFollowing {
            return .mutualFollow
        } else if iAmFollowing {
            return .following
        } else if theyAreFollowing {
            return .followsYou
        } else if hasPendingRequest {
            return .requestSent
        } else {
            return .notFollowing
        }
    }
    
    func markNotificationAsRead(_ notificationId: String) async throws {
        try await db.collection("notifications")
            .document(notificationId)
            .updateData(["isRead": true])
    }
    
    // MARK: - Private Methods
    
    private func setupListeners() {
        // Listen for follow requests TO me
        followRequestsListener = db.collection("followRequests")
            .whereField("toUserId", isEqualTo: currentUserId)
            .whereField("status", isEqualTo: FollowRequestStatus.pending.rawValue)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, _ in
                let requests = snapshot?.documents.compactMap {
                    try? $0.data(as: FollowRequest.self)
                } ?? []
                self?.followRequestsSubject.send(requests)
            }
        
        // Listen for notifications
        notificationsListener = db.collection("notifications")
            .whereField("userId", isEqualTo: currentUserId)
            .order(by: "createdAt", descending: true)
            .limit(to: 50)
            .addSnapshotListener { [weak self] snapshot, _ in
                let notifications = snapshot?.documents.compactMap {
                    try? $0.data(as: AppNotification.self)
                } ?? []
                self?.notificationsSubject.send(notifications)
            }
    }
}

enum AuthError: Error {
    case userNotFound
}
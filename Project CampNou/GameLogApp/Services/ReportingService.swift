//
//  ReportingService.swift
//  CampNou
//
//  Content reporting and moderation service
//  Created for App Store compliance - User safety and content moderation
//

import Foundation
import FirebaseFirestore
import FirebaseAuth
import Combine

@MainActor
final class ReportingService: ObservableObject {
    static let shared = ReportingService()
    private init() {}
    
    private let db = Firestore.firestore()
    
    // MARK: - Published State
    @Published private(set) var isLoading = false
    @Published private(set) var blockedUsers: Set<String> = []
    
    enum ReportingError: LocalizedError {
        case notAuthenticated
        case cannotReportSelf
        case alreadyReported
        case reportFailed(String)
        case blockFailed(String)
        
        var errorDescription: String? {
            switch self {
            case .notAuthenticated:
                return "You must be signed in to report content"
            case .cannotReportSelf:
                return "You cannot report your own content"
            case .alreadyReported:
                return "You have already reported this content"
            case .reportFailed(let message):
                return "Failed to submit report: \(message)"
            case .blockFailed(let message):
                return "Failed to block user: \(message)"
            }
        }
    }
    
    // MARK: - Report Content
    
    /// Report a user's profile or behavior
    func reportUser(
        _ userId: String,
        userDisplayName: String,
        reportType: ReportType,
        details: String
    ) async throws {
        try await reportContent(
            userId: userId,
            userDisplayName: userDisplayName,
            contentType: .user,
            contentId: userId, // User ID is the content ID for user reports
            reportType: reportType,
            details: details
        )
    }
    
    /// Report a diary entry
    func reportDiaryEntry(
        _ entry: LoggedGame,
        reportType: ReportType,
        details: String
    ) async throws {
        try await reportContent(
            userId: entry.authorUid,
            userDisplayName: entry.authorName,
            contentType: .diaryEntry,
            contentId: entry.id.uuidString,
            reportType: reportType,
            details: details
        )
    }
    
    /// Report a comment
    func reportComment(
        _ comment: Comment,
        reportType: ReportType,
        details: String
    ) async throws {
        try await reportContent(
            userId: comment.authorID,
            userDisplayName: comment.authorName,
            contentType: .comment,
            contentId: comment.id ?? "",
            reportType: reportType,
            details: details
        )
    }
    
    /// Generic content reporting method
    private func reportContent(
        userId: String,
        userDisplayName: String,
        contentType: ReportableContentType,
        contentId: String,
        reportType: ReportType,
        details: String
    ) async throws {
        guard let currentUser = Auth.auth().currentUser else {
            throw ReportingError.notAuthenticated
        }
        
        guard currentUser.uid != userId else {
            throw ReportingError.cannotReportSelf
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Check if user has already reported this content
            let existingReports = try await db.collection("reports")
                .whereField("reporterId", isEqualTo: currentUser.uid)
                .whereField("contentId", isEqualTo: contentId)
                .whereField("contentType", isEqualTo: contentType.rawValue)
                .getDocuments()
            
            if !existingReports.isEmpty {
                throw ReportingError.alreadyReported
            }
            
            // Create the report
            let report = ContentReport(
                reporterId: currentUser.uid,
                reporterName: currentUser.displayName ?? "Someone",
                reportedUserId: userId,
                reportedUserName: userDisplayName,
                contentType: contentType,
                contentId: contentId,
                reportType: reportType,
                details: details
            )
            
            // Save to Firestore
            try db.collection("reports").addDocument(from: report)
            
            print("Report submitted successfully for \(contentType.rawValue): \(contentId)")
            
        } catch {
            print("Failed to submit report: \(error)")
            throw ReportingError.reportFailed(error.localizedDescription)
        }
    }
    
    // MARK: - Block User
    
    /// Block a user - prevents seeing their content
    func blockUser(_ userId: String, userDisplayName: String, reason: String? = nil) async throws {
        guard let currentUser = Auth.auth().currentUser else {
            throw ReportingError.notAuthenticated
        }
        
        guard currentUser.uid != userId else {
            throw ReportingError.cannotReportSelf
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            let blockedUser = BlockedUser(
                blockedUserId: userId,
                blockedUserName: userDisplayName,
                reason: reason
            )
            
            // Save to user's blocked users collection
            try await db.collection("users")
                .document(currentUser.uid)
                .collection("blockedUsers")
                .document(userId)
                .setData(from: blockedUser)
            
            // Update local state
            blockedUsers.insert(userId)
            
            print("Successfully blocked user: \(userDisplayName)")
            
        } catch {
            print("Failed to block user: \(error)")
            throw ReportingError.blockFailed(error.localizedDescription)
        }
    }
    
    /// Unblock a user
    func unblockUser(_ userId: String) async throws {
        guard let currentUser = Auth.auth().currentUser else {
            throw ReportingError.notAuthenticated
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await db.collection("users")
                .document(currentUser.uid)
                .collection("blockedUsers")
                .document(userId)
                .delete()
            
            // Update local state
            blockedUsers.remove(userId)
            
            print("Successfully unblocked user: \(userId)")
            
        } catch {
            print("Failed to unblock user: \(error)")
            throw ReportingError.blockFailed(error.localizedDescription)
        }
    }
    
    /// Check if a user is blocked
    func isUserBlocked(_ userId: String) -> Bool {
        return blockedUsers.contains(userId)
    }
    
    // MARK: - Load Blocked Users
    
    /// Load the current user's blocked users list
    func loadBlockedUsers() async {
        guard let currentUser = Auth.auth().currentUser else { return }
        
        do {
            let snapshot = try await db.collection("users")
                .document(currentUser.uid)
                .collection("blockedUsers")
                .getDocuments()
            
            let blockedUserIds = Set(snapshot.documents.map { $0.documentID })
            
            await MainActor.run {
                self.blockedUsers = blockedUserIds
            }
            
            print("Loaded \(blockedUserIds.count) blocked users")
            
        } catch {
            print("Failed to load blocked users: \(error)")
        }
    }
    
    // MARK: - Content Filtering
    
    /// Filter out content from blocked users
    func filterBlockedContent<T: Identifiable>(
        _ items: [T],
        getUserId: (T) -> String?
    ) -> [T] {
        return items.filter { item in
            guard let userId = getUserId(item) else { return true }
            return !isUserBlocked(userId)
        }
    }
    
    /// Filter diary entries from blocked users
    func filterBlockedEntries(_ entries: [LoggedGame]) -> [LoggedGame] {
        return filterBlockedContent(entries) { $0.authorUid }
    }
    
    /// Filter comments from blocked users
    func filterBlockedComments(_ comments: [Comment]) -> [Comment] {
        return filterBlockedContent(comments) { $0.authorID }
    }
}

// MARK: - Content Guidelines

extension ReportingService {
    /// Community guidelines text for terms of service
    static let communityGuidelines = """
    Our Community Guidelines:
    
    • Be respectful: Treat others with kindness and respect
    • No harassment: Bullying, intimidation, or targeted harassment is not allowed
    • No hate speech: Content that attacks people based on identity is prohibited
    • No spam: Don't post repetitive or unwanted promotional content  
    • No inappropriate content: Sexual content, nudity, or other inappropriate material is not allowed
    • No violence: Threats, violence, or encouraging self-harm is prohibited
    • Strong language: Casual profanity in sports commentary is acceptable, but not when directed at users
    
    Violations of these guidelines may result in content removal, account suspension, or permanent ban.
    """
    
    /// Check if content contains excessive profanity (basic filter)
    static func containsExcessiveProfanity(_ text: String) -> Bool {
        let lowercased = text.lowercased()
        
        // Define extreme/targeted profanity that should be flagged
        let extremeWords = [
            // Add specific words that are always inappropriate
            // This is a basic implementation - you might want a more sophisticated filter
        ]
        
        // Count regular profanity
        let commonProfanity = ["fuck", "shit", "damn", "ass", "bitch"]
        let profanityCount = commonProfanity.reduce(0) { count, word in
            count + lowercased.components(separatedBy: word).count - 1
        }
        
        // Flag if there's extreme words or excessive regular profanity
        let hasExtremeWords = extremeWords.contains { lowercased.contains($0) }
        let hasExcessiveProfanity = profanityCount > 3 // More than 3 instances
        
        return hasExtremeWords || hasExcessiveProfanity
    }
}
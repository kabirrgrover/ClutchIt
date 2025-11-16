//
//  NotificationsViewModel.swift
//  CampNou
//
//  View model for notifications
//  Created: July 15, 2025
//

import Foundation
import Combine
import FirebaseAuth

@MainActor
final class NotificationsViewModel: ObservableObject {
    @Published var followRequests: [FollowRequest] = []
    @Published var otherNotifications: [AppNotification] = []
    
    private var followRequestRepo: FollowRequestRepository?
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        if let uid = Auth.auth().currentUser?.uid {
            followRequestRepo = FirestoreFollowRequestRepository(currentUserId: uid)
        }
    }
    
    // MARK: - Setup
    func subscribe() {
        guard let repo = followRequestRepo else { return }
        
        // Clear existing subscriptions
        cancellables.removeAll()
        
        // Follow requests
        repo.followRequestsPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: &$followRequests)
        
        // Other notifications (excluding follow requests)
        repo.notificationsPublisher
            .receive(on: DispatchQueue.main)
            .map { notes in
                notes.filter { $0.type != .followRequest }
            }
            .assign(to: &$otherNotifications)
    }
    
    // MARK: - Actions
    func acceptFollowRequest(_ request: FollowRequest) async {
        do {
            try await followRequestRepo?.acceptFollowRequest(request)
            followRequests.removeAll { $0.id == request.id }
        } catch {
            print("Failed to accept follow request: \(error)")
        }
    }
    
    func declineFollowRequest(_ request: FollowRequest) async {
        do {
            try await followRequestRepo?.declineFollowRequest(request)
            followRequests.removeAll { $0.id == request.id }
        } catch {
            print("Failed to decline follow request: \(error)")
        }
    }
    
    func fetchUserProfile(_ userId: String) async throws -> UserProfile {
        guard let repo = followRequestRepo else {
            throw NSError(domain: "NotificationsViewModel", code: 0, userInfo: [NSLocalizedDescriptionKey: "Repository unavailable"])
        }
        return try await repo.fetchUserProfile(userId)
    }
    
    func markAsRead(_ notification: AppNotification) async throws {
        guard let repo = followRequestRepo, let notifID = notification.id else { return }
        
        try await repo.markNotificationAsRead(notifID)
        otherNotifications.removeAll { $0.id == notifID }
    }
    
    func markAllAsRead() async {
        for notification in otherNotifications where !notification.isRead {
            try? await markAsRead(notification)
        }
    }
}
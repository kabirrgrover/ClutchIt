//
//  NotificationsComponents.swift
//  CampNou
//
//  Shared components for notifications
//  Created: July 15, 2025
//

import SwiftUI

// MARK: - Notifications Section View
struct NotificationsSectionView: View {
    let notifications: [AppNotification]
    let onTapNotification: (AppNotification) async -> Void
    let onMarkAsRead: (AppNotification) async throws -> Void
    
    var body: some View {
        if !notifications.isEmpty {
            Section("Recent Activity") {
                ForEach(notifications) { notification in
                    NotificationRow(
                        notification: notification,
                        onTap: { await onTapNotification(notification) }
                    )
                    .listRowBackground(Color.backgroundPrimary)
                    .onAppear {
                        Task {
                            try? await onMarkAsRead(notification)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Notification Row
struct NotificationRow: View {
    let notification: AppNotification
    let onTap: () async -> Void
    
    var body: some View {
        Button {
            Task { await onTap() }
        } label: {
            HStack(spacing: 12) {
                // Notification icon
                Image(systemName: notificationIcon(for: notification.type))
                    .font(.title2)
                    .foregroundColor(notificationColor(for: notification.type))
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(notificationColor(for: notification.type).opacity(0.1))
                    )
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(notification.title)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(notification.body)
                        .font(.subheadline)
                        .foregroundColor(.indicatorInactive)
                    
                    Text(notification.createdAt.dateValue(), style: .relative)
                        .font(.caption)
                        .foregroundColor(.indicatorInactive)
                }
                
                Spacer()
                
                // Unread indicator
                if !notification.isRead {
                    Circle()
                        .fill(Color.brandBlue)
                        .frame(width: 8, height: 8)
                }
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.indicatorInactive)
                    .font(.caption)
            }
        }
        .buttonStyle(.plain)
        .padding(.vertical, 8)
    }
    
    private func notificationIcon(for type: NotificationType) -> String {
        switch type {
        case .followRequest: return "person.badge.plus"
        case .followAccepted: return "person.badge.checkmark"
        case .newFollower: return "person.crop.circle.fill"
        case .shareRequest: return "person.2.badge.plus"
        }
    }
    
    private func notificationColor(for type: NotificationType) -> Color {
        switch type {
        case .followRequest: return .brandBlue
        case .followAccepted: return .green
        case .newFollower: return .brandBlue
        case .shareRequest: return .purple
        }
    }
}

// MARK: - Empty State View
struct NotificationsEmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "bell.slash")
                .font(.system(size: 60))
                .foregroundColor(.indicatorInactive)
            
            VStack(spacing: 8) {
                Text("You're All Caught Up!")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Text("New notifications will appear here when you receive follow requests, shares, or other activity.")
                    .font(.body)
                    .foregroundColor(.indicatorInactive)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
}

// MARK: - Toolbar Content
struct NotificationsToolbarContent: ToolbarContent {
    let hasNotifications: Bool
    let onClose: () -> Void
    let onMarkAllRead: () async -> Void
    
    var body: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Close", action: onClose)
                .foregroundColor(.white)
        }
        
        if hasNotifications {
            ToolbarItem(placement: .primaryAction) {
                Button("Mark All Read") {
                    Task { await onMarkAllRead() }
                }
                .font(.subheadline)
                .foregroundColor(.brandBlue)
            }
        }
    }
}

// MARK: - User Profile Sheet
struct UserProfileSheet: View {
    let user: UserProfile
    let hasFollowRequest: Bool
    let onAcceptRequest: (FollowRequest) async -> Void
    let onDeclineRequest: (FollowRequest) async -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        NavigationView {
            UserProfileView(
                userProfile: user,
                showFollowRequestBar: hasFollowRequest,
                onAcceptRequest: onAcceptRequest,
                onDeclineRequest: onDeclineRequest
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", action: onDismiss)
                        .foregroundColor(.white)
                }
            }
        }
    }
}
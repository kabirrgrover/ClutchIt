//
//  BlockedUsersView.swift
//  CampNou
//
//  Manages blocked users list - accessible from user profile
//  Created: September 3, 2025
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct BlockedUsersView: View {
    @StateObject private var reportingService = ReportingService.shared
    @State private var blockedUsersList: [BlockedUser] = []
    @State private var isLoading = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Loading blocked users...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if blockedUsersList.isEmpty {
                    ContentUnavailableView(
                        "No Blocked Users",
                        systemImage: "person.crop.circle.badge.checkmark",
                        description: Text("Users you block will appear here. You can unblock them at any time.")
                    )
                    .foregroundColor(.white)
                } else {
                    List {
                        ForEach(blockedUsersList) { blockedUser in
                            BlockedUserRow(
                                blockedUser: blockedUser,
                                onUnblock: { user in
                                    Task {
                                        await unblockUser(user)
                                    }
                                }
                            )
                            .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Blocked Users")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .background(Color.backgroundPrimary)
            .task {
                await loadBlockedUsers()
            }
            .refreshable {
                await loadBlockedUsers()
            }
        }
    }
    
    private func loadBlockedUsers() async {
        guard let currentUserId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            let snapshot = try await Firestore.firestore()
                .collection("users")
                .document(currentUserId)
                .collection("blockedUsers")
                .order(by: "blockedAt", descending: true)
                .getDocuments()
            
            let blocked = snapshot.documents.compactMap { doc -> BlockedUser? in
                try? doc.data(as: BlockedUser.self)
            }
            
            await MainActor.run {
                self.blockedUsersList = blocked
            }
        } catch {
            print("Failed to load blocked users: \(error)")
        }
    }
    
    private func unblockUser(_ blockedUser: BlockedUser) async {
        do {
            try await reportingService.unblockUser(blockedUser.blockedUserId)
            await loadBlockedUsers() // Refresh the list
            
            // Refresh feed content filtering
            GameStore.shared.refreshContentFiltering()
        } catch {
            print("Failed to unblock user: \(error)")
        }
    }
}

// MARK: - BlockedUserRow Component
private struct BlockedUserRow: View {
    let blockedUser: BlockedUser
    let onUnblock: (BlockedUser) -> Void
    @State private var isUnblocking = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar placeholder
            Circle()
                .fill(Color.indicatorInactive.opacity(0.3))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "person.crop.circle.badge.xmark")
                        .foregroundColor(.indicatorInactive)
                        .font(.title3)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(blockedUser.blockedUserName)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text("Blocked \(blockedUser.blockedAt.dateValue(), style: .relative)")
                    .font(.caption)
                    .foregroundColor(.indicatorInactive)
                
                if let reason = blockedUser.reason, !reason.isEmpty {
                    Text(reason)
                        .font(.caption)
                        .foregroundColor(.indicatorInactive)
                        .italic()
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            Button {
                isUnblocking = true
                onUnblock(blockedUser)
                // Note: isUnblocking will be reset when the view refreshes
            } label: {
                HStack(spacing: 6) {
                    if isUnblocking {
                        ProgressView()
                            .scaleEffect(0.8)
                            .tint(.green)
                    } else {
                        Image(systemName: "person.crop.circle.badge.checkmark")
                            .font(.system(size: 16))
                        Text("Unblock")
                            .font(.subheadline.weight(.medium))
                    }
                }
                .foregroundColor(.green)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.green.opacity(0.5), lineWidth: 1)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.green.opacity(0.1))
                        )
                )
            }
            .buttonStyle(.plain)
            .disabled(isUnblocking)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

#if DEBUG
struct BlockedUsersView_Previews: PreviewProvider {
    static var previews: some View {
        BlockedUsersView()
            .preferredColorScheme(.dark)
    }
}
#endif
//
//  ShareListView.swift
//  CampNou
//
//  Interface for sharing lists with friends
//  Created: 13 Jul 2025
//
import SwiftUI
import FirebaseFirestore

struct ShareListView: View {
    let list: GameList
    @Binding var isPresented: Bool
    
    @StateObject private var store = GameStore.shared
    @State private var selectedFriends: Set<String> = []
    @State private var selectedPermission: SharePermission = .view
    @State private var message = ""
    @State private var isSharing = false
    @State private var showSuccessAlert = false
    @State private var shareCount = 0
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // List preview
                    listPreview
                    
                    // Permission selector
                    permissionSection
                    
                    // Message section
                    messageSection
                    
                    // Friends selector
                    friendsSection
                }
                .padding()
            }
            .navigationTitle("Share List")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.backgroundPrimary.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    if isSharing {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Button("Share") {
                            Task { await shareList() }
                        }
                        .disabled(selectedFriends.isEmpty)
                    }
                }
            }
            .alert("List Shared Successfully!", isPresented: $showSuccessAlert) {
                Button("OK") {
                    isPresented = false
                }
            } message: {
                Text("Your list was shared with \(shareCount) friend\(shareCount == 1 ? "" : "s").")
            }
        }
    }
    
    // MARK: - List Preview
    private var listPreview: some View {
        VStack(spacing: 12) {
            if let coverImage = list.coverImage {
                RealCoverImageView(coverImage: coverImage, cornerRadius: 12)
                    .frame(height: 100)
                    .frame(maxWidth: .infinity)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.indicatorInactive.opacity(0.2))
                    .frame(height: 100)
                    .overlay(
                        Image(systemName: list.placeholderIcon)
                            .font(.largeTitle)
                            .foregroundColor(.brandBlue)
                    )
            }
            
            Text(list.title)
                .font(.headline.bold())
                .foregroundColor(.white)
            
            Text("\(list.games.count) games")
                .font(.caption)
                .foregroundColor(.indicatorInactive)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.indicatorInactive.opacity(0.1))
        )
    }
    
    // MARK: - Permission Section
    private var permissionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Permission Level")
                .font(.headline)
                .foregroundColor(.white)
            
            VStack(spacing: 8) {
                ForEach(SharePermission.allCases, id: \.self) { permission in
                    PermissionRow(
                        permission: permission,
                        isSelected: selectedPermission == permission
                    ) {
                        selectedPermission = permission
                    }
                }
            }
        }
    }
    
    // MARK: - Message Section
    private var messageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Message (Optional)")
                .font(.headline)
                .foregroundColor(.white)
            
            TextEditor(text: $message)
                .frame(minHeight: 80)
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.indicatorInactive.opacity(0.2))
                )
                .foregroundColor(.white)
        }
    }
    
    // MARK: - Friends Section
    private var friendsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Share With")
                .font(.headline)
                .foregroundColor(.white)
            
            if store.following.isEmpty {
                ContentUnavailableView(
                    "No Friends to Share With",
                    systemImage: "person.2",
                    description: Text("Follow some friends first to share lists with them.")
                )
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(store.following) { friend in
                        FriendRow(
                            friend: friend,
                            isSelected: selectedFriends.contains(friend.id ?? "")
                        ) {
                            toggleFriendSelection(friend)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Actions
    private func toggleFriendSelection(_ friend: UserLite) {
        guard let friendId = friend.id else { return }
        
        if selectedFriends.contains(friendId) {
            selectedFriends.remove(friendId)
        } else {
            selectedFriends.insert(friendId)
        }
    }
    
    private func shareList() async {
        guard !selectedFriends.isEmpty else { return }
        
        isSharing = true
        defer { isSharing = false }
        
        var successCount = 0
        
        for friendId in selectedFriends {
            if let friend = store.following.first(where: { $0.id == friendId }) {
                await store.shareList(
                    list,
                    with: friend,
                    permission: selectedPermission,
                    message: message.isEmpty ? nil : message
                )
                successCount += 1
            }
        }
        
        shareCount = successCount
        showSuccessAlert = true
    }
}

// MARK: - Permission Row
private struct PermissionRow: View {
    let permission: SharePermission
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .brandBlue : .indicatorInactive)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(permission.displayName)
                        .font(.body.weight(.medium))
                        .foregroundColor(.white)
                    
                    Text(permission.description)
                        .font(.caption)
                        .foregroundColor(.indicatorInactive)
                }
                
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.brandBlue.opacity(0.2) : Color.indicatorInactive.opacity(0.1))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Friend Row
private struct FriendRow: View {
    let friend: UserLite
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: friend.avatarURL ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .foregroundColor(.indicatorInactive)
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
                
                Text(friend.displayName)
                    .font(.body.weight(.medium))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .brandBlue : .indicatorInactive)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.brandBlue.opacity(0.2) : Color.indicatorInactive.opacity(0.1))
            )
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
struct ShareListView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleList = GameList(title: "My Favorite Games", placeholderIcon: "star.fill")
        let sampleFriends = [
            UserLite(id: "1", displayName: "John Doe", avatarURL: nil, followedAt: Timestamp(date: Date())),
            UserLite(id: "2", displayName: "Jane Smith", avatarURL: nil, followedAt: Timestamp(date: Date()))
        ]
        
        GameStore.shared.seedDemoSocial(following: sampleFriends, followers: [])
        
        return ShareListView(list: sampleList, isPresented: .constant(true))
            .preferredColorScheme(.dark)
    }
}
#endif
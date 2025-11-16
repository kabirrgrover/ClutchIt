//
//  SharedListDetailView.swift
//  CampNou
//
//  Simplified detail view for shared lists - integrates with enhanced ListsView
//  Created: 13 Jul 2025
//
import SwiftUI

struct SharedListDetailView: View {
    let sharedList: SharedList
    @Environment(\.dismiss) private var dismiss
    @StateObject private var store = GameStore.shared
    
    private var canEdit: Bool {
        sharedList.permission == .edit || sharedList.permission == .admin
    }
    
    var body: some View {
        List {
            // List info section
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        if let coverImage = sharedList.listSnapshot.coverImage {
                            RealCoverImageView(coverImage: coverImage, cornerRadius: 12)
                                .frame(width: 80, height: 80)
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.indicatorInactive.opacity(0.3))
                                .frame(width: 80, height: 80)
                                .overlay(
                                    Image(systemName: sharedList.listSnapshot.placeholderIcon)
                                        .font(.largeTitle)
                                        .foregroundColor(.brandBlue)
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(sharedList.listSnapshot.title)
                                .font(.title2.bold())
                                .foregroundColor(.white)
                            
                            Text("by \(sharedList.ownerName)")
                                .font(.subheadline)
                                .foregroundColor(.indicatorInactive)
                            
                            HStack {
                                Image(systemName: permissionIcon(for: sharedList.permission))
                                    .foregroundColor(.brandBlue)
                                
                                Text(sharedList.permission.displayName)
                                    .font(.caption)
                                    .foregroundColor(.indicatorInactive)
                            }
                        }
                        
                        Spacer()
                    }
                }
                .padding(.vertical, 8)
            }
            
            // Games in the list
            Section("Games (\(sharedList.listSnapshot.games.count))") {
                if sharedList.listSnapshot.games.isEmpty {
                    Text("No games in this list.")
                        .foregroundColor(.indicatorInactive)
                } else {
                    ForEach(sharedList.listSnapshot.games) { game in
                        SharedGameRow(game: game, canEdit: canEdit)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.backgroundPrimary)
        .navigationTitle("Shared List")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    if sharedList.permission == .admin {
                        Button {
                            // TODO: Re-share this list
                            print("Re-share list")
                        } label: {
                            Label("Share Again", systemImage: "square.and.arrow.up")
                        }
                    }
                    
                    Button(role: .destructive) {
                        Task {
                            await store.removeSharedList(sharedList)
                            dismiss()
                        }
                    } label: {
                        Label("Remove from My Lists", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    private func permissionIcon(for permission: SharePermission) -> String {
        switch permission {
        case .view: return "eye"
        case .edit: return "pencil"
        case .admin: return "crown"
        }
    }
}

// MARK: - Shared Game Row
private struct SharedGameRow: View {
    let game: LoggedGame
    let canEdit: Bool
    
    private static let df: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()
    
    private var iconName: String {
        switch game.game.sport {
        case .formulaOne: return "car.fill"
        case .americanFootball: return "americanfootball.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .background(Circle().fill(Color.indicatorInactive.opacity(0.3)))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(game.game.formattedTitle)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text("Added by \(game.authorName)")
                    .font(.caption)
                    .foregroundColor(.indicatorInactive)
                
                Text(Self.df.string(from: game.watchedAt))
                    .font(.caption)
                    .foregroundColor(.indicatorInactive)
            }
            
            Spacer()
            
            // Rating stars (read-only for shared lists)
            HStack(spacing: 2) {
                ForEach(1...5, id: \.self) { idx in
                    Image(systemName: idx <= game.rating ? "star.fill" : "star")
                        .font(.system(size: 14))
                        .foregroundColor(idx <= game.rating ? .brandBlue : .indicatorInactive)
                }
            }
            .opacity(0.8)
        }
        .padding(.vertical, 8)
    }
}

#if DEBUG
struct SharedListDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleGame = LoggedGame(
            game: Game.demoF1,
            rating: 4,
            watchedAt: .now,
            authorUid: "user123",
            authorName: "John Doe"
        )
        
        let sampleList = GameList(
            title: "John's Favorite Races",
            placeholderIcon: "star.fill",
            games: [sampleGame]
        )
        
        let sharedList = SharedList(
            originalListId: sampleList.id.uuidString,
            ownerId: "user123",
            ownerName: "John Doe",
            sharedWithId: "currentUser",
            permission: .edit,
            listSnapshot: sampleList
        )
        
        return NavigationStack {
            SharedListDetailView(sharedList: sharedList)
        }
        .preferredColorScheme(.dark)
    }
}
#endif
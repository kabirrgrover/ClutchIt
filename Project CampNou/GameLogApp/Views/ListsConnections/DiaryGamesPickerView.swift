//
//  DiaryGamesPickerView.swift
//  CampNou
//
//  Sheet for selecting games from the user's diary to add to a list.
//
import SwiftUI

struct DiaryGamesPickerView: View {
    @Binding var isPresented: Bool
    @Binding var selectedGames: [LoggedGame]
    
    @StateObject private var store = GameStore.shared
    @State private var searchText = ""
    
    private var filteredDiary: [LoggedGame] {
        if searchText.isEmpty {
            return store.diary
        } else {
            return store.diary.filter { entry in
                entry.game.formattedTitle.localizedCaseInsensitiveContains(searchText) ||
                entry.game.sport.displayName.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.indicatorInactive)
                    
                    TextField("Search your diary...", text: $searchText)
                        .foregroundColor(.white)
                        .tint(.brandBlue)
                }
                .padding()
                .background(Color.indicatorInactive.opacity(0.2))
                .cornerRadius(12)
                .padding()
                
                // Games list
                if filteredDiary.isEmpty {
                    ContentUnavailableView(
                        searchText.isEmpty ? "No games in diary" : "No matching games",
                        systemImage: searchText.isEmpty ? "book" : "magnifyingglass",
                        description: Text(searchText.isEmpty ? 
                            "Add games to your diary first to organize them into lists" :
                            "Try a different search term"
                        )
                    )
                    .foregroundColor(.indicatorInactive)
                } else {
                    List {
                        ForEach(filteredDiary) { entry in
                            DiaryGameRow(
                                entry: entry,
                                isSelected: selectedGames.contains { $0.id == entry.id }
                            ) {
                                toggleSelection(for: entry)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Select Games")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.backgroundPrimary.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        isPresented = false
                    }
                    .foregroundColor(.brandBlue)
                }
            }
        }
    }
    
    private func toggleSelection(for entry: LoggedGame) {
        if let index = selectedGames.firstIndex(where: { $0.id == entry.id }) {
            selectedGames.remove(at: index)
        } else {
            selectedGames.append(entry)
        }
    }
}

// MARK: - Diary Game Row
fileprivate struct DiaryGameRow: View {
    let entry: LoggedGame
    let isSelected: Bool
    let onTap: () -> Void
    
    private static let df: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()
    
    private var iconName: String {
        switch entry.game.sport {
        case .formulaOne: return "car.fill"
        case .americanFootball: return "football.fill"
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Sport icon
                Image(systemName: iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.brandBlue)
                    .background(
                        Circle()
                            .fill(Color.indicatorInactive.opacity(0.2))
                            .frame(width: 50, height: 50)
                    )
                
                // Game info
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.game.formattedTitle)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    Text(Self.df.string(from: entry.watchedAt))
                        .font(.caption)
                        .foregroundColor(.indicatorInactive)
                    
                    // Rating stars
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { idx in
                            Image(systemName: idx <= entry.rating ? "star.fill" : "star")
                                .font(.system(size: 12))
                                .foregroundColor(idx <= entry.rating ? .brandBlue : .indicatorInactive)
                        }
                    }
                }
                
                Spacer()
                
                // Selection indicator
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(isSelected ? .brandBlue : .indicatorInactive)
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.backgroundPrimary)
    }
}

#if DEBUG
struct DiaryGamesPickerView_Previews: PreviewProvider {
    static var previews: some View {
        DiaryGamesPickerView(
            isPresented: .constant(true),
            selectedGames: .constant([])
        )
        .preferredColorScheme(.dark)
        .onAppear {
            // Seed some demo diary entries
            let entry1 = LoggedGame(game: Game.demoF1, rating: 4, watchedAt: .now)
            let entry2 = LoggedGame(game: Game.demoNFL, rating: 5, watchedAt: .now)
            GameStore.shared.seedDemoDiary(entries: [entry1, entry2])
        }
    }
}
#endif
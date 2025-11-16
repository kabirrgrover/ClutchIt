import SwiftUI
import FirebaseAuth

// MARK: - User Profile View
struct UserProfileView: View {
    let userId: String
    let userName: String
    let avatarURL: String?
    
    @StateObject private var viewModel: UserProfileViewModel
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var gameStore: GameStore
    
    init(userId: String, userName: String, avatarURL: String? = nil) {
        self.userId = userId
        self.userName = userName
        self.avatarURL = avatarURL
        self._viewModel = StateObject(wrappedValue: UserProfileViewModel(userId: userId))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    ProfileHeader(
                        userName: userName,
                        avatarURL: avatarURL,
                        followersCount: viewModel.followersCount,
                        followingCount: viewModel.followingCount,
                        isFollowing: viewModel.isFollowing,
                        isCurrentUser: viewModel.isCurrentUser,
                        onFollowTap: {
                            Task {
                                await viewModel.toggleFollow(userName: userName, avatarURL: avatarURL)
                            }
                        }
                    )
                    
                    // Stats Section
                    StatsSection(
                        totalGames: viewModel.userDiary.count,
                        averageRating: viewModel.averageRating,
                        favoriteGenre: viewModel.favoriteGenre
                    )
                    
                    // Recent Activity
                    if !viewModel.userDiary.isEmpty {
                        RecentActivitySection(diary: Array(viewModel.userDiary.prefix(5)))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Color.backgroundPrimary.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .task {
            await viewModel.loadUserData()
        }
    }
}

// MARK: - Profile Header
struct ProfileHeader: View {
    let userName: String
    let avatarURL: String?
    let followersCount: Int
    let followingCount: Int
    let isFollowing: Bool
    let isCurrentUser: Bool
    let onFollowTap: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            // Avatar and Name
            VStack(spacing: 12) {
                AsyncImage(url: URL(string: avatarURL ?? "")) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .foregroundColor(.brandBlue)
                    }
                }
                .frame(width: 100, height: 100)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.brandBlue.opacity(0.3), lineWidth: 3)
                )
                
                Text(userName)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
            }
            
            // Follow Stats
            HStack(spacing: 40) {
                StatItem(count: followersCount, label: "Followers")
                StatItem(count: followingCount, label: "Following")
            }
            
            // Follow Button (if not current user)
            if !isCurrentUser {
                Button {
                    onFollowTap()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: isFollowing ? "person.fill.checkmark" : "person.fill.badge.plus")
                        Text(isFollowing ? "Following" : "Follow")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(isFollowing ? .white : .brandBlue)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(isFollowing ? Color.indicatorInactive : Color.brandBlue)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

// MARK: - Stat Item
struct StatItem: View {
    let count: Int
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.title2.weight(.bold))
                .foregroundColor(.brandBlue)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.indicatorInactive)
        }
    }
}

// MARK: - Stats Section
struct StatsSection: View {
    let totalGames: Int
    let averageRating: Double
    let favoriteGenre: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Stats")
                .font(.headline)
                .foregroundColor(.white)
            
            HStack(spacing: 20) {
                StatCard(
                    icon: "gamecontroller.fill",
                    title: "\(totalGames)",
                    subtitle: "Games Watched"
                )
                
                StatCard(
                    icon: "star.fill",
                    title: String(format: "%.1f", averageRating),
                    subtitle: "Avg Rating"
                )
                
                StatCard(
                    icon: "heart.fill",
                    title: favoriteGenre,
                    subtitle: "Favorite"
                )
            }
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.brandBlue)
            
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
            
            Text(subtitle)
                .font(.caption)
                .foregroundColor(.indicatorInactive)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
        )
    }
}

// MARK: - Recent Activity Section
struct RecentActivitySection: View {
    let diary: [LoggedGame]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Activity")
                .font(.headline)
                .foregroundColor(.white)
            
            LazyVStack(spacing: 12) {
                ForEach(diary) { entry in
                    RecentActivityRow(entry: entry)
                }
            }
        }
    }
}

// MARK: - Recent Activity Row
struct RecentActivityRow: View {
    let entry: LoggedGame
    
    var body: some View {
        HStack(spacing: 12) {
            // Game icon
            Image(systemName: entry.game.sport == .formulaOne ? "car.fill" : "football.fill")
                .font(.title3)
                .foregroundColor(.brandBlue)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(Color.brandBlue.opacity(0.1))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.game.formattedTitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
                
                HStack(spacing: 8) {
                    // Rating stars
                    HStack(spacing: 1) {
                        ForEach(1...5, id: \.self) { i in
                            Image(systemName: i <= entry.rating ? "star.fill" : "star")
                                .font(.system(size: 10))
                                .foregroundColor(i <= entry.rating ? .brandBlue : .indicatorInactive)
                        }
                    }
                    
                    Text(entry.watchedAt, style: .relative)
                        .font(.caption2)
                        .foregroundColor(.indicatorInactive)
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.03))
        )
    }
}

// MARK: - View Model
@MainActor
final class UserProfileViewModel: ObservableObject {
    @Published var userDiary: [LoggedGame] = []
    @Published var followersCount: Int = 0
    @Published var followingCount: Int = 0
    @Published var isFollowing: Bool = false
    @Published var isLoading: Bool = false
    
    private let userId: String
    private let currentUserId: String
    
    var isCurrentUser: Bool {
        return userId == currentUserId
    }
    
    var averageRating: Double {
        guard !userDiary.isEmpty else { return 0 }
        let sum = userDiary.reduce(0) { $0 + $1.rating }
        return Double(sum) / Double(userDiary.count)
    }
    
    var favoriteGenre: String {
        let f1Count = userDiary.filter { $0.game.sport == .formulaOne }.count
        let nflCount = userDiary.filter { $0.game.sport == .americanFootball }.count
        
        if f1Count > nflCount {
            return "Formula 1"
        } else if nflCount > f1Count {
            return "NFL"
        } else {
            return "Mixed"
        }
    }
    
    init(userId: String) {
        self.userId = userId
        self.currentUserId = Auth.auth().currentUser?.uid ?? ""
    }
    
    func loadUserData() async {
        isLoading = true
        
        // TODO: Load actual user data from Firestore
        // For now, use mock data
        #if DEBUG
        await loadMockData()
        #endif
        
        isLoading = false
    }
    
    func toggleFollow(userName: String, avatarURL: String?) async {
        // TODO: Implement actual follow/unfollow logic with GameStore
        isFollowing.toggle()
        
        if isFollowing {
            followersCount += 1
        } else {
            followersCount -= 1
        }
    }
    
    #if DEBUG
    private func loadMockData() async {
        // Mock user diary data
        userDiary = [
            LoggedGame(
                game: Game(sport: .formulaOne, title: "Monaco GP", eventDate: Date(), round: 7),
                rating: 9,
                review: "Amazing race!",
                watchedAt: Date().addingTimeInterval(-86400),
                authorUid: userId,
                authorName: "Mock User"
            ),
            LoggedGame(
                game: Game(sport: .americanFootball, title: "Super Bowl", eventDate: Date(), week: 22),
                rating: 8,
                review: "Great game!",
                watchedAt: Date().addingTimeInterval(-172800),
                authorUid: userId,
                authorName: "Mock User"
            )
        ]
        
        followersCount = Int.random(in: 50...500)
        followingCount = Int.random(in: 20...200)
        isFollowing = Bool.random()
    }
    #endif
}
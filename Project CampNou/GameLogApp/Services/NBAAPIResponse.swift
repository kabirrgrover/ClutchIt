//
//  NBAAPIService.swift
//  CampNou
//
//  NBA API integration using RapidAPI NBA service
//  Created: July 27, 2025
//

import Foundation

// MARK: - NBA API Models
struct NBAAPIResponse<T: Codable>: Codable {
    let get: String
    let parameters: [String: String]?
    let errors: [String]
    let results: Int
    let response: [T]
}

struct NBAGame: Codable {
    let id: Int
    let date: String
    let time: String?
    let timestamp: TimeInterval?
    let timezone: String?
    let stage: Int?
    let week: String?
    let status: NBAGameStatus
    let league: NBALeague?
    let season: Int
    let teams: NBAGameTeams
    let scores: NBAGameScores?
    
    struct NBAGameStatus: Codable {
        let clock: String?
        let halftime: Bool?
        let short: Int
        let long: String
    }
    
    struct NBALeague: Codable {
        let name: String
        let season: String?
        let logo: String?
    }
    
    struct NBAGameTeams: Codable {
        let visitors: NBATeam
        let home: NBATeam
    }
    
    struct NBAGameScores: Codable {
        let visitors: NBAScore?
        let home: NBAScore?
        
        struct NBAScore: Codable {
            let win: Int?
            let loss: Int?
            let series: NBASeries?
            let linescore: [String]?
            let points: Int?
            
            struct NBASeries: Codable {
                let win: Int?
                let loss: Int?
            }
        }
    }
}

struct NBATeam: Codable {
    let id: Int
    let name: String
    let nickname: String?
    let code: String
    let city: String?
    let logo: String?
    let allStar: Bool?
    let nbaFranchise: Bool?
    let leagues: NBATeamLeagues?
    
    struct NBATeamLeagues: Codable {
        let standard: NBATeamLeague?
        let africa: NBATeamLeague?
        let sacramento: NBATeamLeague?
        let vegas: NBATeamLeague?
        let utah: NBATeamLeague?
        
        struct NBATeamLeague: Codable {
            let conference: String?
            let division: String?
        }
    }
}

struct NBASeason: Codable {
    let season: Int
}

// MARK: - NBA API Service
actor NBAAPIService {
    static let shared = NBAAPIService()
    
    private let baseURL = "https://api-nba-v1.p.rapidapi.com"
    private let headers = [
        "X-RapidAPI-Key": "193577a895mshf484bbd1590210bp14b6bajsn701988afbe06",
        "X-RapidAPI-Host": "api-nba-v1.p.rapidapi.com"
    ]
    
    private init() {}
    
    // MARK: - Public API Methods
    
    /// Fetch available NBA seasons
    func fetchSeasons() async throws -> [Int] {
        let url = URL(string: "\(baseURL)/seasons")!
        let response: NBAAPIResponse<NBASeason> = try await performRequest(url: url)
        return response.response.map { $0.season }.sorted(by: >)
    }
    
    /// Fetch NBA games for a specific season
    func fetchGames(season: Int, league: BasketballLeague = .nba) async throws -> [Game] {
        var components = URLComponents(string: "\(baseURL)/games")!
        components.queryItems = [
            URLQueryItem(name: "season", value: String(season)),
            URLQueryItem(name: "league", value: leagueString(for: league))
        ]
        
        guard let url = components.url else {
            throw NBAAPIError.invalidURL
        }
        
        let response: NBAAPIResponse<NBAGame> = try await performRequest(url: url)
        return response.response.compactMap { convertToGame($0) }
    }
    
    /// Fetch NBA games for a specific date
    func fetchGames(date: Date, league: BasketballLeague = .nba) async throws -> [Game] {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: date)
        
        var components = URLComponents(string: "\(baseURL)/games")!
        components.queryItems = [
            URLQueryItem(name: "date", value: dateString),
            URLQueryItem(name: "league", value: leagueString(for: league))
        ]
        
        guard let url = components.url else {
            throw NBAAPIError.invalidURL
        }
        
        let response: NBAAPIResponse<NBAGame> = try await performRequest(url: url)
        return response.response.compactMap { convertToGame($0) }
    }
    
    /// Fetch NBA teams
    func fetchTeams(league: BasketballLeague = .nba) async throws -> [NBATeam] {
        var components = URLComponents(string: "\(baseURL)/teams")!
        components.queryItems = [
            URLQueryItem(name: "league", value: leagueString(for: league))
        ]
        
        guard let url = components.url else {
            throw NBAAPIError.invalidURL
        }
        
        let response: NBAAPIResponse<NBATeam> = try await performRequest(url: url)
        return response.response
    }
    
    /// Search games by team and season
    func searchGames(teamId: Int? = nil, season: Int, league: BasketballLeague = .nba) async throws -> [Game] {
        var components = URLComponents(string: "\(baseURL)/games")!
        var queryItems = [
            URLQueryItem(name: "season", value: String(season)),
            URLQueryItem(name: "league", value: leagueString(for: league))
        ]
        
        if let teamId = teamId {
            queryItems.append(URLQueryItem(name: "team", value: String(teamId)))
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url else {
            throw NBAAPIError.invalidURL
        }
        
        let response: NBAAPIResponse<NBAGame> = try await performRequest(url: url)
        return response.response.compactMap { convertToGame($0) }
    }
    
    // MARK: - Private Helper Methods
    
    private func performRequest<T: Codable>(url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NBAAPIError.invalidResponse
        }
        
        guard 200...299 ~= httpResponse.statusCode else {
            throw NBAAPIError.httpError(httpResponse.statusCode)
        }
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("NBA API Decode Error: \(error)")
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Raw response: \(jsonString)")
            }
            throw NBAAPIError.decodingError(error)
        }
    }
    
    private func leagueString(for league: BasketballLeague) -> String {
        switch league {
        case .nba:
            return "standard"  // NBA's league identifier in the API
        }
    }
    
    private func convertToGame(_ nbaGame: NBAGame) -> Game? {
        // Parse the date
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        guard let gameDate = dateFormatter.date(from: nbaGame.date) else {
            print("Failed to parse date: \(nbaGame.date)")
            return nil
        }
        
        // Create game title from teams
        let homeTeam = nbaGame.teams.home.nickname ?? nbaGame.teams.home.name
        let visitorsTeam = nbaGame.teams.visitors.nickname ?? nbaGame.teams.visitors.name
        let title = "\(visitorsTeam) @ \(homeTeam)"
        
        // Determine if playoffs based on the league season structure
        let isPlayoffs = determineIfPlayoffs(date: gameDate, season: nbaGame.season)
        
        // Create game number estimation (this is approximate since the API doesn't provide exact game numbers)
        let gameNumber = estimateGameNumber(date: gameDate, season: nbaGame.season)
        
        return Game(
            sport: .basketball,
            title: title,
            eventDate: gameDate,
            season: nbaGame.season,
            gameNumber: isPlayoffs ? nil : gameNumber,
            playoffs: isPlayoffs,
            playoffRound: isPlayoffs ? determinePlayoffRound(date: gameDate, season: nbaGame.season) : nil
        )
    }
    
    private func determineIfPlayoffs(date: Date, season: Int) -> Bool {
        // NBA playoffs typically start in April
        let calendar = Calendar.current
        let month = calendar.component(.month, from: date)
        
        // Playoffs are typically April-June
        return month >= 4 && month <= 6
    }
    
    private func estimateGameNumber(date: Date, season: Int) -> Int? {
        // NBA regular season typically starts in October
        let calendar = Calendar.current
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        
        // Create season start date (usually mid-October)
        var seasonStartComponents = DateComponents()
        seasonStartComponents.year = season
        seasonStartComponents.month = 10
        seasonStartComponents.day = 15
        
        guard let seasonStart = calendar.date(from: seasonStartComponents) else {
            return nil
        }
        
        let daysSinceSeasonStart = calendar.dateComponents([.day], from: seasonStart, to: date).day ?? 0
        
        // Rough estimation: 82 games over ~180 days (October to April)
        let estimatedGameNumber = max(1, min(82, (daysSinceSeasonStart * 82) / 180))
        
        return estimatedGameNumber
    }
    
    private func determinePlayoffRound(date: Date, season: Int) -> String? {
        let calendar = Calendar.current
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        
        // Rough estimation based on typical NBA playoff schedule
        if month == 4 || (month == 5 && day <= 15) {
            return "First Round"
        } else if month == 5 && day > 15 {
            return "Conference Semifinals"
        } else if month == 6 && day <= 15 {
            return "Conference Finals"
        } else if month == 6 && day > 15 {
            return "NBA Finals"
        }
        
        return "Playoffs"
    }
}

// MARK: - Error Types
enum NBAAPIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL for NBA API request"
        case .invalidResponse:
            return "Invalid response from NBA API"
        case .httpError(let code):
            return "NBA API HTTP error: \(code)"
        case .decodingError(let error):
            return "Failed to decode NBA API response: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
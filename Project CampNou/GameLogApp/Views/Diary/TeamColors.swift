//
//  TeamColors.swift
//  CampNou
//
//  Database of team colors for dynamic gradients in diary entries
//
import SwiftUI

struct TeamColors {
    let primary: Color
    let secondary: Color
    let name: String
    
    init(primary: Color, secondary: Color, name: String) {
        self.primary = primary
        self.secondary = secondary
        self.name = name
    }
    
    // Convenience init for single color (creates subtle gradient)
    init(primary: Color, name: String) {
        self.primary = primary
        self.secondary = primary.opacity(0.7)
        self.name = name
    }
}

// MARK: - NFL Team Colors Database
extension TeamColors {
    static let nflTeams: [String: TeamColors] = [
        // AFC East
        "bills": TeamColors(primary: Color(red: 0.0, green: 0.2, blue: 0.65), secondary: Color(red: 0.78, green: 0.11, blue: 0.11), name: "Buffalo Bills"),
        "dolphins": TeamColors(primary: Color(red: 0.0, green: 0.54, blue: 0.55), secondary: Color(red: 1.0, green: 0.38, blue: 0.0), name: "Miami Dolphins"),
        "patriots": TeamColors(primary: Color(red: 0.0, green: 0.13, blue: 0.38), secondary: Color(red: 0.75, green: 0.76, blue: 0.78), name: "New England Patriots"),
        "jets": TeamColors(primary: Color(red: 0.12, green: 0.37, blue: 0.23), secondary: Color.white, name: "New York Jets"),
        
        // AFC North
        "ravens": TeamColors(primary: Color(red: 0.16, green: 0.06, blue: 0.38), secondary: Color(red: 0.89, green: 0.64, blue: 0.1), name: "Baltimore Ravens"),
        "bengals": TeamColors(primary: Color(red: 1.0, green: 0.27, blue: 0.0), secondary: Color.black, name: "Cincinnati Bengals"),
        "browns": TeamColors(primary: Color(red: 0.31, green: 0.18, blue: 0.09), secondary: Color(red: 1.0, green: 0.38, blue: 0.0), name: "Cleveland Browns"),
        "steelers": TeamColors(primary: Color.black, secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Pittsburgh Steelers"),
        
        // AFC South
        "texans": TeamColors(primary: Color(red: 0.02, green: 0.16, blue: 0.30), secondary: Color(red: 0.65, green: 0.11, blue: 0.18), name: "Houston Texans"),
        "colts": TeamColors(primary: Color(red: 0.0, green: 0.27, blue: 0.65), secondary: Color.white, name: "Indianapolis Colts"),
        "jaguars": TeamColors(primary: Color(red: 0.0, green: 0.40, blue: 0.40), secondary: Color(red: 0.82, green: 0.69, blue: 0.22), name: "Jacksonville Jaguars"),
        "titans": TeamColors(primary: Color(red: 0.29, green: 0.45, blue: 0.64), secondary: Color(red: 0.65, green: 0.11, blue: 0.18), name: "Tennessee Titans"),
        
        // AFC West
        "broncos": TeamColors(primary: Color(red: 1.0, green: 0.27, blue: 0.0), secondary: Color(red: 0.0, green: 0.13, blue: 0.38), name: "Denver Broncos"),
        "chiefs": TeamColors(primary: Color(red: 0.89, green: 0.11, blue: 0.14), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Kansas City Chiefs"),
        "raiders": TeamColors(primary: Color.black, secondary: Color(red: 0.63, green: 0.64, blue: 0.65), name: "Las Vegas Raiders"),
        "chargers": TeamColors(primary: Color(red: 0.0, green: 0.39, blue: 0.74), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Los Angeles Chargers"),
        
        // NFC East
        "cowboys": TeamColors(primary: Color(red: 0.0, green: 0.13, blue: 0.38), secondary: Color(red: 0.63, green: 0.64, blue: 0.65), name: "Dallas Cowboys"),
        "giants": TeamColors(primary: Color(red: 0.0, green: 0.21, blue: 0.56), secondary: Color(red: 0.65, green: 0.11, blue: 0.18), name: "New York Giants"),
        "eagles": TeamColors(primary: Color(red: 0.0, green: 0.30, blue: 0.25), secondary: Color(red: 0.63, green: 0.64, blue: 0.65), name: "Philadelphia Eagles"),
        "commanders": TeamColors(primary: Color(red: 0.50, green: 0.16, blue: 0.38), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Washington Commanders"),
        
        // NFC North
        "bears": TeamColors(primary: Color(red: 0.03, green: 0.13, blue: 0.25), secondary: Color(red: 1.0, green: 0.27, blue: 0.0), name: "Chicago Bears"),
        "lions": TeamColors(primary: Color(red: 0.0, green: 0.39, blue: 0.74), secondary: Color(red: 0.63, green: 0.64, blue: 0.65), name: "Detroit Lions"),
        "packers": TeamColors(primary: Color(red: 0.12, green: 0.35, blue: 0.18), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Green Bay Packers"),
        "vikings": TeamColors(primary: Color(red: 0.31, green: 0.17, blue: 0.63), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Minnesota Vikings"),
        
        // NFC South
        "falcons": TeamColors(primary: Color.black, secondary: Color(red: 0.65, green: 0.11, blue: 0.18), name: "Atlanta Falcons"),
        "panthers": TeamColors(primary: Color(red: 0.0, green: 0.51, blue: 0.78), secondary: Color.black, name: "Carolina Panthers"),
        "saints": TeamColors(primary: Color.black, secondary: Color(red: 0.82, green: 0.69, blue: 0.22), name: "New Orleans Saints"),
        "buccaneers": TeamColors(primary: Color(red: 0.65, green: 0.11, blue: 0.18), secondary: Color(red: 1.0, green: 0.38, blue: 0.0), name: "Tampa Bay Buccaneers"),
        
        // NFC West
        "cardinals": TeamColors(primary: Color(red: 0.60, green: 0.09, blue: 0.14), secondary: Color.white, name: "Arizona Cardinals"),
        "rams": TeamColors(primary: Color(red: 0.0, green: 0.20, blue: 0.65), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Los Angeles Rams"),
        "49ers": TeamColors(primary: Color(red: 0.68, green: 0.09, blue: 0.16), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "San Francisco 49ers"),
        "seahawks": TeamColors(primary: Color(red: 0.0, green: 0.21, blue: 0.33), secondary: Color(red: 0.43, green: 0.74, blue: 0.20), name: "Seattle Seahawks")
    ]
}

// MARK: - F1 Track Colors Database
extension TeamColors {
    static let f1Tracks: [String: TeamColors] = [
        "bahrain": TeamColors(primary: Color(red: 0.89, green: 0.11, blue: 0.14), secondary: Color(red: 0.82, green: 0.69, blue: 0.22), name: "Bahrain Grand Prix"),
        "saudi": TeamColors(primary: Color(red: 0.0, green: 0.39, blue: 0.25), secondary: Color.white, name: "Saudi Arabian Grand Prix"),
        "australia": TeamColors(primary: Color(red: 0.0, green: 0.27, blue: 0.51), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Australian Grand Prix"),
        "japan": TeamColors(primary: Color(red: 0.89, green: 0.11, blue: 0.14), secondary: Color.white, name: "Japanese Grand Prix"),
        "china": TeamColors(primary: Color(red: 0.89, green: 0.11, blue: 0.14), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Chinese Grand Prix"),
        "miami": TeamColors(primary: Color(red: 0.0, green: 0.54, blue: 0.55), secondary: Color(red: 1.0, green: 0.38, blue: 0.0), name: "Miami Grand Prix"),
        "emilia": TeamColors(primary: Color(red: 0.86, green: 0.11, blue: 0.14), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Emilia Romagna Grand Prix"),
        "monaco": TeamColors(primary: Color(red: 0.0, green: 0.20, blue: 0.65), secondary: Color.white, name: "Monaco Grand Prix"),
        "canada": TeamColors(primary: Color(red: 0.89, green: 0.11, blue: 0.14), secondary: Color.white, name: "Canadian Grand Prix"),
        "spain": TeamColors(primary: Color(red: 0.78, green: 0.11, blue: 0.11), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Spanish Grand Prix"),
        "austria": TeamColors(primary: Color(red: 0.89, green: 0.11, blue: 0.14), secondary: Color.white, name: "Austrian Grand Prix"),
        "britain": TeamColors(primary: Color(red: 0.0, green: 0.20, blue: 0.65), secondary: Color(red: 0.89, green: 0.11, blue: 0.14), name: "British Grand Prix"),
        "hungary": TeamColors(primary: Color(red: 0.0, green: 0.39, blue: 0.25), secondary: Color(red: 0.89, green: 0.11, blue: 0.14), name: "Hungarian Grand Prix"),
        "belgium": TeamColors(primary: Color.black, secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Belgian Grand Prix"),
        "netherlands": TeamColors(primary: Color(red: 1.0, green: 0.27, blue: 0.0), secondary: Color(red: 0.0, green: 0.20, blue: 0.65), name: "Dutch Grand Prix"),
        "italy": TeamColors(primary: Color(red: 0.0, green: 0.39, blue: 0.25), secondary: Color(red: 0.89, green: 0.11, blue: 0.14), name: "Italian Grand Prix"),
        "singapore": TeamColors(primary: Color(red: 0.89, green: 0.11, blue: 0.14), secondary: Color.white, name: "Singapore Grand Prix"),
        "qatar": TeamColors(primary: Color(red: 0.50, green: 0.16, blue: 0.38), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Qatar Grand Prix"),
        "mexico": TeamColors(primary: Color(red: 0.0, green: 0.39, blue: 0.25), secondary: Color(red: 0.89, green: 0.11, blue: 0.14), name: "Mexican Grand Prix"),
        "brazil": TeamColors(primary: Color(red: 0.0, green: 0.39, blue: 0.25), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Brazilian Grand Prix"),
        "vegas": TeamColors(primary: Color(red: 0.89, green: 0.11, blue: 0.14), secondary: Color(red: 1.0, green: 0.84, blue: 0.0), name: "Las Vegas Grand Prix"),
        "abu": TeamColors(primary: Color(red: 0.0, green: 0.20, blue: 0.65), secondary: Color(red: 0.89, green: 0.11, blue: 0.14), name: "Abu Dhabi Grand Prix")
    ]
}

// MARK: - Game Title Parser
extension TeamColors {
    static func parseGameTitle(_ title: String, sport: Sport) -> (TeamColors?, TeamColors?) {
        let lowercaseTitle = title.lowercased()
        
        switch sport {
        case .americanFootball:
            return parseNFLTitle(lowercaseTitle)
        case .formulaOne:
            return parseF1Title(lowercaseTitle)
        }
    }
    
    private static func parseNFLTitle(_ title: String) -> (TeamColors?, TeamColors?) {
        var homeTeam: TeamColors?
        var awayTeam: TeamColors?
        
        // Look for team names in the title
        for (key, colors) in nflTeams {
            if title.contains(key) {
                if homeTeam == nil {
                    homeTeam = colors
                } else if awayTeam == nil {
                    awayTeam = colors
                    break
                }
            }
        }
        
        return (homeTeam, awayTeam)
    }
    
    private static func parseF1Title(_ title: String) -> (TeamColors?, TeamColors?) {
        // Look for track/country names in F1 race titles
        for (key, colors) in f1Tracks {
            if title.contains(key) {
                return (colors, nil) // F1 only needs one color set
            }
        }
        
        // Default F1 gradient if no specific track found
        let defaultF1 = TeamColors(
            primary: Color(red: 0.89, green: 0.11, blue: 0.14),
            secondary: Color(red: 0.2, green: 0.2, blue: 0.2),
            name: "Formula 1"
        )
        return (defaultF1, nil)
    }
    
    // Generate gradient from parsed teams
    static func createGradient(from team1: TeamColors?, and team2: TeamColors?) -> LinearGradient {
        let startColor: Color
        let endColor: Color
        
        if let team1 = team1, let team2 = team2 {
            // Two teams - blend their primary colors
            startColor = team1.primary
            endColor = team2.primary
        } else if let team1 = team1 {
            // Single team - use primary and secondary
            startColor = team1.primary
            endColor = team1.secondary
        } else {
            // Fallback gradient
            startColor = Color(red: 0.2, green: 0.3, blue: 0.4)
            endColor = Color(red: 0.1, green: 0.2, blue: 0.3)
        }
        
        return LinearGradient(
            colors: [startColor, endColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
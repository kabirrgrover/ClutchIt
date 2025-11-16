//
//  BasketballLeagueSelectView.swift
//  CampNou
//
//  Basketball league selection - NBA only for now
//
import SwiftUI

/// Enumeration for available Basketball leagues.
public enum BasketballLeague: String, Codable, CaseIterable, Identifiable, Hashable {
    public var id: BasketballLeague { self }
    case nba = "NBA"

    /// Human‑readable name for display.
    public var displayName: String {
        switch self {
        case .nba: return "NBA"
        }
    }
}

/// Since we only have NBA for now, we can skip the league picker entirely
/// This view is kept for future expansion but won't be used in the current flow

#if DEBUG
struct BasketballLeagueSelectView_Previews: PreviewProvider {
    static var previews: some View {
        BasketballLeagueSelectView { league in
            print("Selected league: \(league)")
        }
        .preferredColorScheme(.dark)
    }
}
#endif

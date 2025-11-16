
import SwiftUI

struct AvatarView: View {
    let avatarURL: String?
    let name: String
    let size: CGFloat
    let showBorder: Bool
    
    init(avatarURL: String?, name: String, size: CGFloat = 40, showBorder: Bool = false) {
        self.avatarURL = avatarURL
        self.name = name
        self.size = size
        self.showBorder = showBorder
    }
    
    var body: some View {
        Group {
            if let urlString = avatarURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    fallbackAvatar
                }
            } else {
                fallbackAvatar
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(
            showBorder ? Circle().stroke(Color.brandBlue, lineWidth: 2) : nil
        )
    }
    
    private var fallbackAvatar: some View {
        ZStack {
            Circle()
                .fill(Color.indicatorInactive.opacity(0.3))
            
            Text(name.prefix(1).uppercased())
                .font(.system(size: size * 0.4, weight: .medium))
                .foregroundColor(.white)
        }
    }
}

import SwiftUI

/// AirX palette: ink on paper, one cream accent. Matches the web build.
enum Theme {
    static let ink = Color(red: 0.008, green: 0.02, blue: 0.055)      // #02050E
    static let paper = Color(red: 0.992, green: 0.98, blue: 0.945)    // #FDFAF1
    static let accent = Color(red: 0.353, green: 0.663, blue: 1.0)    // #5AA9FF
    static let muted = Color(white: 0.62)
    static let surface = Color(red: 0.06, green: 0.082, blue: 0.13)

    static let corner: CGFloat = 22
}

struct Card<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                    .fill(Theme.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var filled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 999, style: .continuous)
                    .fill(filled ? Theme.paper : Color.white.opacity(0.06))
            )
            .foregroundStyle(filled ? Theme.ink : Theme.paper)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

extension View {
    func screenBackground() -> some View {
        background(
            LinearGradient(
                colors: [Theme.ink, Color(red: 0.03, green: 0.05, blue: 0.09)],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()
        )
    }
}

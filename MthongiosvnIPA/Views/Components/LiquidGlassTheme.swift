import SwiftUI

enum LiquidGlassPalette {
    static let pureBlack = Color(red: 0.03, green: 0.03, blue: 0.04)
    static let obsidian = Color(red: 0.07, green: 0.07, blue: 0.09)
    static let graphite = Color(red: 0.14, green: 0.14, blue: 0.17)
    static let silverMist = Color(white: 0.78)
    static let crispWhite = Color.white
    static let glassFill = Color.white.opacity(0.07)
    static let glassBorder = Color.white.opacity(0.18)
    static let subtleStroke = Color.white.opacity(0.10)
}

struct LiquidGlassBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    LiquidGlassPalette.pureBlack,
                    LiquidGlassPalette.obsidian,
                    LiquidGlassPalette.pureBlack
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [
                    Color.white.opacity(0.11),
                    Color.gray.opacity(0.03),
                    Color.clear
                ],
                center: .top,
                startRadius: 10,
                endRadius: 360
            )

            Circle()
                .fill(Color.white.opacity(0.04))
                .frame(width: 280, height: 280)
                .blur(radius: 60)
                .offset(x: 110, y: -180)

            Circle()
                .fill(Color.gray.opacity(0.05))
                .frame(width: 240, height: 240)
                .blur(radius: 55)
                .offset(x: -120, y: 240)
        }
        .ignoresSafeArea()
    }
}

struct LiquidGlassCard<Content: View>: View {
    let cornerRadius: CGFloat
    let content: Content

    init(cornerRadius: CGFloat = 24, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .environment(\.colorScheme, .dark)

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(LiquidGlassPalette.glassFill)

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.32),
                                    Color.white.opacity(0.08),
                                    Color.white.opacity(0.18)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.45), radius: 18, x: 0, y: 10)
    }
}

struct GlassPillBadge: View {
    let text: String
    var highlighted: Bool = false

    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .tracking(0.8)
            .foregroundColor(highlighted ? LiquidGlassPalette.pureBlack : LiquidGlassPalette.silverMist)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(highlighted ? Color.white.opacity(0.92) : Color.white.opacity(0.08))
            )
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(highlighted ? 0.6 : 0.16), lineWidth: 0.8)
            )
    }
}

struct LiquidGlassPrimaryButtonStyle: ButtonStyle {
    var isEnabled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundColor(isEnabled ? LiquidGlassPalette.pureBlack : Color.white.opacity(0.35))
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            isEnabled
                            ? LinearGradient(
                                colors: [Color.white, Color(white: 0.84)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            : LinearGradient(
                                colors: [Color.white.opacity(0.08), Color.white.opacity(0.05)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(isEnabled ? 0.65 : 0.12), lineWidth: 1)
                }
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

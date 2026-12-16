import SwiftUI

enum AppTheme {
    static let accent = Color(red: 0.96, green: 0.08, blue: 0.19)
    static let accentHighlight = Color(red: 1.0, green: 0.34, blue: 0.39)
    static let obsidian = Color(red: 0.025, green: 0.028, blue: 0.04)
    static let carbon = Color(red: 0.075, green: 0.08, blue: 0.10)
    static let crispWhite = Color(red: 0.98, green: 0.985, blue: 1.0)
    static let pageBackground = obsidian
    static let consoleBackground = Color.black.opacity(0.86)
    static let pageInset: CGFloat = 16
    static let rowIconSize: CGFloat = 17
    static let rowIconFrame: CGFloat = 28
    static let fileRowIconSize: CGFloat = 17
    static let fileRowIconFrame: CGFloat = 30
    static let fileRowHeight: CGFloat = 60
    static let appIconSize: CGFloat = 32
    static let emptyIconSize: CGFloat = 30
    static let selectionIconSize: CGFloat = 18
    static let contentCardCornerRadius: CGFloat = 20
    static let contentCardInset: CGFloat = 16
    static let contentCardPadding: CGFloat = 16
}

struct NOXBackgroundView: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                AppTheme.pageBackground
                if let background = UIImage(named: "NOXBackground") {
                    Image(uiImage: background)
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                        .opacity(0.58)
                        .allowsHitTesting(false)
                }
                LinearGradient(
                    stops: [
                        .init(color: AppTheme.obsidian.opacity(0.24), location: 0),
                        .init(color: AppTheme.obsidian.opacity(0.78), location: 0.52),
                        .init(color: AppTheme.obsidian.opacity(0.96), location: 1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [AppTheme.accent.opacity(0.23), .clear],
                    center: UnitPoint(x: 0.92, y: 0.08),
                    startRadius: 4,
                    endRadius: proxy.size.width * 0.82
                )
                if let watermark = UIImage(named: "NOXERIKWordmark") {
                    Image(uiImage: watermark)
                        .resizable()
                        .scaledToFit()
                        .frame(width: min(proxy.size.width * 0.84, 480))
                        .opacity(0.045)
                        .allowsHitTesting(false)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }
}

struct AppCardBorder: View {
    var body: some View {
        RoundedRectangle(
            cornerRadius: AppTheme.contentCardCornerRadius,
            style: .continuous
        )
        .strokeBorder(
            LinearGradient(
                colors: [AppTheme.crispWhite.opacity(0.34), AppTheme.accent.opacity(0.28), AppTheme.crispWhite.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            lineWidth: 1
        )
        .accessibilityHidden(true)
    }
}

struct GlossySurfaceModifier: ViewModifier {
    var cornerRadius: CGFloat = AppTheme.contentCardCornerRadius

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background {
                shape.fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.16, green: 0.17, blue: 0.20),
                            AppTheme.carbon,
                            AppTheme.obsidian
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                shape.fill(
                    LinearGradient(
                        colors: [AppTheme.crispWhite.opacity(0.10), .clear, AppTheme.accent.opacity(0.06)],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
                .allowsHitTesting(false)
            }
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [AppTheme.crispWhite.opacity(0.38), AppTheme.accent.opacity(0.28), AppTheme.crispWhite.opacity(0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
                .allowsHitTesting(false)
            }
            .shadow(color: .black.opacity(0.42), radius: 18, y: 9)
    }
}

extension View {
    func glossySurface(cornerRadius: CGFloat = AppTheme.contentCardCornerRadius) -> some View {
        modifier(GlossySurfaceModifier(cornerRadius: cornerRadius))
    }
}

struct GlossyButtonStyle: ButtonStyle {
    var tint: Color = AppTheme.accent
    var cornerRadius: CGFloat = 17

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        configuration.label
            .background {
                shape.fill(
                    LinearGradient(
                        colors: [
                            tint.opacity(configuration.isPressed ? 0.62 : 0.95),
                            AppTheme.obsidian.opacity(0.96)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                shape.fill(
                    LinearGradient(
                        colors: [AppTheme.crispWhite.opacity(configuration.isPressed ? 0.03 : 0.18), .clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
                .allowsHitTesting(false)
            }
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [AppTheme.crispWhite.opacity(0.60), tint.opacity(0.78), AppTheme.crispWhite.opacity(0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
                .allowsHitTesting(false)
            }
            .shadow(color: tint.opacity(configuration.isPressed ? 0.18 : 0.34), radius: configuration.isPressed ? 7 : 13, y: configuration.isPressed ? 3 : 7)
            .scaleEffect(configuration.isPressed ? 0.965 : 1)
            .brightness(configuration.isPressed ? 0.08 : 0)
            .animation(.spring(response: 0.28, dampingFraction: 0.68), value: configuration.isPressed)
            .contentShape(shape)
    }
}

struct AppRowIcon: View {
    let systemName: String
    var tint: Color = AppTheme.accent
    var symbolSize: CGFloat = AppTheme.rowIconSize
    var frameSize: CGFloat = AppTheme.rowIconFrame

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [tint.opacity(0.38), AppTheme.obsidian],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Image(systemName: systemName)
                .font(.system(size: symbolSize, weight: .medium))
                .foregroundStyle(tint)
        }
        .frame(width: frameSize, height: frameSize)
        .overlay(RoundedRectangle(cornerRadius: 9).stroke(AppTheme.crispWhite.opacity(0.24), lineWidth: 0.8))
        .accessibilityHidden(true)
    }
}

struct AppSearchField: View {
    @Binding var text: String
    let prompt: String
    let clearLabel: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(AppTheme.crispWhite.opacity(0.72))
                .accessibilityHidden(true)

            TextField(prompt, text: $text)
                .font(.body)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(clearLabel)
            }
        }
        .padding(.horizontal, 11)
        .frame(minHeight: 36)
        .foregroundStyle(AppTheme.crispWhite)
        .glossySurface(cornerRadius: 12)
        .padding(.horizontal, AppTheme.pageInset)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

struct AppLogo: View {
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let avatar = UIImage(named: "NOXERIKRound") {
                Image(uiImage: avatar)
                    .resizable()
                    .scaledToFit()
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accentHighlight, AppTheme.accent, AppTheme.obsidian],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    VStack(spacing: 1) {
                        Text("N")
                            .font(.system(size: size * 0.54, weight: .black, design: .rounded))
                        Text("NOXERIK")
                            .font(.system(size: size * 0.115, weight: .black, design: .rounded))
                            .tracking(size * 0.025)
                    }
                    .foregroundStyle(.white)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(AppTheme.crispWhite.opacity(0.70), lineWidth: 1))
        .shadow(color: AppTheme.accent.opacity(0.26), radius: 9, y: 3)
        .accessibilityHidden(true)
    }
}

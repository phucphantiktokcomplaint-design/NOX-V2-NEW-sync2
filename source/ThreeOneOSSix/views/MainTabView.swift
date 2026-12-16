import SwiftUI
import UIKit

struct MainTabView: View {
    @EnvironmentObject private var licenseManager: LicenseManager
    @State private var selectedTab: MainTab = .home
    @StateObject private var scanCoordinator = ScanCoordinator()

    var body: some View {
        ZStack(alignment: .top) {
            NOXBackgroundView()
            VStack(spacing: 0) {
                appHeader
                Group {
                    switch selectedTab {
                    case .home:
                        HomeTabView()
                    case .patch:
                        PatchTabView()
                    case .admin:
                        AdminTabView()
                    case .info:
                        InfoTabView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .environmentObject(scanCoordinator)
                .transition(.opacity.combined(with: .move(edge: .trailing)))
                tabBar
            }
            if let announcement = licenseManager.announcement {
                AnnouncementBanner(announcement: announcement)
                    .padding(.top, 62)
                    .zIndex(2)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .preferredColorScheme(.dark)
        .tint(AppTheme.accent)
        .animation(.spring(response: 0.38, dampingFraction: 0.86), value: selectedTab)
        .animation(.easeInOut(duration: 0.25), value: licenseManager.announcement != nil)
    }

    private var appHeader: some View {
        HStack(spacing: 12) {
            if selectedTab != .info {
                AppLogo(size: 42)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(selectedTab == .info ? "INFO" : "NOX ERIK")
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .tracking(2.2)
                    .foregroundStyle(AppTheme.crispWhite)
                Text(selectedTab.subtitle)
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .tracking(1.3)
                    .foregroundStyle(AppTheme.crispWhite.opacity(0.64))
            }
            Spacer()
            Circle()
                .fill(licenseManager.isActive ? AppTheme.accentHighlight : Color.orange)
                .frame(width: 8, height: 8)
                .accessibilityLabel(licenseManager.isActive ? "Online" : "Verifying")
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var tabBar: some View {
        HStack(spacing: 2) {
            ForEach(MainTab.allCases) { tab in
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                        selectedTab = tab
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: selectedTab == tab ? tab.iconFilled : tab.icon)
                            .font(.system(size: 17, weight: .semibold))
                        Text(tab.title)
                            .font(.system(size: 8, weight: .bold, design: .rounded))
                            .tracking(0.8)
                    }
                    .foregroundStyle(selectedTab == tab ? AppTheme.crispWhite : AppTheme.crispWhite.opacity(0.56))
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background {
                        if selectedTab == tab {
                            Capsule().fill(
                                LinearGradient(
                                    colors: [AppTheme.accent, AppTheme.accent.opacity(0.58)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                                .padding(.horizontal, 4)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(GlossyButtonStyle(
                    tint: selectedTab == tab ? AppTheme.accent : AppTheme.carbon,
                    cornerRadius: 24
                ))
                .accessibilityAddTraits(selectedTab == tab ? .isSelected : [])
            }
        }
        .padding(6)
        .background(
            Capsule().fill(
                LinearGradient(
                    colors: [Color(red: 0.16, green: 0.16, blue: 0.18), AppTheme.obsidian],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        )
        .overlay(Capsule().strokeBorder(AppTheme.crispWhite.opacity(0.30), lineWidth: 1))
        .shadow(color: .black.opacity(0.42), radius: 16, y: 7)
        .padding(.horizontal, 22)
        .padding(.top, 6)
        .padding(.bottom, 8)
    }
}

enum MainTab: String, CaseIterable, Identifiable {
    case home, patch, admin, info

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "HOME"
        case .patch: return "PATCH"
        case .admin: return "ADMIN"
        case .info: return "INFO"
        }
    }

    var subtitle: String {
        switch self {
        case .home: return "HOME"
        case .patch: return "PATCH"
        case .admin: return "DASHBOARD"
        case .info: return "APPLICATION INFORMATION"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house"
        case .patch: return "square.grid.2x2"
        case .admin: return "slider.horizontal.3"
        case .info: return "info.circle"
        }
    }

    var iconFilled: String {
        switch self {
        case .home: return "house.fill"
        case .patch: return "square.grid.2x2.fill"
        case .admin: return "slider.horizontal.3"
        case .info: return "info.circle.fill"
        }
    }
}

private struct InfoTabView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                infoCard(icon: "number", title: "PHIÊN BẢN", detail: "2.1/0")
                infoCard(icon: "checkmark.shield", title: "TRẠNG THÁI", detail: "Đã Xác Minh Key Thành Công")
                Text("© \(Calendar.current.component(.year, from: Date()))")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AppTheme.crispWhite.opacity(0.62))
                    .padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .padding(.top, 28)
            .padding(.bottom, 24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }

    private func infoCard(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppTheme.accentHighlight)
                .frame(width: 38, height: 38)
                .background(AppTheme.accent.opacity(0.24), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(0.7)
                    .foregroundStyle(AppTheme.crispWhite.opacity(0.62))
                Text(detail)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.primary)
            }
            Spacer()
        }
        .padding(15)
        .foregroundStyle(AppTheme.crispWhite)
        .glossySurface(cornerRadius: 20)
    }
}

struct AnnouncementBanner: View {
    let announcement: Announcement
    @State private var isDismissed = false

    var body: some View {
        if !isDismissed {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: announcement.isUrgent ? "exclamationmark.triangle.fill" : "bell.badge.fill")
                    .foregroundStyle(announcement.isUrgent ? Color.orange : AppTheme.accentHighlight)
                VStack(alignment: .leading, spacing: 4) {
                    Text(announcement.title).font(.system(size: 13, weight: .bold))
                    Text(announcement.message).font(.system(size: 12)).foregroundStyle(AppTheme.crispWhite.opacity(0.72))
                    Text(announcement.date).font(.system(size: 10)).foregroundStyle(AppTheme.crispWhite.opacity(0.48))
                }
                Spacer(minLength: 4)
                Button {
                    withAnimation { isDismissed = true }
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(AppTheme.crispWhite.opacity(0.72))
                }
                .buttonStyle(GlossyButtonStyle(tint: AppTheme.carbon, cornerRadius: 16))
            }
            .padding(14)
            .foregroundStyle(AppTheme.crispWhite)
            .glossySurface(cornerRadius: 18)
            .padding(.horizontal, 18)
        }
    }
}

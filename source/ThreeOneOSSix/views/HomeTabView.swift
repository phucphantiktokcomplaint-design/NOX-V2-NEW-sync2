import SwiftUI
import UIKit

struct HomeTabView: View {
    @State private var showNotifications = false
    @State private var showLaunchError = false
    @State private var launchError = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("WELCOME TO")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(1.7)
                            .foregroundStyle(AppTheme.crispWhite.opacity(0.64))
                        Text("NOX ERIK")
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .tracking(3)
                            .foregroundStyle(AppTheme.crispWhite)
                        Text("Your control center")
                            .font(.system(size: 14))
                            .foregroundStyle(AppTheme.crispWhite.opacity(0.64))
                    }
                    Spacer()
                    Button {
                        showNotifications = true
                    } label: {
                        Image(systemName: "bell.badge")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(AppTheme.accent)
                            .frame(width: 44, height: 44)
                            .background(AppTheme.carbon, in: Circle())
                            .overlay(Circle().strokeBorder(AppTheme.crispWhite.opacity(0.55), lineWidth: 1))
                            .shadow(color: AppTheme.accent.opacity(0.24), radius: 12, y: 5)
                    }
                    .buttonStyle(GlossyButtonStyle(cornerRadius: 24))
                    .accessibilityLabel("Notifications")
                }
                .padding(.top, 14)

                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 13) {
                        AppLogo(size: 52)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("NOX ERIK CONTROL")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .tracking(1)
                            Text("Chọn hành động để bắt đầu")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    Button(action: launchFreeFire) {
                        HStack(spacing: 12) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 20, weight: .semibold))
                            VStack(alignment: .leading, spacing: 3) {
                                Text("FREE FIRE VN")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .tracking(0.8)
                                Text("Mở Free Fire VN")
                                    .font(.system(size: 11))
                                    .opacity(0.85)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 14, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity, minHeight: 66)
                        .background(
                            LinearGradient(
                                colors: [AppTheme.accentHighlight, AppTheme.accent, Color(red: 0.52, green: 0.02, blue: 0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 17, style: .continuous)
                        )
                        .overlay(RoundedRectangle(cornerRadius: 17).strokeBorder(.white.opacity(0.42), lineWidth: 1))
                    }
                        .buttonStyle(GlossyButtonStyle())

                    }
                    .padding(18)
                    .foregroundStyle(AppTheme.crispWhite)
                    .glossySurface(cornerRadius: 24)

                HStack(spacing: 10) {
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundStyle(AppTheme.accentHighlight)
                    Text("NOX ERIK sẵn sàng")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AppTheme.crispWhite.opacity(0.66))
                    Spacer()
                    Text("ONLINE")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(0.8)
                        .foregroundStyle(AppTheme.accentHighlight)
                }
                .padding(.horizontal, 4)
                Spacer(minLength: 24)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
            .frame(maxWidth: 540)
            .frame(maxWidth: .infinity)
        }
        .alert("Không thể mở Free Fire", isPresented: $showLaunchError) {
            Button("Đóng", role: .cancel) {}
        } message: {
            Text(launchError)
        }
        .sheet(isPresented: $showNotifications) {
            NotificationListView()
                .presentationDetents([.medium])
        }
    }

    private func launchFreeFire() {
        guard let scheme = GameTarget.freeFireVN.schemes.first,
              let url = URL(string: scheme) else {
            launchFailed("Liên kết mở ứng dụng không hợp lệ.")
            return
        }
        UIApplication.shared.open(url, options: [:]) { success in
            guard !success else {
                log("NOX: Free Fire launch request sent")
                return
            }
            DispatchQueue.main.async {
                launchFailed("Không tìm thấy Free Fire VN trên thiết bị hoặc ứng dụng không hỗ trợ mở bằng liên kết này.")
            }
        }
    }

    private func launchFailed(_ message: String) {
        launchError = message
        showLaunchError = true
        log("NOX: Free Fire launch failed — \(message)")
    }
}

struct NotificationListView: View {
    var body: some View {
        NavigationStack {
            List {
                Label("Hệ thống NOX ERIK sẵn sàng", systemImage: "checkmark.circle.fill")
                    .listRowBackground(Color.clear)
                Label("Chào mừng bạn đến với NOX ERIK", systemImage: "sparkles")
                    .listRowBackground(Color.clear)
            }
            .scrollContentBackground(.hidden)
            .background(NOXBackgroundView())
            .navigationTitle("Thông báo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .tint(AppTheme.accentHighlight)
        }
        .preferredColorScheme(.dark)
    }
}

import SwiftUI
import UIKit

struct LicenseActivationView: View {
    @EnvironmentObject private var manager: LicenseManager
    @State private var key = ""
    @FocusState private var keyFocused: Bool

    var body: some View {
        ZStack {
            NOXBackgroundView()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer(minLength: 48)
                    AppLogo(size: 88)
                    VStack(spacing: 5) {
                        Text("NOX ERIK")
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .tracking(5)
                            .foregroundStyle(AppTheme.crispWhite)
                        Text("ACTIVATE NOX ERIK KEY")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(2.5)
                            .foregroundStyle(AppTheme.crispWhite.opacity(0.64))
                    }

                    VStack(alignment: .leading, spacing: 18) {
                        HStack(spacing: 10) {
                            Image(systemName: "key.horizontal.fill")
                                .foregroundStyle(AppTheme.accentHighlight)
                            TextField("Please Enter Key", text: $key)
                                .textInputAutocapitalization(.characters)
                                .autocorrectionDisabled()
                                .submitLabel(.done)
                                .focused($keyFocused)
                                .onSubmit(activate)
                                .font(.system(size: 15, weight: .medium, design: .monospaced))
                        }
                        .padding(.horizontal, 15)
                        .frame(height: 54)
                        .background(AppTheme.obsidian, in: RoundedRectangle(cornerRadius: 15))
                        .overlay {
                            RoundedRectangle(cornerRadius: 15)
                                .strokeBorder(AppTheme.crispWhite.opacity(0.38), lineWidth: 1)
                        }
                        .foregroundStyle(AppTheme.crispWhite)

                        Toggle(isOn: $manager.rememberKey) {
                            Label("Ghi nhớ key trên thiết bị này", systemImage: "lock.shield")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(AppTheme.crispWhite)
                        }
                        .tint(AppTheme.accent)

                        Button(action: activate) {
                            HStack(spacing: 9) {
                                if manager.isBusy {
                                    ProgressView().tint(.white)
                                } else {
                                    Image(systemName: "checkmark.shield.fill")
                                }
                                Text(manager.isBusy ? "ĐANG XÁC MINH…" : "XÁC MINH / KÍCH HOẠT")
                            }
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .background(
                                LinearGradient(
                                    colors: [AppTheme.accentHighlight, AppTheme.accent, Color(red: 0.52, green: 0.02, blue: 0.08)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                            )
                            .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(.white.opacity(0.42), lineWidth: 1))
                        }
                        .buttonStyle(GlossyButtonStyle(cornerRadius: 15))
                        .disabled(key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || manager.isBusy)
                        .opacity(key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)

                        if let message = manager.message {
                            statusView(message)
                        }
                    }
                    .padding(22)
                    .foregroundStyle(AppTheme.crispWhite)
                    .glossySurface(cornerRadius: 26)

                    Spacer(minLength: 34)
                }
                .padding(.horizontal, 22)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            key = manager.rememberedKey() ?? ""
        }
    }

    @ViewBuilder
    private func statusView(_ message: String) -> some View {
        let isError = !manager.isActive && !manager.isBusy
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: manager.isBusy
                  ? "arrow.triangle.2.circlepath"
                  : (isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill"))
                .foregroundStyle(manager.isBusy ? AppTheme.accent : (isError ? Color.orange : Color.green))
            Text(message)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AppTheme.crispWhite)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background((isError ? Color.orange : AppTheme.accentHighlight).opacity(0.18), in: RoundedRectangle(cornerRadius: 13))
    }

    private func activate() {
        keyFocused = false
        manager.activate(key: key)
    }
}

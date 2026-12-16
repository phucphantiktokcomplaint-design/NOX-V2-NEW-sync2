import SwiftUI
import UIKit

@main
struct ThreeOneOSSixApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var licenseManager = LicenseManager()
    @StateObject private var patchDraftCoordinator = PatchDraftCoordinator()
    @StateObject private var fileOperationCoordinator = FileOperationCoordinator()
    @StateObject private var patchStore = PatchProjectStore()
    @StateObject private var repositoryStore = PackageRepositoryStore()
    @StateObject private var migrationTaskCenter = MigrationTaskCenter()
    @AppStorage(AppLanguage.storageKey) private var languageCode = AppLanguage.english.rawValue
    @State private var showOnboarding = OnboardingStore.shouldShow()
    @State private var showAttribution = false
    @State private var updateOffer: AppUpdateChecker.Offer?
    @State private var configImportError: String?
    @State private var didFinishSplash = false
    @State private var didStartLaunchCheck = false
    @State private var splashProgress = 0.0
    @Environment(\.scenePhase) private var scenePhase

    init() {
        // Seed the UI language before the first view body runs. `@AppStorage`
        // reads UserDefaults on every access, so a write here is visible to
        // the first render. A stored value always wins — see seedIfNeeded.
        LanguageResolver.seedIfNeeded()
        setupLogCapture()
        let appVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
        let appBuild = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
        let cpu = DeviceCPU.cpuFamily.map { String(format: "0x%X", $0) } ?? "unknown"
        log("app: 3106 \(appVersion) (\(appBuild)) launching — iOS \(AppInfo.osVersion) (\(AppInfo.osBuild)) \(AppInfo.machineName) cpu=\(cpu)")
        SandboxAccess.prepare()
        TempSpaceRegistry.purgeExpired()
    }

    private var language: AppLanguage {
        AppLanguage(rawValue: languageCode) ?? .english
    }

    private func importConfigPackage(at url: URL) {
        do {
            _ = try MigrationConfigBackupService.importPackage(at: url)
            migrationTaskCenter.refreshStoredSets()
            configImportError = nil
            log("migration: config package imported — \(url.lastPathComponent)")
        } catch {
            log("migration: config package import failed — \(error)")
            configImportError = language.errorText(error)
        }
    }

    /// GestaltX #133: a share extension may drop packages into the App Group
    /// inbox without delivering an onOpenURL callback. Read whichever App
    /// Group the side-loaded build was actually signed with.
    private func importSharedConfigPackages() {
        guard let group = SandboxAccess.appGroup,
              let inbox = FileManager.default
                .containerURL(forSecurityApplicationGroupIdentifier: group)?
                .appendingPathComponent("SharedConfigInbox", isDirectory: true) else { return }
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: inbox,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )) ?? []
        for url in urls where url.pathExtension.lowercased()
            == MigrationConfigBackupService.packageExtension {
            importConfigPackage(at: url)
            try? FileManager.default.removeItem(at: url)
        }
    }

    private func checkForUpdate() {
        Task {
            guard let offer = await AppUpdateChecker.check() else { return }
            await MainActor.run { updateOffer = offer }
        }
    }

    /// Foreground-switch variant: 30-minute throttle lives in the checker
    /// (persisted), so repeated quick app switches cost nothing.
    private func checkForUpdateThrottled() {
        Task {
            guard let offer = await AppUpdateChecker.throttledForegroundCheck() else { return }
            await MainActor.run { updateOffer = offer }
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if !didFinishSplash {
                    NOXSplashView(progress: $splashProgress)
                } else if licenseManager.isActive {
                    ContentView()
                } else {
                    LicenseActivationView()
                }
            }
            .environmentObject(appState)
            .environmentObject(licenseManager)
            .environmentObject(patchDraftCoordinator)
            .environmentObject(fileOperationCoordinator)
            // Shared stores required by HOME > CÔNG CỤ HỆ THỐNG (LegacyContentView).
            .environmentObject(patchStore)
            .environmentObject(repositoryStore)
            .environmentObject(migrationTaskCenter)
            .environment(\.appLanguage, language)
            .environment(\.locale, language.locale)
            .id(licenseManager.isActive)
            .alert(item: $updateOffer) { offer in
                Alert(
                    title: Text(language.text("update.title")),
                    message: Text(language.text("update.message", offer.version)),
                    primaryButton: .default(Text(language.text("update.agree"))) {
                        UIApplication.shared.open(offer.url)
                    },
                    secondaryButton: .cancel(Text(language.text("update.dismiss"))) {
                        AppUpdateChecker.dismiss(version: offer.version)
                    }
                )
            }
            .onAppear {
                guard !didStartLaunchCheck else { return }
                didStartLaunchCheck = true
                checkForUpdate()
                let launchStartedAt = Date()
                Task { @MainActor in
                    withAnimation(.easeInOut(duration: 0.35)) {
                        splashProgress = 0.12
                    }
                    await licenseManager.beginLaunchSession()
                    withAnimation(.easeInOut(duration: 0.55)) {
                        splashProgress = 1
                    }
                    let minimumSplashDuration: TimeInterval = 5
                    let remainingDuration = minimumSplashDuration - Date().timeIntervalSince(launchStartedAt)
                    if remainingDuration > 0 {
                        try? await Task.sleep(nanoseconds: UInt64(remainingDuration * 1_000_000_000))
                    }
                    withAnimation(.easeInOut(duration: 0.35)) {
                        didFinishSplash = true
                    }
                }
            }
            .onChange(of: licenseManager.isActive) { isActive in
                // Defer privileged/system setup until the KEY is verified.
                if isActive { appState.detectSupport() }
            }
            .onChange(of: scenePhase) { phase in
                guard phase == .active, licenseManager.isActive else { return }
                appState.detectSupport()
            }
            .onOpenURL { url in
                guard url.scheme?.caseInsensitiveCompare("nox") != .orderedSame else { return }
                patchDraftCoordinator.presentImport(url)
            }
            .preferredColorScheme(.dark)
            .tint(AppTheme.accent)
            .animation(.easeInOut(duration: 0.42), value: didFinishSplash)
            .animation(.easeInOut(duration: 0.28), value: licenseManager.isActive)
        }
    }
}

private struct NOXSplashView: View {
    @Binding var progress: Double
    @EnvironmentObject private var licenseManager: LicenseManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isGlowing = false

    var body: some View {
        ZStack {
            NOXBackgroundView()
            VStack(spacing: 22) {
                AppLogo(size: 112)
                    .scaleEffect(isGlowing ? 1.035 : 0.985)
                    .shadow(
                        color: AppTheme.accent.opacity(isGlowing ? 0.38 : 0.20),
                        radius: isGlowing ? 28 : 16,
                        y: 6
                    )
                VStack(spacing: 5) {
                    Text("NOX ERIK")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .tracking(7)
                        .foregroundStyle(AppTheme.crispWhite)
                }
                VStack(spacing: 9) {
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.12))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.accent, AppTheme.accentHighlight, AppTheme.crispWhite],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(8, proxy.size.width * progress))
                            Capsule()
                                .fill(LinearGradient(colors: [.white.opacity(0.36), .clear], startPoint: .top, endPoint: .bottom))
                                .frame(height: 3)
                                .frame(maxHeight: .infinity, alignment: .top)
                                .allowsHitTesting(false)
                        }
                        .clipShape(Capsule())
                        .overlay(Capsule().strokeBorder(.white.opacity(0.38), lineWidth: 0.8))
                        .shadow(color: AppTheme.accent.opacity(0.40), radius: 9, y: 2)
                    }
                    .frame(width: 230, height: 9)
                    .animation(.easeInOut(duration: 0.55), value: progress)
                    HStack {
                        Text(licenseManager.isBusy ? "VERIFYING LICENSE" : "INITIALIZING NOX ERIK")
                            .tracking(1.4)
                    }
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.crispWhite.opacity(0.78))
                    .frame(width: 230)
                    Text("\(Int(progress * 100))%")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(AppTheme.crispWhite)
                    .shadow(color: AppTheme.accent.opacity(0.52), radius: 10, y: 2)
                }
                .padding(.top, 10)
            }
            .padding(34)
            .foregroundStyle(AppTheme.crispWhite)
            .glossySurface(cornerRadius: 30)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                isGlowing = true
            }
        }
    }
}

class AppState: ObservableObject {
    @Published var exploitStatus: ExploitStatus = .notStarted
    @Published var unsupportedMessage: String?

    /// Same storage key as the `@AppStorage` in `ThreeOneOSSixApp`. AppState
    /// is a plain class, so it cannot read the struct's property directly —
    /// it resolves the language from the shared defaults instead.
    private var language: AppLanguage {
        AppLanguage(rawValue: UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? "")
            ?? .english
    }
    @Published var kernelExploitRunning = false

    var kernelExploitApplicable: Bool {
        KernelExploit.isApplicable(
            major: AppInfo.versionTuple.major,
            minor: AppInfo.versionTuple.minor,
            patch: AppInfo.versionTuple.patch,
            build: AppInfo.osBuild,
            isA10: DeviceCPU.isA10
        )
    }

    var isSupported: Bool { unsupportedMessage == nil }

    func detectSupport() {
        let v = AppInfo.versionTuple
        let supported = ExploitSupportPolicy.isSupported(
            major: v.major,
            minor: v.minor,
            patch: v.patch,
            build: AppInfo.osBuild,
            isA10: DeviceCPU.isA10
        )
#if targetEnvironment(simulator)
        if ProcessInfo.processInfo.arguments.contains("--simulate-access") {
            exploitStatus = .success(method: "Simulator preview")
        }
#endif

        if !supported {
            // The explanation lives in RejectionReason so onboarding can show
            // the identical copy without a second hand-maintained copy drifting
            // the moment a version boundary moves.
            if let reason = RejectionReason.make(
                major: v.major,
                minor: v.minor,
                patch: v.patch,
                build: AppInfo.osBuild,
                osVersion: "iOS \(AppInfo.osVersion) (\(AppInfo.osBuild))",
                isA10: DeviceCPU.isA10
            ) {
                unsupportedMessage = language.text(reason.key, reason.arguments)
            }
        }
        if let unsupportedMessage {
            exploitStatus = .unsupported(unsupportedMessage)
            return
        }

        let applicable = KernelExploit.isApplicable(
            major: v.major,
            minor: v.minor,
            patch: v.patch,
            build: AppInfo.osBuild,
            isA10: DeviceCPU.isA10
        )
        guard applicable else { return }

        refreshKernelExploitStatus()
        // Deliberately no auto-run. The kernel chain reboots the device when it
        // goes wrong, and a process that quietly executes an exploit at launch
        // gives the user no chance to consent or to read what happened. The
        // Unlock screen is the only entry point now; `kernelExploitRunning`,
        // `exploitStatus` and the banner state drive it.
    }

    /// True when the app should offer the Unlock screen: a kernel backend that
    /// has not succeeded yet. Deliberately excludes a settled failure — retrying
    /// automatically after a failure would recreate the silent loop this change
    /// removed. The user re-opens Unlock explicitly to try again.
    var needsUnlock: Bool {
        ExploitSupportPolicy.requiresExplicitUnlock(
            isKernelBackend: SandboxAccess.backend == .kernel,
            hasAccess: exploitStatus.isSuccess
        )
    }

    private func refreshKernelExploitStatus() {
        guard !kernelExploitRunning else { return }

        // iOS < 26: kernel R/W success persists (no sandbox probe)
        // iOS >= 26: verify full sandbox escape is still active
        if KernelExploit.requiresSandboxEscape {
            if KernelExploit.hasSandboxAccess() {
                if !exploitStatus.isSuccess {
                    exploitStatus = .success(method: SandboxAccess.backend.displayName)
                    log("app: existing \(SandboxAccess.backend.displayName) access is still active")
                }
            } else if exploitStatus.isSuccess {
                exploitStatus = .notStarted
                log("app: sandbox access is no longer active")
            }
        }
    }

    func runKernelExploitIfNeeded() {
        refreshKernelExploitStatus()
        guard !kernelExploitRunning,
              !exploitStatus.isSuccess,
              !exploitStatus.isFailed else { return }
        kernelExploitRunning = true
        exploitStatus = .notStarted
        let backend = SandboxAccess.backend
        log("app: running \(backend.displayName) access setup on background...")
        DispatchQueue.global(qos: .userInitiated).async {
            let ok = KernelExploit.run()
            DispatchQueue.main.async {
                self.kernelExploitRunning = false
                if ok {
                    self.exploitStatus = .success(method: backend.displayName)
                    if backend == .kernel {
                        log("app: kernel access active")
                    } else {
                        log("app: \(backend.displayName) access active")
                    }
                } else {
                    self.exploitStatus = .failed(method: backend.displayName, code: -1)
                    if backend == .worseQuery && !SandboxAccess.hasAppGroup {
                        log("app: worse_query needs an App Group; re-sign with a tool that provides one")
                    } else {
                        log("app: \(backend.displayName) setup failed — relaunch the app before retrying")
                    }
                }
            }
        }
    }
}

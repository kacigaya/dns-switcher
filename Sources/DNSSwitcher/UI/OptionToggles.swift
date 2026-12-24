import ServiceManagement
import SwiftUI

/// App-wide switches: which interfaces to change and the login item.
struct OptionToggles: View {
    @EnvironmentObject private var profileStore: ProfileStore
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginItemError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: $profileStore.applyToAll) {
                Text("Apply to all network interfaces")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Divider()
            Toggle(isOn: $launchAtLogin) {
                Text("Launch at login")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            // macOS 13 predates the zero-argument onChange overload.
            .onChange(of: launchAtLogin) { setLaunchAtLogin($0) }

            if let loginItemError {
                Label(loginItemError, systemImage: "exclamationmark.triangle.fill")
                    .font(.callout)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .toggleStyle(.switch)
        .onAppear(perform: syncLaunchAtLogin)
    }

    /// The login item can change in System Settings while this window is closed.
    private func syncLaunchAtLogin() {
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        // Skip when the toggle is only catching up with the real status,
        // which also stops the error path below from looping.
        guard enabled != (SMAppService.mainApp.status == .enabled) else { return }

        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            loginItemError = nil
        } catch {
            loginItemError = error.localizedDescription
            // Reflect the state that actually applied.
            syncLaunchAtLogin()
        }
    }
}

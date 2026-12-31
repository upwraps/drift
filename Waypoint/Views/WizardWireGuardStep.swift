import SwiftUI

/// Setup-assistant step that replaces the old LocalDevVPN install step:
/// get WireGuard, import the Drift tunnel, switch it on.
struct WizardWireGuardStep<StatusRow: View>: View {
    @EnvironmentObject private var model: AppModel
    let statusRow: StatusRow

    var body: some View {
        VStack(spacing: 12) {
            statusRow

            Link(destination: WireGuardTunnel.appStoreURL) {
                Label("1. Get WireGuard (free)", systemImage: "arrow.down.app.fill")
            }
            .buttonStyle(GlassButtonStyle())

            ShareLink(item: WireGuardTunnel.configurationFileURL) {
                Label("2. Add Drift tunnel", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(GlassButtonStyle())

            Button {
                model.checkWireGuardTunnel(userConfirmed: true)
            } label: {
                Label("3. I switched it on", systemImage: "checkmark.shield.fill")
            }
            .buttonStyle(GradientButtonStyle())

            Text("In the share sheet pick **WireGuard** (or **Save to Files**, then in WireGuard tap **+ → Create from file or archive**). Allow the VPN configuration, then switch **Drift** on. Turn it on before each use.")
                .font(.footnote)
                .foregroundStyle(Theme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .onAppear {
            model.refreshWireGuardTunnelState()
        }
    }
}

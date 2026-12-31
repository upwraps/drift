import SwiftUI
import UIKit

extension CellularStartView {
    var progressDots: some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(index <= progressIndex ? presentation.color : Color.secondary.opacity(0.18))
                    .frame(width: index == progressIndex ? 22 : 8, height: 8)
            }
        }
        .animation(.easeInOut(duration: 0.24), value: progressIndex)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress")
        .accessibilityValue("Step \(progressIndex + 1) of 3")
    }

    @ViewBuilder
    var actions: some View {
        switch model.cellularLaunchState {
        case .needsWireGuard:
            VStack(spacing: 11) {
                Link(destination: WireGuardTunnel.appStoreURL) {
                    Label("1. Get WireGuard", systemImage: "arrow.down.app.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                ShareLink(item: WireGuardTunnel.configurationFileURL) {
                    Label("2. Add Drift tunnel", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                Button {
                    model.checkWireGuardTunnel(userConfirmed: true)
                } label: {
                    Label("3. It's on, continue", systemImage: "checkmark.shield.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Text("In the share sheet pick **WireGuard**, or **Save to Files** and import it in WireGuard with **+ → Create from file or archive**. Then switch the **Drift** tunnel on.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

        case .needsPairing:
            VStack(spacing: 11) {
                Button {
                    isChoosingPairingFile = true
                } label: {
                    Label("Choose pairing file", systemImage: "folder.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(model.isPreparing)

                if model.isSideStoreAvailable {
                    Button {
                        isSideStoreConfirmationPresented = true
                    } label: {
                        Label("Get from SideStore", systemImage: "arrow.up.forward.app.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .disabled(model.isPreparing)
                }

                if model.isPreparing {
                    ProgressView("Importing pairing file …")
                        .font(.footnote)
                }

                Text(model.isSideStoreAvailable
                    ? "Use the pairing file made for this exact iPhone."
                    : "Use the pairing file made for this exact iPhone.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

        case .failed:
            VStack(spacing: 11) {
                Button {
                    model.retryCellularLaunch()
                } label: {
                    Label("Try again", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                if model.canReplacePairingForCellularLaunch {
                    Button {
                        model.replacePairingForCellularLaunch()
                    } label: {
                        Label("Replace pairing file", systemImage: "doc.badge.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }

                ShareLink(item: WireGuardTunnel.configurationFileURL) {
                    Label("Re-add Drift tunnel to WireGuard", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }

        case .succeeded:
            if !model.notificationWarningsEnabled {
                if model.disconnectAlertsDenied {
                    Link(destination: URL(string: UIApplication.openNotificationSettingsURLString)!) {
                        Label("Allow notifications", systemImage: "bell.badge")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                } else {
                    Button {
                        model.setDisconnectAlertsEnabled(true)
                    } label: {
                        Label("Warn me if it stops", systemImage: "bell.badge")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(model.isUpdatingDisconnectAlerts)
                }
            }

        default:
            EmptyView()
        }
    }
}

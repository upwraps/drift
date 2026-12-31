import Foundation
import UIKit

extension AppModel {
    func refreshLocalState() {
        refreshWireGuardTunnelState()
        refreshSideStoreAvailability()
        refreshDisconnectAlertSettings()
        pairingState = PairingFileStore.exists ? .ready : .required
        DiagnosticsLog.shared.record(
            "lifecycle",
            "local state refreshed",
            metadata: [
                "pairing": String(PairingFileStore.exists),
                "wireguard": String(isWireGuardTunnelActive),
                "path": CellularPathMonitor.shared.diagnosticSummary
            ]
        )

        if SimulationNotificationMonitor.shared.consumeStaleSessionMarker() {
            DiagnosticsLog.shared.record("lifecycle", "stale simulation session marker consumed")
            publishSimulationEvent(.connectionLost)
            presentError(
                title: "Simulated location ended",
                message: "Drift was closed while the simulated location was active. Check your location before you continue."
            )
        }

        if !PairingFileStore.exists {
            tunnelState = .required
            developerImageState = .required
        }
    }

    func setDisconnectAlertsEnabled(_ enabled: Bool) {
        let operationID = UUID()
        notificationSettingsOperationID = operationID
        hasStoredDisconnectAlertsPreference = true
        disconnectAlertsPreference = enabled
        UserDefaults.standard.set(enabled, forKey: Self.disconnectAlertsKey)

        guard enabled else {
            disconnectAlertsEnabled = false
            disconnectAlertsDenied = false
            isUpdatingDisconnectAlerts = false
            SimulationNotificationMonitor.shared.setAlertsEnabled(false)
            notificationSettingsOperationID = nil
            return
        }

        isUpdatingDisconnectAlerts = true
        Task { [weak self] in
            guard let self else { return }
            let authorization = await SimulationNotificationMonitor.shared.requestAuthorization()
            applyDisconnectAlertAuthorization(authorization, operationID: operationID)
        }
    }

    /// `userConfirmed` lets people continue when iOS hides the tunnel from
    /// detection; the connection attempt that follows is the real check.
    func checkWireGuardTunnel(userConfirmed: Bool = false) {
        if userConfirmed {
            wireGuardConfirmedByUser = true
        }
        refreshWireGuardTunnelState()
        continueGuidedLaunchAfterWireGuardIfNeeded()
    }

    func refreshWireGuardTunnelState() {
        LoopbackProxy.start()
        isWireGuardTunnelActive = WireGuardTunnel.isActive || wireGuardConfirmedByUser
    }

    private func refreshSideStoreAvailability() {
        guard let url = sideStorePairingURL() else {
            isSideStoreAvailable = false
            return
        }
        isSideStoreAvailable = UIApplication.shared.canOpenURL(url)
    }

    func sideStorePairingURL() -> URL? {
        var components = URLComponents()
        components.scheme = "sidestore"
        components.host = "pairing"
        components.queryItems = [URLQueryItem(name: "urlname", value: Self.pairingCallbackScheme)]
        return components.url
    }


    private func refreshDisconnectAlertSettings() {
        let operationID = UUID()
        notificationSettingsOperationID = operationID
        isUpdatingDisconnectAlerts = true

        Task { [weak self] in
            guard let self else { return }
            let authorization = await SimulationNotificationMonitor.shared.authorizationState()
            guard notificationSettingsOperationID == operationID else { return }

            if !hasStoredDisconnectAlertsPreference {
                hasStoredDisconnectAlertsPreference = true
                disconnectAlertsPreference = authorization == .authorized
                UserDefaults.standard.set(disconnectAlertsPreference, forKey: Self.disconnectAlertsKey)
            }

            applyDisconnectAlertAuthorization(authorization, operationID: operationID)
        }
    }

    private func applyDisconnectAlertAuthorization(
        _ authorization: SimulationNotificationAuthorization,
        operationID: UUID
    ) {
        guard notificationSettingsOperationID == operationID else { return }

        let enabled = disconnectAlertsPreference && authorization == .authorized
        disconnectAlertsEnabled = enabled
        disconnectAlertsDenied = disconnectAlertsPreference && authorization == .denied
        isUpdatingDisconnectAlerts = false
        notificationSettingsOperationID = nil
        SimulationNotificationMonitor.shared.setAlertsEnabled(enabled)
    }

    func applicationBecameActive() {
        isApplicationActive = true
        DiagnosticsLog.shared.record(
            "lifecycle",
            "application became active",
            metadata: [
                "launch_state": String(describing: cellularLaunchState),
                "handoff_state": String(describing: cellularHandoffState),
                "path": CellularPathMonitor.shared.diagnosticSummary
            ]
        )
        refreshWireGuardTunnelState()
        refreshSideStoreAvailability()
        refreshDisconnectAlertSettings()
        if isWireGuardTunnelActive,
           case .needsWireGuard = cellularLaunchState {
            continueGuidedLaunchAfterWireGuardIfNeeded()
        }
        guard cellularLaunchOperationID == nil else { return }
        guard !cellularHandoffState.pausesLocationWrites else { return }
        guard let coordinate = simulatedCoordinate,
              let sessionID = simulationSessionID else { return }

        Task {
            do {
                try await bridge.setLocation(coordinate)
                guard simulationSessionID == sessionID else { return }
                SimulationNotificationMonitor.shared.recordHeartbeat(for: sessionID)
                DiagnosticsLog.shared.record(
                    "lifecycle",
                    "foreground location refresh succeeded",
                    metadata: ["session": sessionID.uuidString]
                )
            } catch {
                guard simulationSessionID == sessionID else { return }
                DiagnosticsLog.shared.record(
                    "lifecycle",
                    "foreground location refresh failed",
                    metadata: [
                        "session": sessionID.uuidString,
                        "error": error.localizedDescription,
                        "path": CellularPathMonitor.shared.diagnosticSummary
                    ]
                )
                simulationConnectionFailed(error, notificationSessionID: sessionID)
            }
        }
    }

    func applicationBecameInactive() {
        isApplicationActive = false
        DiagnosticsLog.shared.record(
            "lifecycle",
            "application became inactive",
            metadata: [
                "launch_state": String(describing: cellularLaunchState),
                "handoff_state": String(describing: cellularHandoffState),
                "path": CellularPathMonitor.shared.diagnosticSummary
            ]
        )
    }
}


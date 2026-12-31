import Foundation

enum CellularLaunchState: Equatable {
    case idle
    case needsWireGuard
    case needsPairing
    case cachingSupportFiles(String)
    case startingTunnel
    case settlingTunnel
    case waitingForAirplaneMode
    case preparingDevice
    case startingSpoof
    case handoff
    case succeeded
    case failed(String)

    var canCancelSafely: Bool {
        switch self {
        case .needsWireGuard, .needsPairing, .cachingSupportFiles, .startingTunnel,
             .settlingTunnel, .waitingForAirplaneMode, .preparingDevice:
            return true
        case .idle, .startingSpoof, .handoff, .succeeded, .failed:
            return false
        }
    }
}

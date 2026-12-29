import Foundation

@_silgen_name("start_emotional_damage")
private func startEMProxy(_ address: UnsafePointer<CChar>) -> Int32

/// Local WireGuard endpoint that reflects packets back to this iPhone.
enum LoopbackProxy {
    @discardableResult
    static func start() -> Bool {
        let code = "127.0.0.1:51820".withCString { startEMProxy($0) }
        DiagnosticsLog.shared.record("proxy", "start", metadata: ["code": String(code)])
        return code == 0
    }
}

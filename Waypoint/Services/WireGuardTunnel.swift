import CFNetwork
import Foundation

/// The WireGuard tunnel that replaces LocalDevVPN.
///
/// The official WireGuard app (App Store) runs a tunnel whose peer is the
/// em_proxy reflector inside Drift (`LoopbackProxy`, 127.0.0.1:51820). Every
/// packet sent to 10.7.0.1 comes back to this iPhone, which lets Drift reach
/// the device's own developer services. The keys below are the fixed keys
/// compiled into em_proxy; they only protect a loopback hop that never leaves
/// the phone, so publishing them is intentional.
enum WireGuardTunnel {
    static let tunnelName = "Drift"
    static let appStoreURL = URL(string: "https://apps.apple.com/app/wireguard/id1441195209")!

    static let configuration = """
    [Interface]
    PrivateKey = AIIeeUDvk3NeAFJ9BWCQvPJize/9WZibMnGJ/0rt5k4=
    Address = 10.7.0.10/24

    [Peer]
    PublicKey = kHDoekeYhBvfW9a9UQ+UCmpbG423eejTjcjW+DT+JF0=
    AllowedIPs = 10.7.0.0/24
    Endpoint = 127.0.0.1:51820
    PersistentKeepalive = 25

    """

    /// Writes `Drift.conf` so it can be shared straight into the WireGuard app
    /// ("Open in WireGuard") or saved to Files and imported from there.
    static var configurationFileURL: URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(tunnelName).conf")
        if (try? String(contentsOf: url, encoding: .utf8)) != configuration {
            try? configuration.write(to: url, atomically: true, encoding: .utf8)
        }
        return url
    }

    /// True while any VPN tunnel interface is up. iOS does not expose which
    /// app owns a tunnel, so this is a hint: the connection itself is the
    /// real test, and the user can always continue manually.
    static var isActive: Bool {
        guard let settings = CFNetworkCopySystemProxySettings()?.takeRetainedValue() as? [String: Any],
              let scoped = settings["__SCOPED__"] as? [String: Any] else {
            return false
        }
        let prefixes = ["utun", "ipsec", "ppp", "tun", "tap"]
        return scoped.keys.contains { key in prefixes.contains { key.hasPrefix($0) } }
    }
}

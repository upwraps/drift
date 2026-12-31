# Installing Drift

[Deutsche Anleitung](INSTALL.de.md)

You need a Windows PC **once** (and again every 7 days if you use a free Apple ID).
Everything else happens on the iPhone.

## 1. On your PC

### Option A: installer (recommended)

1. Download **`Drift-Installer.zip`** from the [latest release](https://github.com/upwrapss/drift/releases/latest).
2. Unzip it and double-click **`Install Drift.bat`**.
3. The installer:
   - checks the Apple device driver (if missing, it opens the iTunes download, so install **iTunes from apple.com**, not from the Microsoft Store)
   - installs [iloader](https://iloader.app) if you don't have it (free and open source)
   - downloads the latest `Drift.ipa` into your *Downloads* folder and copies its path to the clipboard
   - opens iloader

### Option B: manual

1. Install [iTunes for Windows](https://www.apple.com/itunes/download/win64) and [iloader](https://iloader.app).
2. Download `Drift.ipa` from the [latest release](https://github.com/upwrapss/drift/releases/latest).

### Then, in iloader

1. Connect your iPhone with a USB cable, unlock it and tap **Trust**.
2. Sign in with your Apple ID (first time only).
3. Click **Import IPA** and choose `Drift.ipa`.
4. Wait until the installation finishes.

## 2. On your iPhone

1. If Drift won't open: **Settings → General → VPN & Device Management** → your Apple ID → **Trust**.
2. Open **Drift**. The setup assistant walks you through:
   - **Developer Mode**: *Settings → Privacy & Security → Developer Mode* → on, then restart and tap **Turn On**
   - **WireGuard**: install [WireGuard](https://apps.apple.com/app/wireguard/id1441195209) from the App Store, then tap **Add Drift tunnel** in Drift.
     In the share sheet choose **WireGuard** (or **Save to Files**, then in WireGuard tap **+ → Create from file or archive**),
     tap **Allow** when iOS asks to add a VPN configuration, and switch the **Drift** tunnel on.
   - **Pairing record**: tap **Get from SideStore** if SideStore is installed, or import a pairing file (see FAQ)
3. Done! Switch the Drift tunnel on in WireGuard, pick a place → **Teleport**. The red **Stop spoofing** button brings your real GPS back.

## FAQ

**Do I need Wi-Fi?**
Starting is easiest on Wi-Fi. Without Wi-Fi, Drift shows *Start on mobile data* and guides you through a
short Airplane-Mode trick.

**Why does WireGuard have to be a separate app?**
Apps that create their own VPN need a special Apple entitlement that is only available with a paid
Apple Developer account. WireGuard is free on the App Store. Drift ships the tunnel's peer itself
(a tiny loopback endpoint), so the tunnel never leaves your iPhone and no server is involved.

**I used LocalDevVPN before. What now?**
LocalDevVPN was removed from the App Store, so older Drift versions can no longer connect. Update Drift,
install WireGuard and add the Drift tunnel (setup assistant or *Settings → Add Drift tunnel to WireGuard*).
You can delete LocalDevVPN.

**Drift says the tunnel isn't on, but it is.**
iOS doesn't always tell apps which VPN is running. Tap **It's on, continue**. If the connection then
fails, switch the Drift tunnel off and on again in WireGuard and try once more.

**Is it safe that the WireGuard keys are public?**
Yes. The keys only secure the hop between WireGuard and Drift on `127.0.0.1`, which never leaves the
phone. They are the fixed keys built into em_proxy.

**The app stopped opening after 7 days.**
Apps signed with a free Apple ID expire after 7 days. Run the installer again (or *Import IPA* in iloader).
Your settings and pairing record are kept.

**iloader says "Developer error 1102: This Apple Account cannot be used for development".**
Apple doesn't allow development with some accounts (for example accounts of users under 18 or
restricted child accounts). Use a different Apple ID that is allowed to, with its owner's permission.

**Where do I get a pairing file without SideStore?**
Create one over USB with [idevice_pair](https://github.com/jkcoxson/idevice_pair) (choose *RPPairing* for
iOS 17.4+), save it to the Files app on your iPhone and import it in Drift's setup assistant.
Treat this file like a password and never share it.

**The location jumps back to my real one.**
Keep Drift running in the background (don't swipe it away) and keep the Drift tunnel on in WireGuard.

// SPDX-License-Identifier: GPL-3.0-only
import Foundation

/// PosterBoard reads wallpaper descriptors only when it starts, so files added
/// while it runs stay invisible until it restarts.
enum PosterBoardRestart {
    /// Restarts PosterBoard through the device console. Returns false when this
    /// iPhone is not paired, the loopback VPN is off, or iOS refuses.
    static func run() async -> Bool {
        let store = DevicePairingStore(directory: DeviceConsolePaths.pairing, device: DeviceConsolePaths.deviceIdentifier)
        guard DeviceConsole.shared.isAvailable,
              let pairing = await store.remotePairingPath() else {
            return false
        }
        let hosts = LoopbackRoute.candidateHosts(userConfigured: [])
        guard await LoopbackRoute.firstReachable(in: hosts) != nil else { return false }
        // A proxy or router can accept the port on an address that is not this
        // device, so let the handshake decide between the candidates.
        DeviceConsole.shared.setTargetHosts(hosts)
        do {
            try await DeviceConsole.shared.terminate(executable: "PosterBoard.app/PosterBoard", pairingPath: pairing)
            return true
        } catch {
            CustomizationArchive.log("Wallpapers: PosterBoard restart failed (\(error.localizedDescription))")
            return false
        }
    }
}

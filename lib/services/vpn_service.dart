/// Boundary for the native WireGuard integration.
///
/// This starter intentionally does not pretend to connect. A production build
/// must implement this service with a vetted WireGuard plugin/native bridge,
/// obtain a server-issued client configuration securely, and handle OS VPN
/// permission prompts and tunnel lifecycle events on each platform.
abstract interface class VpnService {
  Future<void> connect({required String serverId});
  Future<void> disconnect();
}

class UnconfiguredVpnService implements VpnService {
  @override
  Future<void> connect({required String serverId}) async {
    throw StateError('VPN server and native WireGuard integration are not configured.');
  }

  @override
  Future<void> disconnect() async {
    throw StateError('No VPN tunnel is running.');
  }
}

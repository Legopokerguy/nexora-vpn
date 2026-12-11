import 'package:flutter/material.dart';
import 'services/vpn_service.dart';

void main() => runApp(const NexoraApp());

const _bg = Color(0xFF080D1B);
const _panel = Color(0xFF111A2E);
const _blue = Color(0xFF4B8DFF);
const _purple = Color(0xFF916BFF);

class NexoraApp extends StatelessWidget {
  const NexoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEXORA VPN',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _bg,
        colorScheme: ColorScheme.fromSeed(seedColor: _blue, brightness: Brightness.dark),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final VpnService _vpn = UnconfiguredVpnService();
  String _server = 'United States';
  bool _busy = false;

  Future<void> _tryConnect() async {
    setState(() => _busy = true);
    try {
      await _vpn.connect(serverId: _server);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('VPN is not ready yet: server setup and WireGuard integration are still needed.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
              children: [
                Row(children: [
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      gradient: const LinearGradient(colors: [_blue, _purple]),
                    ),
                    child: const Icon(Icons.shield_rounded, color: Colors.white, size: 25),
                  ),
                  const SizedBox(width: 12),
                  const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('NEXORA', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 2.2)),
                    Text('VPN', style: TextStyle(fontSize: 10, color: _blue, letterSpacing: 3.4, fontWeight: FontWeight.w700)),
                  ]),
                  const Spacer(),
                  _statusPill(),
                ]),
                const SizedBox(height: 42),
                const Text('Your internet.\nYour privacy.', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 31, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
                const SizedBox(height: 12),
                const Text('Choose a location before connecting.', textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF9AA8C2), fontSize: 14)),
                const SizedBox(height: 32),
                Center(
                  child: Container(
                    width: 218, height: 218,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _blue.withValues(alpha: .06),
                      border: Border.all(color: _blue.withValues(alpha: .18), width: 1.5),
                      boxShadow: [BoxShadow(color: _blue.withValues(alpha: .10), blurRadius: 50, spreadRadius: 8)],
                    ),
                    child: Center(
                      child: Container(
                        width: 166, height: 166,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                            colors: [_panel, const Color(0xFF172442)]),
                          border: Border.all(color: _blue.withValues(alpha: .30)),
                        ),
                        child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.lock_outline_rounded, size: 42, color: _blue),
                          SizedBox(height: 9),
                          Text('DISCONNECTED', style: TextStyle(fontSize: 11, letterSpacing: 1.7, fontWeight: FontWeight.w700, color: Color(0xFFB8C5DA))),
                        ]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(height: 54, child: FilledButton(
                  onPressed: _busy ? null : _tryConnect,
                  style: FilledButton.styleFrom(
                    backgroundColor: _blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _busy
                    ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('CONNECT', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.6)),
                )),
                const SizedBox(height: 24),
                _sectionLabel('SERVER LOCATION'),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _server,
                      isExpanded: true,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      dropdownColor: _panel,
                      borderRadius: BorderRadius.circular(14),
                      items: const [
                        DropdownMenuItem(value: 'United States', child: _ServerOption(flag: '🇺🇸', name: 'United States', detail: 'Server not configured')),
                        DropdownMenuItem(value: 'United Kingdom', child: _ServerOption(flag: '🇬🇧', name: 'United Kingdom', detail: 'Server not configured')),
                        DropdownMenuItem(value: 'Canada', child: _ServerOption(flag: '🇨🇦', name: 'Canada', detail: 'Server not configured')),
                      ],
                      onChanged: (value) => setState(() => _server = value ?? _server),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: const Color(0xFF171B31), borderRadius: BorderRadius.circular(14), border: Border.all(color: _purple.withValues(alpha: .25))),
                  child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.info_outline_rounded, color: _purple, size: 20),
                    SizedBox(width: 11),
                    Expanded(child: Text('Development build. No VPN tunnel is active yet. A WireGuard server, secure configuration delivery, and native platform integration are required before this app can protect traffic.', style: TextStyle(color: Color(0xFFB7BBD0), height: 1.4, fontSize: 12))),
                  ]),
                ),
                const SizedBox(height: 26),
                const Center(child: Text('NEXORA VPN  •  BUILD 0.1.0', style: TextStyle(color: Color(0xFF68758E), fontSize: 10, letterSpacing: 1.5))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusPill() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(color: const Color(0xFF202A3E), borderRadius: BorderRadius.circular(30)),
    child: const Row(children: [
      Icon(Icons.circle, color: Color(0xFFFFC45C), size: 7),
      SizedBox(width: 7),
      Text('NOT CONNECTED', style: TextStyle(fontSize: 9, letterSpacing: .8, color: Color(0xFFD4DCEC), fontWeight: FontWeight.w700)),
    ]),
  );

  Widget _sectionLabel(String text) => Text(text, style: const TextStyle(fontSize: 10, letterSpacing: 1.5, color: Color(0xFF8190AA), fontWeight: FontWeight.w700));
}

class _ServerOption extends StatelessWidget {
  const _ServerOption({required this.flag, required this.name, required this.detail});
  final String flag;
  final String name;
  final String detail;
  @override
  Widget build(BuildContext context) => Row(children: [
    Text(flag, style: const TextStyle(fontSize: 23)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(name, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
      Text(detail, style: const TextStyle(fontSize: 11, color: Color(0xFF8795AD))),
    ])),
  ]);
}

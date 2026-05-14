import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/openclaw_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _hostCtrl  = TextEditingController();
  final _portCtrl  = TextEditingController(text: '18789');
  final _tokenCtrl = TextEditingController();
  String _status   = '';
  bool _saved      = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      _hostCtrl.text  = p.getString('oc_host') ?? '';
      _portCtrl.text  = p.getString('oc_port') ?? '18789';
      _tokenCtrl.text = p.getString('oc_token') ?? '';
    });
  }

  Future<void> _save() async {
    final host = _hostCtrl.text.trim();
    final loopback = openclawUsesLoopbackHost(host);
    if (loopback && mounted) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Gateway host'),
          content: const Text(
            '127.0.0.1 / localhost on this phone means the phone itself, not your PC where OpenClaw runs.\n\n'
            'Use your computer\'s Wi-Fi IPv4 from ipconfig (e.g. 192.168.1.5). '
            'Android emulator only: 10.0.2.2 reaches the host PC.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Edit')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save anyway')),
          ],
        ),
      );
      if (proceed != true) return;
    }

    final p = await SharedPreferences.getInstance();
    await p.setString('oc_host',  host);
    await p.setString('oc_port',  _portCtrl.text.trim());
    await p.setString('oc_token', _tokenCtrl.text.trim());
    setState(() { _saved = true; _status = 'Settings saved!'; });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() { _saved = false; _status = ''; });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionLabel('OPENCLAW GATEWAY'),
          const SizedBox(height: 12),
          const Text(
            'This app talks to an OpenClaw gateway that you (or your org) run. '
            'Each install chooses where that gateway is—there is no single public server built in.',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, height: 1.45),
          ),
          const SizedBox(height: 10),
          const Text(
            '• Next to your PC on Wi-Fi: type the PC IPv4 from ipconfig (e.g. 192.168.1.5), port 18789. '
            'Not 127.0.0.1 on the phone.\n'
            '• Android emulator: host 10.0.2.2, port 18789.\n'
            '• Other people / anywhere: host a gateway on a VPS with HTTPS and put the base URL here '
            '(e.g. https://gw.yourcompany.com). Then each user (or you) pastes that URL; no same-room Wi-Fi required.',
            style: TextStyle(color: Color(0xFF6B7280), fontSize: 12, height: 1.45),
          ),
          const SizedBox(height: 12),
          _field('Gateway host or base URL', _hostCtrl,
              hint: '192.168.1.5 or https://your-gateway.example.com'),
          const SizedBox(height: 12),
          _field('Gateway port', _portCtrl, hint: '18789 (ignored if URL starts with http)'),
          const SizedBox(height: 12),
          _field('Auth Token (optional)', _tokenCtrl,
              hint: 'From the Web UI URL after #token=', obscure: true),
          const SizedBox(height: 8),
          Text(
            'Find your token in the Control UI on the PC (browser):\n'
            'http://<your-pc-ip>:18789/#token=YOUR_TOKEN',
            style: const TextStyle(color: Color(0xFF4B5563), fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 24),
          _sectionLabel('VOICE'),
          const SizedBox(height: 12),
          _InfoRow(label: 'Language',       value: 'English (India)'),
          _InfoRow(label: 'Speech rate',    value: 'Normal'),
          _InfoRow(label: 'STT engine',     value: 'Device default'),
          const SizedBox(height: 24),
          _sectionLabel('ABOUT'),
          const SizedBox(height: 12),
          _InfoRow(label: 'App version',     value: '1.0.0'),
          _InfoRow(label: 'OpenClaw target', value: '2026.5.x'),
          _InfoRow(label: 'Project folder',  value: 'ai-claw/mobile_app'),
          const SizedBox(height: 32),

          // Save button
          GestureDetector(
            onTap: _save,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 52,
              decoration: BoxDecoration(
                color: _saved
                    ? const Color(0xFF1ECFB0)
                    : const Color(0xFFFF5A36),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                _saved ? '✓  SAVED' : 'SAVE SETTINGS',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    letterSpacing: 1.2),
              ),
            ),
          ),

          if (_status.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF1ECFB0), fontSize: 13)),
            ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String t) => Text(t,
      style: const TextStyle(color: Color(0xFFFF5A36), fontSize: 11,
          fontWeight: FontWeight.w700, letterSpacing: 1.6));

  Widget _field(String label, TextEditingController ctrl,
      {String hint = '', bool obscure = false,
       TextInputType keyboard = TextInputType.text}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12,
              fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboard,
        style: const TextStyle(color: Color(0xFFF0EEE8), fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF374151), fontSize: 13),
          filled: true,
          fillColor: const Color(0xFF111827),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF1F2937)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF1F2937)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFFF5A36), width: 1.5),
          ),
        ),
      ),
    ]);
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
        const Spacer(),
        Text(value,  style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13)),
      ]),
    );
  }
}

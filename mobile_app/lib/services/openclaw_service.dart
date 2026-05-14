import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Builds POST target for OpenClaw: `/api/agent/message`.
/// [hostOrUrl] may be a bare host (`192.168.1.5`), or a full base URL (`https://gw.example.com`).
Uri openclawMessageUri(String hostOrUrl, String portStr) {
  final raw = hostOrUrl.trim();
  if (raw.contains('://')) {
    final base = raw.endsWith('/') ? raw : '$raw/';
    return Uri.parse(base).resolve('api/agent/message');
  }
  final port = int.tryParse(portStr.trim()) ?? 18789;
  return Uri(scheme: 'http', host: raw, port: port, path: '/api/agent/message');
}

bool openclawUsesLoopbackHost(String hostOrUrl) {
  final t = hostOrUrl.trim();
  if (t.isEmpty) return false;
  if (t.contains('://')) {
    try {
      final h = Uri.parse(t).host;
      return h == '127.0.0.1' || h.toLowerCase() == 'localhost';
    } catch (_) {
      return false;
    }
  }
  return t == '127.0.0.1' || t.toLowerCase() == 'localhost';
}

String _openclawDisplayTarget(String hostOrUrl, String portStr) {
  final h = hostOrUrl.trim();
  if (h.contains('://')) return h;
  return '$h:${portStr.trim()}';
}

/// Connects to an OpenClaw gateway (your PC on the LAN, a VPS, or any HTTPS URL you deploy).
/// REST: POST …/api/agent/message
class OpenClawService {
  Future<String> sendMessage(String text) async {
    final p     = await SharedPreferences.getInstance();
    final host  = (p.getString('oc_host') ?? '').trim();
    final port  = (p.getString('oc_port') ?? '18789').trim();
    final token = p.getString('oc_token') ?? '';

    if (host.isEmpty) {
      return 'Open Settings and set Gateway host or URL.\n\n'
          '• Same room as your PC: use its Wi-Fi IPv4 (Windows: ipconfig → e.g. 192.168.1.5). '
          'Do not use 127.0.0.1 on a phone.\n'
          '• Android emulator to PC: try 10.0.2.2 with port 18789.\n'
          '• Anyone, anywhere: deploy OpenClaw on a server with HTTPS and paste the base URL '
          '(e.g. https://your-domain.com). Port below is ignored for full URLs.';
    }

    final uri = openclawMessageUri(host, port);
    final display = _openclawDisplayTarget(host, port);

    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final body = jsonEncode({
      'message': text,
      'channel': 'mobile_voice',
    });

    try {
      final response = await http
          .post(uri, headers: headers, body: body)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['reply'] as String?
            ?? data['message'] as String?
            ?? data['text'] as String?
            ?? 'Done.';
      } else {
        throw Exception('Gateway error ${response.statusCode}: ${response.body}');
      }
    } catch (_) {
      final loopback = openclawUsesLoopbackHost(host);
      final loopbackHint = loopback
          ? 'That address points at this phone, not your PC. Use your computer\'s LAN IP, or a public https:// URL to your gateway. '
          : '';
      final emuOnly = host.trim() == '10.0.2.2'
          ? '10.0.2.2 is only for Android emulator→host. On a real phone use the PC LAN IP or a hosted URL. '
          : '';
      final fullUrl = host.contains('://');
      final tail = fullUrl
          ? 'Check the server, DNS/TLS, firewall, and auth token if you use one.'
          : 'On the PC run: openclaw status. For a home PC, phone and PC must be on the same Wi-Fi (or use a VPN like Tailscale, or host OpenClaw on the internet and paste https://… here).';
      return '$loopbackHint$emuOnly'
          'Could not reach OpenClaw at $display. $tail';
    }
  }
}

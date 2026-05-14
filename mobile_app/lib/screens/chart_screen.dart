import 'package:flutter/material.dart';

/// Full architecture chart screen showing the OpenClaw assistant flow.
/// Drawn purely with Flutter canvas — no images needed.
class ChartScreen extends StatelessWidget {
  const ChartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ASSISTANT ARCHITECTURE')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionLabel('HOW IT WORKS'),
            const SizedBox(height: 16),
            _FlowChart(),
            const SizedBox(height: 32),
            _sectionLabel('SKILLS INSTALLED'),
            const SizedBox(height: 12),
            _SkillsGrid(),
            const SizedBox(height: 32),
            _sectionLabel('AUTOMATIONS'),
            const SizedBox(height: 12),
            _AutomationList(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      color: Color(0xFFFF5A36),
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.6,
    ),
  );
}

// ── Flow chart ────────────────────────────────────────────────────────────────

class _FlowChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1F2937)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        _chartNode(emoji: '📱', label: 'YOU (Android)', sublabel: 'Voice · WhatsApp · Text',
            color: const Color(0xFF1ECFB0)),
        _arrow(),
        Row(children: [
          Expanded(child: _chartNode(emoji: '💬', label: 'WhatsApp', sublabel: 'wacli QR scan',
              color: const Color(0xFF25D366))),
          const SizedBox(width: 12),
          Expanded(child: _chartNode(emoji: '📧', label: 'Gmail', sublabel: 'Read · Send · Draft',
              color: const Color(0xFF4285F4))),
        ]),
        _arrow(),
        _chartNode(emoji: '🦞', label: 'OpenClaw Gateway', sublabel: 'Running on your PC',
            color: const Color(0xFFFF5A36), wide: true),
        _arrow(),
        _chartNode(emoji: '🤖', label: 'Claude AI (Anthropic)', sublabel: 'claude-sonnet · Reasoning',
            color: const Color(0xFF7C3AED), wide: true),
        _arrow(),
        Row(children: [
          Expanded(child: _skillChip('📧', 'Email')),
          const SizedBox(width: 8),
          Expanded(child: _skillChip('📅', 'Calendar')),
          const SizedBox(width: 8),
          Expanded(child: _skillChip('⏰', 'Reminders')),
          const SizedBox(width: 8),
          Expanded(child: _skillChip('🔍', 'Search')),
        ]),
      ]),
    );
  }

  Widget _chartNode({
    required String emoji,
    required String label,
    required String sublabel,
    required Color color,
    bool wide = false,
  }) {
    return Container(
      width: wide ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.35), width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 10),
        Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(
              color: Color(0xFFF0EEE8), fontSize: 13, fontWeight: FontWeight.w600)),
          Text(sublabel, style: const TextStyle(
              color: Color(0xFF6B7280), fontSize: 11)),
        ])),
      ]),
    );
  }

  Widget _arrow() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Center(
      child: Column(children: [
        Container(width: 1.5, height: 16, color: const Color(0xFF374151)),
        const Icon(Icons.arrow_drop_down, color: Color(0xFF374151), size: 18),
      ]),
    ),
  );

  Widget _skillChip(String emoji, String label) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFF1F2937),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFF374151)),
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(emoji, style: const TextStyle(fontSize: 18)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 10)),
    ]),
  );
}

// ── Skills grid ───────────────────────────────────────────────────────────────

class _SkillsGrid extends StatelessWidget {
  final _skills = const [
    {'emoji': '💬', 'name': 'WhatsApp Productivity', 'desc': 'Handles all WA commands',      'color': 0xFF25D366},
    {'emoji': '📧', 'name': 'Email Manager',          'desc': 'Read · draft · send Gmail',    'color': 0xFF4285F4},
    {'emoji': '⏰', 'name': 'Reminders',               'desc': 'Time-based alerts via WA',     'color': 0xFFFBBF24},
    {'emoji': '🌅', 'name': 'Daily Briefing',          'desc': '8 AM automated summary',       'color': 0xFFFF5A36},
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemCount: _skills.length,
      itemBuilder: (ctx, i) {
        final s = _skills[i];
        final color = Color(s['color'] as int);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s['emoji'] as String, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(s['name'] as String,
                style: const TextStyle(color: Color(0xFFF0EEE8),
                    fontSize: 12, fontWeight: FontWeight.w600)),
            Text(s['desc'] as String,
                style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10)),
          ]),
        );
      },
    );
  }
}

// ── Automation list ───────────────────────────────────────────────────────────

class _AutomationList extends StatelessWidget {
  final _automations = const [
    {'time': '8:00 AM',  'icon': '🌅', 'label': 'Morning briefing',     'desc': 'Emails + reminders + 3 quick wins'},
    {'time': '6:00 PM',  'icon': '📧', 'label': 'Email summary',         'desc': 'Unread emails from today'},
    {'time': 'On demand','icon': '🎙️', 'label': 'Voice command',         'desc': 'Speak → OpenClaw → spoken reply'},
    {'time': 'Always',   'icon': '💬', 'label': 'WhatsApp listener',     'desc': 'Responds to your WA messages 24/7'},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _automations.map((a) => _AutomationRow(
        time:  a['time']!,
        icon:  a['icon']!,
        label: a['label']!,
        desc:  a['desc']!,
      )).toList(),
    );
  }
}

class _AutomationRow extends StatelessWidget {
  final String time, icon, label, desc;
  const _AutomationRow({required this.time, required this.icon,
      required this.label, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1F2937)),
      ),
      child: Row(children: [
        Text(icon, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(
              color: Color(0xFFF0EEE8), fontSize: 13, fontWeight: FontWeight.w600)),
          Text(desc, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFF5A36).withOpacity(0.12),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFFF5A36).withOpacity(0.3)),
          ),
          child: Text(time, style: const TextStyle(
              color: Color(0xFFFF5A36), fontSize: 10, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

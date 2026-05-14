import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/openclaw_service.dart';
import '../widgets/waveform_widget.dart';
import '../widgets/chat_bubble.dart';

enum VoiceState { idle, listening, thinking, speaking }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final SpeechToText   _stt     = SpeechToText();
  final FlutterTts     _tts     = FlutterTts();
  final OpenClawService _openclaw = OpenClawService();
  final ScrollController _scroll  = ScrollController();

  VoiceState _state        = VoiceState.idle;
  String     _transcript   = '';
  String     _statusText   = 'Tap the mic and speak';
  bool       _sttAvailable = false;
  /// Resolved after init: avoids en_IN on emulators where that pack is often missing.
  String?    _listenLocaleId;

  final List<Map<String, String>> _messages = [];

  late AnimationController _pulseCtrl;
  late Animation<double>   _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _initStt();
    _initTts();
  }

  Future<void> _initStt() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      _sttAvailable = await _stt.initialize(
        onStatus: _onSttStatus,
        onError: _onSttError,
      );
      if (_sttAvailable) await _resolveListenLocale();
    } else {
      _setStatus('Microphone permission denied');
    }
  }

  Future<void> _resolveListenLocale() async {
    try {
      final list = await _stt.locales();
      bool has(String id) => list.any((l) => l.localeId == id);
      if (has('en_IN')) {
        _listenLocaleId = 'en_IN';
        return;
      }
      if (has('en-US')) {
        _listenLocaleId = 'en-US';
        return;
      }
      if (has('en_US')) {
        _listenLocaleId = 'en_US';
        return;
      }
      for (final l in list) {
        if (l.localeId.toLowerCase().startsWith('en')) {
          _listenLocaleId = l.localeId;
          return;
        }
      }
      _listenLocaleId = null;
    } catch (_) {
      _listenLocaleId = null;
    }
  }

  void _onSttError(SpeechRecognitionError e) {
    if (!mounted) return;
    final code = e.errorMsg;
    final soft = code == 'error_speech_timeout' || code == 'error_no_match';
    if (_stt.isListening) {
      unawaited(_stt.stop());
    }
    setState(() {
      _state = VoiceState.idle;
      if (soft) {
        _statusText = code == 'error_speech_timeout'
            ? 'No speech detected. Use a headset or real phone, or enable the emulator mic (⋯ → Microphone).'
            : 'Could not understand that—tap the mic and try again.';
      } else {
        _statusText = 'Voice input issue ($code). Check network and Google app / speech services.';
      }
    });
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-IN');
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _state = VoiceState.idle);
    });
  }

  void _onSttStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      if (_transcript.isNotEmpty) {
        _sendToOpenClaw(_transcript);
      } else if (_state == VoiceState.listening) {
        setState(() => _state = VoiceState.idle);
      }
    }
  }

  Future<void> _toggleListening() async {
    if (_state == VoiceState.listening) {
      await _stt.stop();
      if (mounted) {
        setState(() {
          _state = VoiceState.idle;
          _statusText = 'Tap the mic and speak';
        });
      }
      return;
    }
    if (!_sttAvailable) {
      _setStatus('Speech recognition not available');
      return;
    }
    setState(() {
      _state      = VoiceState.listening;
      _transcript = '';
      _statusText = 'Listening…';
    });
    await _stt.listen(
      onResult: (result) {
        setState(() => _transcript = result.recognizedWords);
      },
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 8),
      localeId: _listenLocaleId,
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
        cancelOnError: false,
      ),
    );
  }

  Future<void> _sendToOpenClaw(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _state      = VoiceState.thinking;
      _statusText = 'Thinking…';
      _messages.add({'role': 'user', 'text': text});
    });
    _scrollToBottom();

    try {
      final reply = await _openclaw.sendMessage(text);
      setState(() {
        _messages.add({'role': 'assistant', 'text': reply});
        _state      = VoiceState.speaking;
        _statusText = 'Speaking…';
      });
      _scrollToBottom();
      await _tts.speak(reply);
    } catch (e) {
      setState(() {
        _state      = VoiceState.idle;
        _statusText = 'Error: $e';
        _messages.add({'role': 'error', 'text': 'Could not reach OpenClaw: $e'});
      });
    }
  }

  void _setStatus(String s) => setState(() => _statusText = s);

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _stt.stop();
    _tts.stop();
    super.dispose();
  }

  // ─── UI ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const Text('🦞', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          const Text('AI CLAW'),
          const SizedBox(width: 8),
          _StatusDot(state: _state),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded, size: 20),
            onPressed: () => setState(() => _messages.clear()),
            tooltip: 'Clear chat',
          ),
        ],
      ),
      body: Column(children: [
        // ── Chat history ──────────────────────────────────────
        Expanded(
          child: _messages.isEmpty
              ? _EmptyState(statusText: _statusText)
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _messages.length,
                  itemBuilder: (ctx, i) => ChatBubble(
                    role: _messages[i]['role']!,
                    text: _messages[i]['text']!,
                  ),
                ),
        ),

        // ── Live transcript strip ─────────────────────────────
        if (_state == VoiceState.listening && _transcript.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1F2937),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFF5A36).withOpacity(0.4)),
            ),
            child: Text(
              _transcript,
              style: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 14, height: 1.5),
            ),
          ),

        // ── Waveform ──────────────────────────────────────────
        if (_state == VoiceState.listening)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: WaveformWidget(),
          ),

        // ── Status label ──────────────────────────────────────
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            _statusText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
        ),

        // ── Big mic button ────────────────────────────────────
        Padding(
          padding: const EdgeInsets.only(bottom: 36),
          child: _MicButton(
            state: _state,
            pulseAnim: _pulseAnim,
            onTap: _toggleListening,
          ),
        ),
      ]),
    );
  }
}

// ── Sub-widgets ─────────────────────────────────────────────────────────────

class _StatusDot extends StatelessWidget {
  final VoiceState state;
  const _StatusDot({required this.state});

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      VoiceState.idle      => const Color(0xFF374151),
      VoiceState.listening => const Color(0xFFFF5A36),
      VoiceState.thinking  => const Color(0xFFFBBF24),
      VoiceState.speaking  => const Color(0xFF1ECFB0),
    };
    return Container(
      width: 8, height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String statusText;
  const _EmptyState({required this.statusText});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('🦞', style: TextStyle(fontSize: 56)),
        const SizedBox(height: 16),
        Text(
          'Your AI Claw Assistant',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          statusText,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        _HintChip(text: '"Summarise my emails"'),
        const SizedBox(height: 8),
        _HintChip(text: '"Remind me at 6pm to call doctor"'),
        const SizedBox(height: 8),
        _HintChip(text: '"Morning briefing"'),
      ]),
    );
  }
}

class _HintChip extends StatelessWidget {
  final String text;
  const _HintChip({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1F2937)),
      ),
      child: Text(text, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13)),
    );
  }
}

class _MicButton extends StatelessWidget {
  final VoiceState state;
  final Animation<double> pulseAnim;
  final VoidCallback onTap;
  const _MicButton({required this.state, required this.pulseAnim, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isListening = state == VoiceState.listening;
    final isDisabled  = state == VoiceState.thinking || state == VoiceState.speaking;

    final bgColor = isListening
        ? const Color(0xFFFF5A36)
        : isDisabled
            ? const Color(0xFF1F2937)
            : const Color(0xFF1A2235);

    final iconColor = isDisabled
        ? const Color(0xFF4B5563)
        : Colors.white;

    Widget btn = GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Container(
        width: 80, height: 80,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: Border.all(
            color: isListening
                ? const Color(0xFFFF5A36)
                : const Color(0xFF374151),
            width: 2,
          ),
          boxShadow: isListening
              ? [BoxShadow(color: const Color(0xFFFF5A36).withOpacity(0.4), blurRadius: 24, spreadRadius: 4)]
              : [],
        ),
        child: Icon(
          isListening ? Icons.stop_rounded : Icons.mic_rounded,
          color: iconColor,
          size: 32,
        ),
      ),
    );

    if (isListening) {
      btn = ScaleTransition(scale: pulseAnim, child: btn);
    }
    return btn;
  }
}

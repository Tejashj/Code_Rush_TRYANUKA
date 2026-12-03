import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class ContractionTimer extends StatefulWidget {
  final void Function(int durationMs, int frequencyMs) onContractionLogged;

  const ContractionTimer({super.key, required this.onContractionLogged});

  @override
  State<ContractionTimer> createState() => _ContractionTimerState();
}

class _ContractionTimerState extends State<ContractionTimer> {
  bool _isActive = false;
  DateTime? _contractionStartTime;
  DateTime? _lastContractionStartTime;
  
  Timer? _timer;
  Duration _currentDuration = Duration.zero;

  void _toggleTimer() {
    final now = DateTime.now();

    if (_isActive) {
      _timer?.cancel();
      _isActive = false;
      
      final durationMs = _currentDuration.inMilliseconds;
      int frequencyMs = 0;
      if (_lastContractionStartTime != null) {
        frequencyMs = _contractionStartTime!.difference(_lastContractionStartTime!).inMilliseconds;
      }
      
      _lastContractionStartTime = _contractionStartTime;
      widget.onContractionLogged(durationMs, frequencyMs);
      
      setState(() {
        _currentDuration = Duration.zero;
      });
    } else {
      setState(() {
        _isActive = true;
        _contractionStartTime = now;
        _currentDuration = Duration.zero;
      });

      _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
        setState(() {
          _currentDuration = DateTime.now().difference(_contractionStartTime!);
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    String twoDigitMilliseconds = (duration.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, "0");
    return "$twoDigitMinutes:$twoDigitSeconds.$twoDigitMilliseconds";
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Contraction Timer',
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Band-Like Squeezing',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 32),
        GestureDetector(
          onTap: _toggleTimer,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer Pulsating Ring
              if (_isActive)
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFFF007F).withValues(alpha: 0.5), width: 2),
                  ),
                ).animate(onPlay: (controller) => controller.repeat())
                  .scale(begin: const Offset(1, 1), end: const Offset(1.5, 1.5), duration: 2.seconds)
                  .fadeOut(duration: 2.seconds),
                  
              // Inner Glowing Orb
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCirc,
                width: _isActive ? 180 : 160,
                height: _isActive ? 180 : 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: _isActive
                        ? [const Color(0xFFFF007F), const Color(0xFF99004D)]
                        : [const Color(0xFF00FFCC), const Color(0xFF00997A)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (_isActive ? const Color(0xFFFF007F) : const Color(0xFF00FFCC)).withValues(alpha: 0.6),
                      blurRadius: _isActive ? 40 : 15,
                      spreadRadius: _isActive ? 10 : 2,
                    )
                  ],
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isActive ? 'STOP' : 'START',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                      ),
                    ).animate(target: _isActive ? 1 : 0)
                     .scaleXY(begin: 1.0, end: 1.1, duration: 200.ms),
                     
                    if (_isActive)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          _formatDuration(_currentDuration),
                          style: GoogleFonts.jetBrainsMono(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.5, end: 0),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            _isActive 
              ? 'Breathe... Focus on relaxing.' 
              : 'Tap the orb to start timing a contraction.',
            key: ValueKey(_isActive),
            style: TextStyle(
              color: _isActive ? const Color(0xFFFF007F) : Colors.white.withValues(alpha: 0.7),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        )
      ],
    );
  }
}

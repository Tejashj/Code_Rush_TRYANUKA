import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Animated SOS emergency button — always visible at the bottom of the screen.
/// Routes through [MedMeshIntegrationService] for P2P mesh + cloud RTDB dispatch.
class SosButton extends StatefulWidget {
  const SosButton({super.key});

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton>
    with SingleTickerProviderStateMixin {
  bool _isTriggered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => _onHold(),
      onLongPressEnd: (_) => _onRelease(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: _isTriggered ? 200 : 180,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isTriggered
                ? [const Color(0xFFFF4757), const Color(0xFFFF2442)]
                : [const Color(0xFFFF6B6B), const Color(0xFFFF4757)],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF4757).withValues(alpha: 0.5),
              blurRadius: _isTriggered ? 20 : 10,
              spreadRadius: _isTriggered ? 4 : 2,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.emergency_rounded,
              color: Colors.white,
              size: _isTriggered ? 28 : 24,
            )
                .animate(
                  onPlay: (ctrl) => ctrl.repeat(reverse: true),
                )
                .scale(
                  duration: 600.ms,
                  begin: const Offset(1, 1),
                  end: const Offset(1.15, 1.15),
                ),
            const SizedBox(width: 10),
            Text(
              _isTriggered ? 'SENDING SOS...' : 'HOLD FOR SOS',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onHold() {
    setState(() => _isTriggered = true);
  }

  void _onRelease() {
    if (_isTriggered) {
      _triggerSos();
    }
    setState(() => _isTriggered = false);
  }

  Future<void> _triggerSos() async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '🆘 SOS Alert sent to mesh network!',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color(0xFFFF4757),
        duration: Duration(seconds: 3),
      ),
    );

    await MedMeshIntegrationService.instance.sendOfflineSosAlert(
      alertType: 'MANUAL_SOS',
      message: 'Manual SOS triggered via MedMesh Emergency Button',
    );
  }
}

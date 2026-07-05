import 'package:flutter/material.dart';
import 'package:empower/core/theme/app_theme.dart';

class SosButton extends StatefulWidget {
  final VoidCallback onActivated;
  final bool isActive;

  const SosButton({super.key, required this.onActivated, this.isActive = false});

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;
  double _holdProgress = 0;
  bool _isHolding = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.12).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => _startHold(),
      onLongPressEnd: (_) => _cancelHold(),
      onLongPressCancel: _cancelHold,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale: widget.isActive ? 1.0 : _pulse.value,
          child: child,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (widget.isActive ? AppColors.sosRedDark : AppColors.sosRed).withOpacity(0.15),
              ),
            ),
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [widget.isActive ? AppColors.sosRedDark : AppColors.sosRed, AppColors.sosRedDark],
                ),
                boxShadow: [BoxShadow(color: AppColors.sosRed.withOpacity(0.5), blurRadius: 30, spreadRadius: 5)],
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.emergency_share, color: Colors.white, size: 48),
                    const SizedBox(height: 6),
                    Text(
                      widget.isActive ? 'SOS ACTIVE' : 'HOLD FOR\nSOS',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            if (_holdProgress > 0)
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(value: _holdProgress, strokeWidth: 6, color: Colors.white, backgroundColor: Colors.transparent),
              ),
          ],
        ),
      ),
    );
  }

  void _startHold() {
    _isHolding = true;
    const holdDuration = Duration(milliseconds: 1200);
    const stepMillis = 30;
    var elapsed = 0;
    void step() {
      if (!mounted || !_isHolding) return;
      elapsed += stepMillis;
      setState(() => _holdProgress = elapsed / holdDuration.inMilliseconds);
      if (_holdProgress >= 1.0) {
        _isHolding = false;
        widget.onActivated();
        setState(() => _holdProgress = 0);
      } else {
        Future.delayed(const Duration(milliseconds: stepMillis), step);
      }
    }

    step();
  }

  void _cancelHold() {
    _isHolding = false;
    setState(() => _holdProgress = 0);
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Full-screen fake incoming call UI, styled to look like a native
/// dialer so it holds up to a glance from anyone nearby.
class IncomingCallScreen extends StatelessWidget {
  final String callerName;
  final String callerNumber;
  final VoidCallback onAnswer;
  final VoidCallback onDecline;

  const IncomingCallScreen({
    super.key,
    required this.callerName,
    required this.callerNumber,
    required this.onAnswer,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D1A),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
            child: Column(
              children: [
                const Spacer(),
                const CircleAvatar(radius: 60, backgroundColor: Colors.white24, child: Icon(Icons.person, size: 70, color: Colors.white)),
                const SizedBox(height: 24),
                Text(callerName, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(callerNumber, style: const TextStyle(color: Colors.white60, fontSize: 16)),
                const SizedBox(height: 6),
                const Text('Incoming call...', style: TextStyle(color: Colors.white38, fontSize: 14)),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _CallActionButton(
                      icon: Icons.call_end,
                      color: Colors.red,
                      label: 'Decline',
                      onTap: () {
                        onDecline();
                        Get.back();
                      },
                    ),
                    _CallActionButton(
                      icon: Icons.call,
                      color: Colors.green,
                      label: 'Answer',
                      onTap: () {
                        onAnswer();
                        Get.back();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CallActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _CallActionButton({required this.icon, required this.color, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: CircleAvatar(radius: 32, backgroundColor: color, child: Icon(icon, color: Colors.white, size: 30)),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}

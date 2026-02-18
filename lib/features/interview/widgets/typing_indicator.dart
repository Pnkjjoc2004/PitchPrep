import 'package:flutter/material.dart';

/// Animated typing indicator to show when AI is responding
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              border: Border.all(color: const Color(0xFF000000), width: 1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Typing',
                  style: TextStyle(fontSize: 15, color: Color(0xFF000000)),
                ),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final progress = _controller.value;
                    return Row(
                      children: [
                        _buildDot(0, progress),
                        _buildDot(1, progress),
                        _buildDot(2, progress),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build an animated dot
  Widget _buildDot(int index, double progress) {
    // Calculate delay for each dot
    final delay = index * 0.2;
    final dotProgress = ((progress - delay) % 1.0).clamp(0.0, 1.0);

    // Opacity animation: fade in and out
    final opacity = dotProgress < 0.5
        ? dotProgress * 2
        : (1.0 - dotProgress) * 2;

    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Opacity(
        opacity: opacity.clamp(0.2, 1.0),
        child: const Text(
          '.',
          style: TextStyle(fontSize: 24, height: 0.5, color: Color(0xFF000000)),
        ),
      ),
    );
  }
}

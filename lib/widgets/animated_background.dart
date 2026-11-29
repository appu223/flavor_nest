import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// A premium animated ambient background widget with subtle floating gradients.
class AnimatedBackground extends StatelessWidget {
  const AnimatedBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final baseColor = theme.scaffoldBackgroundColor;
    final primaryColor = theme.colorScheme.primary;
    final secondaryColor = theme.colorScheme.secondary;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Base color
        ColoredBox(color: baseColor),

        // Ambient Animated Blob 1 (Top Left)
        Positioned(
          top: -100,
          left: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryColor.withValues(alpha: isDark ? 0.12 : 0.08),
            ),
          )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.2, 1.2),
                duration: 6.seconds,
                curve: Curves.easeInOut,
              )
              .move(
                begin: const Offset(0, 0),
                end: const Offset(30, 40),
                duration: 6.seconds,
                curve: Curves.easeInOut,
              ),
        ),

        // Ambient Animated Blob 2 (Bottom Right)
        Positioned(
          bottom: -120,
          right: -120,
          child: Container(
            width: 340,
            height: 340,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: secondaryColor.withValues(alpha: isDark ? 0.10 : 0.06),
            ),
          )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.25, 1.25),
                duration: 8.seconds,
                curve: Curves.easeInOut,
              )
              .move(
                begin: const Offset(0, 0),
                end: const Offset(-40, -30),
                duration: 8.seconds,
                curve: Curves.easeInOut,
              ),
        ),

        // Child content
        child,
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'labby_painter.dart';
import 'mascot_controller.dart';

/// Floating interactive Labby guide character with speech bubble & tour.
class GuideOverlay extends StatelessWidget {
  const GuideOverlay({super.key, this.bottomOffset = 16});

  final double bottomOffset;

  @override
  Widget build(BuildContext context) {
    final mascot = Get.find<MascotController>();

    return Obx(() {
      if (!mascot.isVisible.value) return const SizedBox.shrink();

      return Positioned(
        right: 16,
        bottom: bottomOffset,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mascot.isBubbleOpen.value)
              Container(
                constraints: const BoxConstraints(maxWidth: 270),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Theme.of(context).dividerColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Labby Guide',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: mascot.toggleBubble,
                          child: const Icon(LucideIcons.x, size: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      mascot.message.value,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (mascot.isTourActive.value) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: mascot.completeTour,
                            child: const Text('Skip'),
                          ),
                          const SizedBox(width: 6),
                          FilledButton(
                            onPressed: mascot.nextTourStep,
                            child: Text(
                              mascot.tourStep.value <
                                      MascotController.tourMessages.length - 1
                                  ? 'Next'
                                  : 'Done',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 240.ms)
                  .slideY(begin: 0.15, end: 0),
            GestureDetector(
              onTap: mascot.toggleBubble,
              child: Tooltip(
                message: 'Toggle Labby Guide',
                child: SizedBox(
                  width: 58,
                  height: 58,
                  child: CustomPaint(
                    painter: LabbyPainter(mood: mascot.mood.value),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(begin: -3, end: 3, duration: 1600.ms),
              ),
            ),
          ],
        ),
      );
    });
  }
}

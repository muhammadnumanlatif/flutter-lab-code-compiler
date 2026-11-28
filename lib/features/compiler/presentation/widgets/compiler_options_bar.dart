import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/compiler_controller.dart';
import '../controllers/editor_controller.dart';

/// Compiler switches, raw compiler/runtime flags, and stdin input panel.
class CompilerOptionsBar extends StatelessWidget {
  const CompilerOptionsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final compilerCtrl = Get.find<CompilerController>();
    final editorCtrl = Get.find<EditorController>();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(() {
            final switches =
                compilerCtrl.selectedCompiler.value?.switches ?? const [];
            if (switches.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Compiler Switches',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: switches.map((sw) {
                    final token = sw.name ?? '';
                    final selected =
                        editorCtrl.selectedSwitches.contains(token);
                    return FilterChip(
                      label: Text(sw.displayName ?? token),
                      selected: selected,
                      onSelected: (_) {
                        if (token.isNotEmpty) editorCtrl.toggleSwitch(token);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
              ],
            );
          }),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => editorCtrl.stdinText.value = v,
                  maxLines: 2,
                  style: AppTheme.codeTextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: 'Standard Input (stdin)',
                    prefixIcon: const Icon(LucideIcons.keyboard, size: 16),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  onChanged: (v) => editorCtrl.compilerOptionRaw.value = v,
                  maxLines: 2,
                  style: AppTheme.codeTextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: 'Raw Compiler Flags',
                    hintText: '-O2 -Wall',
                    prefixIcon: const Icon(LucideIcons.slidersHorizontal, size: 16),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

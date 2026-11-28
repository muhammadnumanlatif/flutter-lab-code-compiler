import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/editor_themes.dart';
import '../controllers/compiler_controller.dart';
import '../controllers/editor_controller.dart';

/// Syntax-highlighted code editor pane with quick toolbar actions.
class CodeEditorPane extends StatelessWidget {
  const CodeEditorPane({super.key});

  @override
  Widget build(BuildContext context) {
    final editorCtrl = Get.find<EditorController>();
    final compilerCtrl = Get.find<CompilerController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              bottom: BorderSide(color: Theme.of(context).dividerColor),
            ),
          ),
          child: Row(
            children: [
              const Icon(LucideIcons.fileCode2, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Obx(
                  () => Text(
                    'main (${editorCtrl.currentLanguage.value})',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Decrease font size',
                onPressed: editorCtrl.decreaseFontSize,
                icon: const Icon(LucideIcons.minus, size: 15),
              ),
              Obx(
                () => Text(
                  '${editorCtrl.fontSize.value.toInt()}px',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Increase font size',
                onPressed: editorCtrl.increaseFontSize,
                icon: const Icon(LucideIcons.plus, size: 15),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Copy code',
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: editorCtrl.codeController.text),
                  );
                  Get.snackbar(
                    'Copied',
                    'Source code copied to clipboard',
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 2),
                  );
                },
                icon: const Icon(LucideIcons.copy, size: 16),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Reset to template',
                onPressed: compilerCtrl.resetTemplate,
                icon: const Icon(LucideIcons.rotateCcw, size: 16),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Clear editor',
                onPressed: editorCtrl.clearCode,
                icon: const Icon(LucideIcons.trash2, size: 16),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(
            () => CodeTheme(
              data: CodeThemeData(
                styles: isDark ? EditorThemes.dark : EditorThemes.light,
              ),
              child: SingleChildScrollView(
                child: CodeField(
                  controller: editorCtrl.codeController,
                  textStyle: AppTheme.codeTextStyle(
                    fontSize: editorCtrl.fontSize.value,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

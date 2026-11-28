import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/compiler_controller.dart';

/// Tabbed output console displaying stdout, stderr, compiler logs, and permalinks.
class OutputConsolePane extends StatelessWidget {
  const OutputConsolePane({super.key});

  @override
  Widget build(BuildContext context) {
    final compilerCtrl = Get.find<CompilerController>();

    return DefaultTabController(
      length: 3,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            left: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Theme.of(context).dividerColor),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      tabs: [
                        Tab(text: 'Output'),
                        Tab(text: 'Errors'),
                        Tab(text: 'Compiler'),
                      ],
                    ),
                  ),
                  Obx(() {
                    final res = compilerCtrl.lastResponse.value;
                    if (res == null) return const SizedBox.shrink();
                    final color = res.isSuccess
                        ? AppTheme.successColor
                        : AppTheme.errorColor;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chip(
                          label: Text(
                            'Exit ${res.status} · ${compilerCtrl.executionDurationMs.value}ms',
                            style: TextStyle(color: color, fontSize: 11),
                          ),
                          side: BorderSide(color: color.withValues(alpha: 0.4)),
                        ),
                        if (res.hasPermlink && res.url != null) ...[
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: 'Copy Permalink',
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: res.url!));
                              Get.snackbar(
                                'Permalink Copied',
                                res.url!,
                                snackPosition: SnackPosition.BOTTOM,
                              );
                            },
                            icon: const Icon(LucideIcons.link, size: 15),
                          ),
                        ],
                      ],
                    );
                  }),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (compilerCtrl.isCompiling.value) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Compiling & executing on Wandbox...'),
                      ],
                    ),
                  );
                }

                final res = compilerCtrl.lastResponse.value;
                if (res == null) {
                  return Center(
                    child: Text(
                      'Press Run to compile and execute your code.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  );
                }

                return TabBarView(
                  children: [
                    _ConsoleText(
                      text: res.programOutput.isNotEmpty
                          ? res.programOutput
                          : res.programMessage,
                      emptyHint: 'No standard output.',
                    ),
                    _ConsoleText(
                      text: [
                        if (res.compilerError.isNotEmpty) res.compilerError,
                        if (res.programError.isNotEmpty) res.programError,
                        if (res.signal != null) 'Signal: ${res.signal}',
                      ].join('\n\n'),
                      emptyHint: 'No errors.',
                      isError: true,
                    ),
                    _ConsoleText(
                      text: res.compilerMessage.isNotEmpty
                          ? res.compilerMessage
                          : res.compilerOutput,
                      emptyHint: 'No compiler messages.',
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsoleText extends StatelessWidget {
  const _ConsoleText({
    required this.text,
    required this.emptyHint,
    this.isError = false,
  });

  final String text;
  final String emptyHint;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final content = text.trim().isEmpty ? emptyHint : text;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: SelectableText(
        content,
        style: AppTheme.codeTextStyle(
          fontSize: 13,
          color: text.trim().isEmpty
              ? Colors.grey
              : (isError ? AppTheme.errorColor : null),
        ),
      ),
    );
  }
}

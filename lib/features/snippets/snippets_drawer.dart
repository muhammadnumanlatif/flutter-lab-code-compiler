import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'snippet_controller.dart';

/// Modal sheet displaying recent local snippets & Wandbox permalinks.
class SnippetsDrawer extends StatelessWidget {
  const SnippetsDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<SnippetController>();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Icon(LucideIcons.history, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Recent Snippets',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(LucideIcons.x, size: 18),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Obx(() {
              if (ctrl.snippets.isEmpty) {
                return const Center(
                  child: Text('No saved snippets yet. Run code to save!'),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: ctrl.snippets.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final s = ctrl.snippets[index];
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                    leading: const Icon(LucideIcons.fileCode2, size: 18),
                    title: Text('${s.language} · ${s.compiler}'),
                    subtitle: Text(
                      s.permlinkUrl ??
                          s.code.replaceAll('\n', ' ').trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(LucideIcons.trash2, size: 16),
                      onPressed: () => ctrl.deleteSnippet(s.id),
                    ),
                    onTap: () {
                      ctrl.loadIntoEditor(s);
                      Navigator.of(context).pop();
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

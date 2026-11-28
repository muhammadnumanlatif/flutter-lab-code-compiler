import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../controllers/compiler_controller.dart';

/// Searchable list of 35+ languages and compiler versions.
class LanguageSidebar extends StatelessWidget {
  const LanguageSidebar({super.key, this.onLanguageSelected});

  final VoidCallback? onLanguageSelected;

  @override
  Widget build(BuildContext context) {
    final compilerCtrl = Get.find<CompilerController>();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          right: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => compilerCtrl.searchQuery.value = v,
                    decoration: InputDecoration(
                      hintText: 'Search 50+ languages...',
                      prefixIcon: const Icon(LucideIcons.search, size: 16),
                      isDense: true,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Refresh 50+ Runtimes',
                  onPressed: () =>
                      compilerCtrl.loadCompilers(forceRefresh: true),
                  icon: const Icon(LucideIcons.refreshCw, size: 16),
                ),
              ],
            ),
          ),
          Obx(() {
            final versions = compilerCtrl.compilersForSelectedLanguage;
            final current = compilerCtrl.selectedCompiler.value;
            if (versions.isEmpty) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButtonFormField<String>(
                initialValue: current?.name,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Compiler',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: versions
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.name,
                        child: Text(
                          c.displayName.isNotEmpty ? c.displayName : c.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (name) {
                  if (name == null) return;
                  final found = versions.firstWhereOrNull(
                    (c) => c.name == name,
                  );
                  if (found != null) compilerCtrl.selectCompiler(found);
                },
              ),
            );
          }),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              if (compilerCtrl.isLoadingCompilers.value &&
                  compilerCtrl.compilers.isEmpty) {
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: 8,
                  itemBuilder: (_, _) => Container(
                    height: 36,
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms),
                );
              }
              final langs = compilerCtrl.languages;
              if (langs.isEmpty) {
                return const Center(child: Text('No matching languages'));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                itemCount: langs.length,
                itemBuilder: (context, index) {
                  final lang = langs[index];
                  final isSelected =
                      lang == compilerCtrl.selectedLanguage.value;
                  return ListTile(
                    dense: true,
                    selected: isSelected,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    leading: Icon(
                      LucideIcons.terminal,
                      size: 16,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text(
                      lang,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      compilerCtrl.selectLanguage(lang);
                      onLanguageSelected?.call();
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

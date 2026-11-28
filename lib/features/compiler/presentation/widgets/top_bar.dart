import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/bindings/app_bindings.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../data/wandbox_api_service.dart';
import '../../../guide_character/mascot_controller.dart';
import '../../../settings/about_flutter_lab_dialog.dart';
import '../../../snippets/snippets_drawer.dart';
import '../controllers/compiler_controller.dart';

/// Top IDE bar with Flutter Lab branding, API health pill, and Run/Share actions.
class IdeTopBar extends StatelessWidget implements PreferredSizeWidget {
  const IdeTopBar({super.key, this.onOpenLanguagePicker});

  final VoidCallback? onOpenLanguagePicker;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final shell = Get.find<AppShellController>();
    final compilerCtrl = Get.find<CompilerController>();
    final isMobile = Responsive.isMobile(context);

    return AppBar(
      toolbarHeight: 60,
      titleSpacing: 12,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.darkSurfaceElevated,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.darkBorder),
            ),
            child: Image.asset(
              ApiConstants.logoAssetPath,
              height: 22,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 10),
          if (!isMobile) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Flutter Lab Code Compiler',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  'Wandbox 35+ Languages',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(width: 14),
          ],
          if (onOpenLanguagePicker != null)
            Flexible(
              child: Obx(
                () => ActionChip(
                  avatar: const Icon(LucideIcons.code2, size: 15),
                  label: Text(
                    compilerCtrl.selectedLanguage.value,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: onOpenLanguagePicker,
                ),
              ),
            ),
        ],
      ),
      actions: [
        Obx(() => _HealthPill(status: compilerCtrl.healthStatus.value)),
        const SizedBox(width: 8),
        if (!isMobile) ...[
          Obx(
            () => FilledButton.icon(
              onPressed: compilerCtrl.isCompiling.value
                  ? compilerCtrl.cancelCompile
                  : () => compilerCtrl.runCode(),
              icon: compilerCtrl.isCompiling.value
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons.play, size: 16),
              label: Text(
                compilerCtrl.isCompiling.value ? 'Stop' : 'Run',
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Save & Share Permalink',
            onPressed: () => compilerCtrl.runCode(savePermalink: true),
            icon: const Icon(LucideIcons.share2, size: 18),
          ),
        ],
        if (isMobile)
          PopupMenuButton<String>(
            icon: const Icon(LucideIcons.ellipsisVertical, size: 18),
            onSelected: (value) {
              switch (value) {
                case 'snippets':
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.65,
                      child: const SnippetsDrawer(),
                    ),
                  );
                case 'settings':
                  showDialog<void>(
                    context: context,
                    builder: (_) => const AboutFlutterLabDialog(),
                  );
                case 'labby':
                  Get.find<MascotController>().toggleVisibility();
                case 'theme':
                  shell.toggleTheme();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'snippets', child: Text('Recent Snippets')),
              PopupMenuItem(value: 'labby', child: Text('Toggle Labby Guide')),
              PopupMenuItem(value: 'theme', child: Text('Toggle Theme')),
              PopupMenuItem(
                value: 'settings',
                child: Text('Settings & About'),
              ),
            ],
          )
        else ...[
          IconButton(
            tooltip: 'Recent Snippets',
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.65,
                  child: const SnippetsDrawer(),
                ),
              );
            },
            icon: const Icon(LucideIcons.history, size: 18),
          ),
          IconButton(
            tooltip: 'Settings & About Flutter Lab',
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => const AboutFlutterLabDialog(),
              );
            },
            icon: const Icon(LucideIcons.settings, size: 18),
          ),
          Obx(
            () => IconButton(
              tooltip: 'Toggle Labby Guide',
              onPressed: () => Get.find<MascotController>().toggleVisibility(),
              icon: Icon(
                LucideIcons.bot,
                size: 18,
                color: Get.find<MascotController>().isVisible.value
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ),
          ),
          Obx(
            () => IconButton(
              tooltip: 'Toggle theme',
              onPressed: shell.toggleTheme,
              icon: Icon(
                shell.themeMode.value == ThemeMode.dark
                    ? LucideIcons.sun
                    : LucideIcons.moon,
                size: 18,
              ),
            ),
          ),
        ],
        const SizedBox(width: 8),
      ],
    );
  }
}

class _HealthPill extends StatelessWidget {
  const _HealthPill({required this.status});

  final ApiHealthStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      ApiHealthStatus.online => (AppTheme.successColor, 'Online'),
      ApiHealthStatus.degraded => (AppTheme.warningColor, 'Degraded'),
      ApiHealthStatus.offline => (AppTheme.errorColor, 'Offline'),
      ApiHealthStatus.checking => (AppTheme.primaryAccent, 'Checking'),
    };

    return Tooltip(
      message: 'Wandbox API Status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

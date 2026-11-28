import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/utils/responsive.dart';
import '../../../guide_character/guide_overlay.dart';
import '../controllers/compiler_controller.dart';
import '../widgets/code_editor_pane.dart';
import '../widgets/compiler_options_bar.dart';
import '../widgets/language_sidebar.dart';
import '../widgets/output_console_pane.dart';
import '../widgets/top_bar.dart';

/// Adaptive IDE workspace: 3-pane Desktop, 2-pane Tablet, Tabbed Mobile.
class IdeWorkspaceScreen extends StatefulWidget {
  const IdeWorkspaceScreen({super.key, this.snippetId});

  final String? snippetId;

  @override
  State<IdeWorkspaceScreen> createState() => _IdeWorkspaceScreenState();
}

class _IdeWorkspaceScreenState extends State<IdeWorkspaceScreen> {
  int _mobileTabIndex = 0;

  void _openLanguageSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: LanguageSidebar(
          onLanguageSelected: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final layout = Responsive.of(context);
    final compilerCtrl = Get.find<CompilerController>();

    return Scaffold(
      appBar: IdeTopBar(
        onOpenLanguagePicker: layout == DeviceLayout.desktop
            ? null
            : () => _openLanguageSheet(context),
      ),
      body: Stack(
        children: [
          switch (layout) {
            DeviceLayout.desktop => const Row(
                children: [
                  SizedBox(width: 250, child: LanguageSidebar()),
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        Expanded(child: CodeEditorPane()),
                        CompilerOptionsBar(),
                      ],
                    ),
                  ),
                  Expanded(flex: 2, child: OutputConsolePane()),
                ],
              ),
            DeviceLayout.tablet => Row(
                children: [
                  NavigationRail(
                    selectedIndex: 0,
                    onDestinationSelected: (idx) {
                      if (idx == 1) _openLanguageSheet(context);
                    },
                    labelType: NavigationRailLabelType.all,
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(LucideIcons.code2),
                        label: Text('IDE'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(LucideIcons.languages),
                        label: Text('Languages'),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  const Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        Expanded(child: CodeEditorPane()),
                        CompilerOptionsBar(),
                      ],
                    ),
                  ),
                  const Expanded(flex: 2, child: OutputConsolePane()),
                ],
              ),
            DeviceLayout.mobile => IndexedStack(
                index: _mobileTabIndex,
                children: const [
                  CodeEditorPane(),
                  OutputConsolePane(),
                  SingleChildScrollView(child: CompilerOptionsBar()),
                ],
              ),
          },
          GuideOverlay(
            bottomOffset: layout == DeviceLayout.mobile ? 84 : 16,
          ),
        ],
      ),
      floatingActionButton: layout == DeviceLayout.mobile
          ? Obx(
              () => FloatingActionButton.extended(
                onPressed: compilerCtrl.isCompiling.value
                    ? compilerCtrl.cancelCompile
                    : () {
                        compilerCtrl.runCode();
                        setState(() => _mobileTabIndex = 1);
                      },
                icon: compilerCtrl.isCompiling.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(LucideIcons.play, size: 18),
                label: Text(
                  compilerCtrl.isCompiling.value ? 'Stop' : 'Run',
                ),
              ),
            )
          : null,
      bottomNavigationBar: layout == DeviceLayout.mobile
          ? NavigationBar(
              selectedIndex: _mobileTabIndex,
              onDestinationSelected: (idx) =>
                  setState(() => _mobileTabIndex = idx),
              destinations: const [
                NavigationDestination(
                  icon: Icon(LucideIcons.fileCode2),
                  label: 'Editor',
                ),
                NavigationDestination(
                  icon: Icon(LucideIcons.terminal),
                  label: 'Console',
                ),
                NavigationDestination(
                  icon: Icon(LucideIcons.slidersHorizontal),
                  label: 'Input/Flags',
                ),
              ],
            )
          : null,
    );
  }
}

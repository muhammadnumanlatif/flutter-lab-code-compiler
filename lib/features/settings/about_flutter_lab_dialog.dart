import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/api_constants.dart';
import '../../core/theme/app_theme.dart';
import '../guide_character/mascot_controller.dart';
import 'settings_controller.dart';

/// Branded About Flutter Lab & Settings dialog.
class AboutFlutterLabDialog extends StatefulWidget {
  const AboutFlutterLabDialog({super.key});

  @override
  State<AboutFlutterLabDialog> createState() => _AboutFlutterLabDialogState();
}

class _AboutFlutterLabDialogState extends State<AboutFlutterLabDialog> {
  late final TextEditingController _urlCtrl;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(
      text: Get.find<SettingsController>().apiBaseUrl.value,
    );
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();

    return AlertDialog(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
          const Expanded(child: Text('About & Settings')),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Flutter Lab Code Compiler',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Author: ${ApiConstants.authorName} (${ApiConstants.authorWebsite})',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _urlCtrl,
              decoration: InputDecoration(
                labelText: 'Wandbox API Base URL',
                hintText: ApiConstants.defaultBaseUrl,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    Get.find<MascotController>().restartTour();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(LucideIcons.bot, size: 15),
                  label: const Text('Restart Labby Tour'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      launchUrl(Uri.parse(ApiConstants.authorWebsite)),
                  icon: const Icon(LucideIcons.externalLink, size: 15),
                  label: const Text('flutter-lab.com'),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await settings.resetApiUrl();
            _urlCtrl.text = settings.apiBaseUrl.value;
          },
          child: const Text('Reset URL'),
        ),
        FilledButton(
          onPressed: () async {
            await settings.updateApiUrl(_urlCtrl.text);
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

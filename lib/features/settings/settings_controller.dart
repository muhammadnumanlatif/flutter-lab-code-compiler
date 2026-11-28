import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/api_constants.dart';
import '../compiler/data/wandbox_api_service.dart';

/// GetX controller managing custom Wandbox API URL & preferences.
class SettingsController extends GetxController {
  SettingsController(this._apiService);

  static const String _apiUrlKey = 'flutter_lab_wandbox_url_v1';

  final WandboxApiService _apiService;
  final RxString apiBaseUrl = ApiConstants.defaultBaseUrl.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_apiUrlKey);
      if (saved != null && saved.isNotEmpty) {
        apiBaseUrl.value = saved;
        _apiService.updateBaseUrl(saved);
      }
    } catch (_) {
      // Ignore in test environments without persisted prefs.
    }
  }

  Future<void> updateApiUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    apiBaseUrl.value = trimmed;
    _apiService.updateBaseUrl(trimmed);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiUrlKey, trimmed);
  }

  Future<void> resetApiUrl() async {
    await updateApiUrl(ApiConstants.defaultBaseUrl);
  }
}

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/fallback_compilers.dart';
import '../domain/compile_request.dart';
import '../domain/compile_response.dart';
import '../domain/compiler_model.dart';
import 'godbolt_api_service.dart';
import 'wandbox_api_service.dart';

/// Repository managing Godbolt (primary), custom Wandbox, and offline fallback.
class CompilerRepository {
  CompilerRepository(
    this._apiService, {
    GodboltApiService? godboltService,
    SharedPreferences? prefs,
  })  : _godboltService = godboltService,
        _prefs = prefs;

  static const String _cachedCompilersKey = 'flutter_lab_cached_compilers_v2';

  final WandboxApiService _apiService;
  final GodboltApiService? _godboltService;
  SharedPreferences? _prefs;

  final Rx<ApiHealthStatus> healthStatus = ApiHealthStatus.checking.obs;
  final RxBool isUsingFallback = false.obs;

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Pings the active compiler backend and updates [healthStatus].
  Future<ApiHealthStatus> refreshHealth() async {
    healthStatus.value = ApiHealthStatus.checking;
    final status = _godboltService != null
        ? await _godboltService.checkHealth()
        : await _apiService.checkHealth();
    healthStatus.value = status;
    return status;
  }

  /// Loads compilers from Godbolt (primary), Wandbox, local cache, or bundled data.
  Future<List<CompilerInfo>> getCompilers({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = await _loadCachedCompilers();
      if (cached != null && cached.isNotEmpty) {
        return cached;
      }
    }

    if (_godboltService != null) {
      try {
        final godboltList = await _godboltService.fetchCompilers();
        if (godboltList.isNotEmpty) {
          healthStatus.value = ApiHealthStatus.online;
          isUsingFallback.value = false;
          await _saveCachedCompilers(godboltList);
          return godboltList;
        }
      } catch (_) {
        // Fall through to Wandbox / cache.
      }
    }

    try {
      final remote = await _apiService.fetchCompilers();
      if (remote.isNotEmpty) {
        healthStatus.value = ApiHealthStatus.online;
        isUsingFallback.value = false;
        await _saveCachedCompilers(remote);
        return remote;
      }
    } catch (_) {
      healthStatus.value = ApiHealthStatus.offline;
    }

    final cached = await _loadCachedCompilers();
    if (cached != null && cached.isNotEmpty) {
      isUsingFallback.value = true;
      return cached;
    }

    isUsingFallback.value = true;
    return FallbackCompilers.compilers;
  }

  /// Compiles & executes code via Godbolt (primary) or custom Wandbox.
  Future<CompileResponse> compile(
    CompileRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (_godboltService != null) {
      try {
        final res = await _godboltService.execute(
          request,
          cancelToken: cancelToken,
        );
        healthStatus.value = ApiHealthStatus.online;
        isUsingFallback.value = false;
        return res;
      } on DioException catch (e) {
        if (CancelToken.isCancel(e)) rethrow;
        // Fall through to Wandbox if configured or return offline error.
      } catch (_) {
        // Fall through.
      }
    }

    try {
      final response = await _apiService.compile(
        request,
        cancelToken: cancelToken,
      );
      healthStatus.value = ApiHealthStatus.online;
      isUsingFallback.value = false;
      return response;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        rethrow;
      }
      healthStatus.value = ApiHealthStatus.offline;
      return CompileResponse(
        status: '-1',
        compilerError:
            'Compiler API is currently unreachable (${e.message ?? 'network error'}). '
            'Check your internet connection or configure a custom API URL in Settings.',
      );
    }
  }

  /// Returns a template from Wandbox or falls back to [FallbackCompilers].
  Future<String> getTemplate(String language, {String? templateName}) async {
    if (templateName != null && templateName.isNotEmpty) {
      try {
        final remote = await _apiService.fetchTemplate(templateName);
        if (remote != null && remote.isNotEmpty) {
          return remote;
        }
      } catch (_) {
        // Fall through to bundled template.
      }
    }
    return FallbackCompilers.templateFor(language);
  }

  Future<List<CompilerInfo>?> _loadCachedCompilers() async {
    try {
      final prefs = await _getPrefs();
      final raw = prefs.getString(_cachedCompilersKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CompilerInfo.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveCachedCompilers(List<CompilerInfo> compilers) async {
    try {
      final prefs = await _getPrefs();
      final encoded = jsonEncode(compilers.map((c) => c.toJson()).toList());
      await prefs.setString(_cachedCompilersKey, encoded);
    } catch (_) {
      // Ignore cache write failures.
    }
  }
}

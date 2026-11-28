import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../domain/compile_request.dart';
import '../domain/compile_response.dart';
import '../domain/compiler_model.dart';

/// Live connectivity state of the Wandbox API.
enum ApiHealthStatus { checking, online, degraded, offline }

/// Low-level HTTP client wrapping Wandbox REST endpoints via [Dio].
class WandboxApiService {
  WandboxApiService(this._dio);

  final Dio _dio;

  /// Updates the base URL (e.g. for custom Wandbox instances or CORS proxies).
  void updateBaseUrl(String baseUrl) {
    final trimmed = baseUrl.trim();
    if (trimmed.isNotEmpty) {
      _dio.options.baseUrl = trimmed;
    }
  }

  String get baseUrl => _dio.options.baseUrl;

  /// Checks whether the Wandbox API is reachable.
  Future<ApiHealthStatus> checkHealth() async {
    try {
      final response = await _dio.get<dynamic>(
        ApiConstants.listEndpoint,
        options: Options(
          receiveTimeout: ApiConstants.healthCheckTimeout,
          sendTimeout: ApiConstants.healthCheckTimeout,
        ),
      );
      if (response.statusCode == 200) {
        return ApiHealthStatus.online;
      }
      return ApiHealthStatus.degraded;
    } on DioException {
      return ApiHealthStatus.offline;
    } catch (_) {
      return ApiHealthStatus.offline;
    }
  }

  /// Fetches all available compilers from `GET /api/list.json`.
  Future<List<CompilerInfo>> fetchCompilers() async {
    final response = await _dio.get<List<dynamic>>(ApiConstants.listEndpoint);
    final data = response.data ?? const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(CompilerInfo.fromJson)
        .toList();
  }

  /// Submits code to `POST /api/compile.json`.
  Future<CompileResponse> compile(
    CompileRequest request, {
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.compileEndpoint,
      data: request.toJson(),
      cancelToken: cancelToken,
    );
    return CompileResponse.fromJson(response.data ?? const {});
  }

  /// Retrieves a saved snippet by permalink hash via `GET /api/permalink/:id`.
  Future<Map<String, dynamic>> fetchPermalink(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiConstants.permalinkEndpoint}/$id',
    );
    return response.data ?? const {};
  }

  /// Fetches starter boilerplate for a template name via `GET /api/template/:name`.
  Future<String?> fetchTemplate(String templateName) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiConstants.templateEndpoint}/$templateName',
    );
    return response.data?['code'] as String?;
  }
}

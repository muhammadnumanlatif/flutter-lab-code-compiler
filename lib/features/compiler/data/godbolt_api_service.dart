import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../domain/compile_request.dart';
import '../domain/compile_response.dart';
import '../domain/compiler_model.dart';
import 'wandbox_api_service.dart';

/// Free, no-API-key compiler & execution engine powered by Compiler Explorer (Godbolt).
class GodboltApiService {
  GodboltApiService(this._dio);

  final Dio _dio;

  static final Options _jsonHeaders = Options(
    headers: const {'Accept': 'application/json'},
  );

  /// Checks whether the Godbolt API is reachable.
  Future<ApiHealthStatus> checkHealth() async {
    try {
      final response = await _dio.get<dynamic>(
        ApiConstants.godboltLanguagesEndpoint,
        options: Options(
          headers: const {'Accept': 'application/json'},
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

  /// Fetches languages and compilers from Godbolt `/languages` and `/compilers`.
  Future<List<CompilerInfo>> fetchCompilers() async {
    final langResp = await _dio.get<List<dynamic>>(
      ApiConstants.godboltLanguagesEndpoint,
      options: _jsonHeaders,
    );
    final langMap = <String, String>{};
    for (final item in (langResp.data ?? const [])) {
      if (item is Map<String, dynamic>) {
        final id = item['id'] as String? ?? '';
        final name = item['name'] as String? ?? id;
        if (id.isNotEmpty) langMap[id] = name;
      }
    }

    final compResp = await _dio.get<List<dynamic>>(
      '${ApiConstants.godboltCompilersEndpoint}?fields=id,name,lang,semver,supportsExecute',
      options: _jsonHeaders,
    );
    final compilers = <CompilerInfo>[];
    final perLangCount = <String, int>{};

    for (final item in (compResp.data ?? const [])) {
      if (item is! Map<String, dynamic>) continue;
      if (item['supportsExecute'] != true) continue;
      final id = item['id'] as String? ?? '';
      final langId = item['lang'] as String? ?? '';
      final name = item['name'] as String? ?? id;
      final semver = item['semver'] as String? ?? '';
      if (id.isEmpty || langId.isEmpty) continue;

      final displayLang = langMap[langId] ?? _fallbackLangName(langId);
      // Keep up to 6 executable compilers per language so the dropdown stays fast & clean.
      final count = perLangCount[displayLang] ?? 0;
      if (count >= 6) continue;
      perLangCount[displayLang] = count + 1;

      compilers.add(
        CompilerInfo(
          name: id,
          language: displayLang,
          version: semver,
          displayName: name,
          displayCompileName: id,
        ),
      );
    }

    // Prioritize C++ / Python / Rust / Go / Dart / Java / JS near the top.
    const priority = [
      'C++',
      'C',
      'Python',
      'JavaScript',
      'TypeScript',
      'Rust',
      'Go',
      'Java',
      'Kotlin',
      'Swift',
      'Dart',
    ];
    compilers.sort((a, b) {
      final ia = priority.indexOf(a.language);
      final ib = priority.indexOf(b.language);
      if (ia != -1 && ib != -1) {
        if (ia != ib) return ia.compareTo(ib);
        // Prefer x86-64 / native compilers first within the same language
        final aNative = a.displayName.toLowerCase().contains('x86-64') ? 0 : 1;
        final bNative = b.displayName.toLowerCase().contains('x86-64') ? 0 : 1;
        return aNative.compareTo(bNative);
      }
      if (ia != -1) return -1;
      if (ib != -1) return 1;
      return a.language.compareTo(b.language);
    });

    return compilers;
  }

  /// Compiles and executes source code via `POST /compiler/:id/compile`.
  Future<CompileResponse> execute(
    CompileRequest request, {
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/compiler/${request.compiler}/compile',
      options: _jsonHeaders,
      cancelToken: cancelToken,
      data: {
        'source': request.code,
        'options': {
          if (request.compilerOptionRaw.trim().isNotEmpty)
            'userArguments': request.compilerOptionRaw.trim(),
          'executeParameters': {
            if (request.runtimeOptionRaw.trim().isNotEmpty)
              'args': request.runtimeOptionRaw.trim(),
            if (request.stdin.isNotEmpty) 'stdin': request.stdin,
          },
          'compilerOptions': {'executorRequest': true},
          'filters': {'execute': true},
        },
      },
    );

    final data = response.data ?? const {};
    final buildResult = data['buildResult'] as Map<String, dynamic>?;
    final didExecute = data['didExecute'] as bool? ?? false;

    final stdoutText = _extractLines(data['stdout']);
    final stderrText = _extractLines(data['stderr']);
    final buildStdout = _extractLines(buildResult?['stdout']);
    final buildStderr = _extractLines(buildResult?['stderr']);

    final exitCode = data['code'] ?? buildResult?['code'] ?? -1;

    return CompileResponse(
      status: exitCode.toString(),
      compilerOutput: buildStdout,
      compilerError: !didExecute && buildStderr.isNotEmpty ? buildStderr : '',
      compilerMessage: buildStderr.isNotEmpty ? buildStderr : buildStdout,
      programOutput: stdoutText,
      programError: didExecute ? stderrText : '',
      programMessage: stdoutText.isNotEmpty ? stdoutText : stderrText,
    );
  }

  String _extractLines(dynamic raw) {
    if (raw is! List) return '';
    return raw
        .whereType<Map<String, dynamic>>()
        .map((e) => e['text'] as String? ?? '')
        .join('\n');
  }

  String _fallbackLangName(String langId) {
    switch (langId.toLowerCase()) {
      case 'c++':
        return 'C++';
      case 'c':
        return 'C';
      case 'python':
        return 'Python';
      case 'rust':
        return 'Rust';
      case 'go':
        return 'Go';
      default:
        if (langId.isEmpty) return langId;
        return langId[0].toUpperCase() + langId.substring(1);
    }
  }
}

import 'package:dio/dio.dart';

import '../domain/compile_request.dart';
import '../domain/compile_response.dart';
import '../domain/compiler_model.dart';

/// Free, no-API-key fallback compiler engine using Piston (emkc.org).
class PistonApiService {
  PistonApiService(this._dio);

  static const String baseUrl = 'https://emkc.org/api/v2/piston';

  final Dio _dio;

  /// Fetches available runtimes from `GET /runtimes`.
  Future<List<CompilerInfo>> fetchRuntimes() async {
    final response = await _dio.get<List<dynamic>>('$baseUrl/runtimes');
    final data = response.data ?? const [];
    return data.whereType<Map<String, dynamic>>().map((e) {
      final lang = e['language'] as String? ?? '';
      final ver = e['version'] as String? ?? '';
      final displayLang = _normalizeLanguageName(lang);
      return CompilerInfo(
        name: '$lang@$ver',
        language: displayLang,
        version: ver,
        displayName: '$displayLang $ver (Piston)',
        displayCompileName: lang,
      );
    }).toList();
  }

  /// Executes code via `POST /execute`.
  Future<CompileResponse> execute(
    CompileRequest request, {
    CancelToken? cancelToken,
  }) async {
    final parts = request.compiler.split('@');
    final language = parts.first;
    final version = parts.length > 1 ? parts[1] : '*';

    final response = await _dio.post<Map<String, dynamic>>(
      '$baseUrl/execute',
      data: {
        'language': language,
        'version': version,
        'files': [
          {'content': request.code},
        ],
        if (request.stdin.isNotEmpty) 'stdin': request.stdin,
      },
      cancelToken: cancelToken,
    );

    final data = response.data ?? const {};
    final compile = data['compile'] as Map<String, dynamic>?;
    final run = data['run'] as Map<String, dynamic>? ?? const {};

    final exitCode = run['code'] ?? compile?['code'] ?? 0;

    return CompileResponse(
      status: exitCode.toString(),
      signal: run['signal'] as String?,
      compilerOutput: compile?['stdout'] as String? ?? '',
      compilerError: compile?['stderr'] as String? ?? '',
      compilerMessage: compile?['output'] as String? ?? '',
      programOutput: run['stdout'] as String? ?? '',
      programError: run['stderr'] as String? ?? '',
      programMessage: run['output'] as String? ?? '',
    );
  }

  String _normalizeLanguageName(String raw) {
    switch (raw.toLowerCase()) {
      case 'c++':
      case 'cpp':
        return 'C++';
      case 'c':
        return 'C';
      case 'python':
        return 'Python';
      case 'javascript':
        return 'JavaScript';
      case 'typescript':
        return 'TypeScript';
      case 'csharp':
      case 'c#':
        return 'C#';
      case 'bash':
        return 'Bash script';
      default:
        if (raw.isEmpty) return raw;
        return raw[0].toUpperCase() + raw.substring(1);
    }
  }
}

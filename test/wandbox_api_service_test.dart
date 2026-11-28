import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_lab_code_compiler/core/constants/api_constants.dart';
import 'package:flutter_lab_code_compiler/core/constants/fallback_compilers.dart';
import 'package:flutter_lab_code_compiler/features/compiler/data/compiler_repository.dart';
import 'package:flutter_lab_code_compiler/features/compiler/data/godbolt_api_service.dart';
import 'package:flutter_lab_code_compiler/features/compiler/data/wandbox_api_service.dart';
import 'package:flutter_lab_code_compiler/features/compiler/domain/compile_request.dart';
import 'package:flutter_lab_code_compiler/features/compiler/domain/compile_response.dart';
import 'package:flutter_lab_code_compiler/features/compiler/domain/compiler_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late WandboxApiService apiService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockDio = MockDio();
    when(() => mockDio.options).thenReturn(
      BaseOptions(baseUrl: ApiConstants.defaultBaseUrl),
    );
    apiService = WandboxApiService(mockDio);
  });

  group('Domain models', () {
    test('CompilerInfo parses switches and templates', () {
      final info = CompilerInfo.fromJson({
        'name': 'gcc-head',
        'language': 'C++',
        'version': '15.0.0',
        'display-name': 'gcc HEAD',
        'display-compile-command': 'g++ prog.cc',
        'switches': [
          {'type': 'single', 'name': 'warning', 'display-name': 'Warnings'},
        ],
        'templates': ['default'],
      });

      expect(info.name, 'gcc-head');
      expect(info.language, 'C++');
      expect(info.switches.length, 1);
      expect(info.templates, ['default']);
    });

    test('CompileRequest serializes non-empty fields', () {
      final req = CompileRequest(
        code: 'print(1)',
        compiler: 'cpython-3.13.0',
        stdin: '42',
        save: true,
      );
      final json = req.toJson();

      expect(json['code'], 'print(1)');
      expect(json['compiler'], 'cpython-3.13.0');
      expect(json['stdin'], '42');
      expect(json['save'], true);
      expect(json.containsKey('options'), false);
    });

    test('CompileResponse computes status helpers', () {
      final res = CompileResponse.fromJson({
        'status': '0',
        'program_output': 'Hello\n',
        'permlink': 'abc123',
        'url': 'https://wandbox.org/permlink/abc123',
      });

      expect(res.isSuccess, true);
      expect(res.hasCompilerError, false);
      expect(res.hasPermlink, true);
    });
  });

  group('WandboxApiService & CompilerRepository', () {
    test('checkHealth returns online on 200', () async {
      when(
        () => mockDio.get<dynamic>(
          ApiConstants.listEndpoint,
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: ApiConstants.listEndpoint),
          statusCode: 200,
        ),
      );

      expect(await apiService.checkHealth(), ApiHealthStatus.online);
    });

    test('CompilerRepository falls back to 35+ bundled languages when offline',
        () async {
      when(() => mockDio.get<List<dynamic>>(ApiConstants.listEndpoint))
          .thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiConstants.listEndpoint),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final repo = CompilerRepository(apiService);
      final compilers = await repo.getCompilers(forceRefresh: true);

      expect(compilers.length, greaterThanOrEqualTo(35));
      expect(repo.isUsingFallback.value, true);
      expect(repo.healthStatus.value, ApiHealthStatus.offline);
      expect(FallbackCompilers.templateFor('Python'), contains('print('));
    });

    test('GodboltApiService parses compile and execute response', () async {
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/compiler/g142/compile',
          options: any(named: 'options'),
          cancelToken: any(named: 'cancelToken'),
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/compiler/g142/compile'),
          statusCode: 200,
          data: {
            'code': 0,
            'didExecute': true,
            'stdout': [
              {'text': 'Hello from Godbolt!'},
            ],
            'stderr': <dynamic>[],
            'buildResult': {'code': 0, 'stdout': <dynamic>[], 'stderr': <dynamic>[]},
          },
        ),
      );

      final godbolt = GodboltApiService(mockDio);
      final res = await godbolt.execute(
        CompileRequest(code: 'int main(){}', compiler: 'g142'),
      );

      expect(res.isSuccess, true);
      expect(res.programOutput, 'Hello from Godbolt!');
    });
  });
}

import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../data/compiler_repository.dart';
import '../../data/wandbox_api_service.dart';
import '../../domain/compile_request.dart';
import '../../domain/compile_response.dart';
import '../../domain/compiler_model.dart';
import '../../../guide_character/mascot_controller.dart';
import '../../../snippets/snippet_controller.dart';
import 'editor_controller.dart';

/// GetX controller orchestrating compiler selection, execution, and health.
class CompilerController extends GetxController {
  CompilerController(this._repository, this._editorController);

  final CompilerRepository _repository;
  final EditorController _editorController;

  final RxList<CompilerInfo> compilers = <CompilerInfo>[].obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedLanguage = 'C++'.obs;
  final Rxn<CompilerInfo> selectedCompiler = Rxn<CompilerInfo>();

  final RxBool isLoadingCompilers = false.obs;
  final RxBool isCompiling = false.obs;
  final Rxn<CompileResponse> lastResponse = Rxn<CompileResponse>();
  final RxInt executionDurationMs = 0.obs;

  CancelToken? _activeCancelToken;

  Rx<ApiHealthStatus> get healthStatus => _repository.healthStatus;
  RxBool get isUsingFallback => _repository.isUsingFallback;

  List<String> get languages {
    final seen = <String>{};
    final result = <String>[];
    final q = searchQuery.value.trim().toLowerCase();
    for (final c in compilers) {
      if (q.isNotEmpty &&
          !c.language.toLowerCase().contains(q) &&
          !c.displayName.toLowerCase().contains(q)) {
        continue;
      }
      if (seen.add(c.language)) {
        result.add(c.language);
      }
    }
    return result;
  }

  List<CompilerInfo> get compilersForSelectedLanguage => compilers
      .where((c) => c.language == selectedLanguage.value)
      .toList();

  @override
  void onInit() {
    super.onInit();
    loadCompilers(forceRefresh: true);
  }

  Future<void> loadCompilers({bool forceRefresh = false}) async {
    isLoadingCompilers.value = true;
    try {
      final list = await _repository.getCompilers(forceRefresh: forceRefresh);
      compilers.assignAll(list);
      if (list.isNotEmpty && selectedCompiler.value == null) {
        await selectLanguage(list.first.language);
      }
    } finally {
      isLoadingCompilers.value = false;
    }
  }

  Future<void> refreshHealth() => _repository.refreshHealth();

  Future<void> selectLanguage(String language) async {
    selectedLanguage.value = language;
    final matching = compilers.where((c) => c.language == language).toList();
    if (matching.isNotEmpty) {
      selectedCompiler.value = matching.first;
    }
    _editorController.selectedSwitches.clear();
    final templateName = selectedCompiler.value?.templates.isNotEmpty == true
        ? selectedCompiler.value!.templates.first
        : null;
    final code = await _repository.getTemplate(
      language,
      templateName: templateName,
    );
    _editorController.setCodeAndLanguage(code, language);
  }

  void selectCompiler(CompilerInfo compiler) {
    selectedCompiler.value = compiler;
    _editorController.selectedSwitches.clear();
  }

  Future<void> resetTemplate() async {
    final code = await _repository.getTemplate(selectedLanguage.value);
    _editorController.setCodeAndLanguage(code, selectedLanguage.value);
  }

  Future<void> runCode({bool savePermalink = false}) async {
    final compiler = selectedCompiler.value;
    if (compiler == null || isCompiling.value) return;

    _activeCancelToken?.cancel();
    _activeCancelToken = CancelToken();

    isCompiling.value = true;
    if (Get.isRegistered<MascotController>()) {
      Get.find<MascotController>().onCompileStarted();
    }
    final sw = Stopwatch()..start();

    try {
      final request = CompileRequest(
        code: _editorController.codeController.text,
        compiler: compiler.name,
        options: _editorController.selectedSwitches.join(','),
        compilerOptionRaw: _editorController.compilerOptionRaw.value,
        runtimeOptionRaw: _editorController.runtimeOptionRaw.value,
        stdin: _editorController.stdinText.value,
        save: savePermalink,
      );

      final response = await _repository.compile(
        request,
        cancelToken: _activeCancelToken,
      );
      lastResponse.value = response;
      if (Get.isRegistered<MascotController>()) {
        Get.find<MascotController>().onCompileFinished(response);
      }
      if (Get.isRegistered<SnippetController>()) {
        await Get.find<SnippetController>().saveRun(
          language: selectedLanguage.value,
          compiler: compiler.name,
          code: _editorController.codeController.text,
          permlinkUrl: response.url,
        );
      }
    } on DioException catch (e) {
      if (!CancelToken.isCancel(e)) {
        lastResponse.value = CompileResponse(
          status: '-1',
          compilerError: e.message ?? 'Compilation failed',
        );
      }
    } finally {
      sw.stop();
      executionDurationMs.value = sw.elapsedMilliseconds;
      isCompiling.value = false;
    }
  }

  void cancelCompile() {
    _activeCancelToken?.cancel('Cancelled by user');
    isCompiling.value = false;
  }
}

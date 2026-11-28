import 'package:get/get.dart';

import '../compiler/presentation/controllers/editor_controller.dart';
import 'snippet_repository.dart';

/// GetX controller managing local snippet history and permalink loading.
class SnippetController extends GetxController {
  SnippetController(this._repository, this._editorController);

  final SnippetRepository _repository;
  final EditorController _editorController;

  final RxList<SavedSnippet> snippets = <SavedSnippet>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadSnippets();
  }

  Future<void> loadSnippets() async {
    snippets.assignAll(await _repository.getSnippets());
  }

  Future<void> saveRun({
    required String language,
    required String compiler,
    required String code,
    String? permlinkUrl,
  }) async {
    final snippet = SavedSnippet(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      language: language,
      compiler: compiler,
      code: code,
      permlinkUrl: permlinkUrl,
      createdAt: DateTime.now(),
    );
    await _repository.saveSnippet(snippet);
    await loadSnippets();
  }

  void loadIntoEditor(SavedSnippet snippet) {
    _editorController.setCodeAndLanguage(snippet.code, snippet.language);
  }

  Future<void> deleteSnippet(String id) async {
    await _repository.deleteSnippet(id);
    await loadSnippets();
  }
}

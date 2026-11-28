import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:get/get.dart';
import 'package:highlight/highlight.dart' show Mode;
import 'package:highlight/languages/bash.dart';
import 'package:highlight/languages/cpp.dart';
import 'package:highlight/languages/cs.dart';
import 'package:highlight/languages/dart.dart';
import 'package:highlight/languages/elixir.dart';
import 'package:highlight/languages/go.dart';
import 'package:highlight/languages/haskell.dart';
import 'package:highlight/languages/java.dart';
import 'package:highlight/languages/javascript.dart';
import 'package:highlight/languages/kotlin.dart';
import 'package:highlight/languages/lua.dart';
import 'package:highlight/languages/php.dart';
import 'package:highlight/languages/python.dart';
import 'package:highlight/languages/ruby.dart';
import 'package:highlight/languages/rust.dart';
import 'package:highlight/languages/scala.dart';
import 'package:highlight/languages/sql.dart';
import 'package:highlight/languages/swift.dart';
import 'package:highlight/languages/typescript.dart';

import '../../../../core/constants/fallback_compilers.dart';

/// GetX controller managing the code editor, flags, and stdin state.
class EditorController extends GetxController {
  late CodeController codeController;

  final RxString stdinText = ''.obs;
  final RxString compilerOptionRaw = ''.obs;
  final RxString runtimeOptionRaw = ''.obs;
  final RxSet<String> selectedSwitches = <String>{}.obs;
  final RxDouble fontSize = 14.0.obs;
  final RxString currentLanguage = 'C++'.obs;

  @override
  void onInit() {
    super.onInit();
    codeController = CodeController(
      text: FallbackCompilers.templateFor('C++'),
      language: cpp,
    );
  }

  @override
  void onClose() {
    codeController.dispose();
    super.onClose();
  }

  /// Updates the editor text and syntax highlighting mode for [language].
  void setCodeAndLanguage(String code, String language) {
    currentLanguage.value = language;
    codeController.language = _modeForLanguage(language);
    codeController.text = code;
  }

  void toggleSwitch(String token) {
    if (selectedSwitches.contains(token)) {
      selectedSwitches.remove(token);
    } else {
      selectedSwitches.add(token);
    }
  }

  void increaseFontSize() {
    if (fontSize.value < 24) fontSize.value += 1;
  }

  void decreaseFontSize() {
    if (fontSize.value > 10) fontSize.value -= 1;
  }

  void clearCode() {
    codeController.text = '';
  }

  Mode _modeForLanguage(String language) {
    switch (language.toLowerCase()) {
      case 'c++':
      case 'c':
        return cpp;
      case 'python':
        return python;
      case 'javascript':
      case 'coffeescript':
        return javascript;
      case 'typescript':
        return typescript;
      case 'rust':
        return rust;
      case 'go':
        return go;
      case 'java':
      case 'groovy':
        return java;
      case 'kotlin':
        return kotlin;
      case 'swift':
        return swift;
      case 'dart':
        return dart;
      case 'ruby':
      case 'crystal':
        return ruby;
      case 'php':
        return php;
      case 'c#':
        return cs;
      case 'haskell':
        return haskell;
      case 'scala':
        return scala;
      case 'elixir':
        return elixir;
      case 'lua':
        return lua;
      case 'bash script':
        return bash;
      case 'sql':
        return sql;
      default:
        return cpp;
    }
  }
}

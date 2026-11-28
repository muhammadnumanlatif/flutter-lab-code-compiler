import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/compiler/data/compiler_repository.dart';
import '../../features/compiler/data/godbolt_api_service.dart';
import '../../features/compiler/data/wandbox_api_service.dart';
import '../../features/compiler/presentation/controllers/compiler_controller.dart';
import '../../features/compiler/presentation/controllers/editor_controller.dart';
import '../../features/guide_character/mascot_controller.dart';
import '../../features/settings/settings_controller.dart';
import '../../features/snippets/snippet_controller.dart';
import '../../features/snippets/snippet_repository.dart';
import '../constants/api_constants.dart';

/// Top-level theme & app shell controller initialized by [AppBindings].
class AppShellController extends GetxController {
  final Rx<ThemeMode> themeMode = ThemeMode.dark.obs;

  void toggleTheme() {
    themeMode.value = themeMode.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    Get.changeThemeMode(themeMode.value);
  }
}

/// Global GetX dependency bindings registered at app startup.
class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<Dio>(
      () => Dio(
        BaseOptions(
          baseUrl: ApiConstants.defaultBaseUrl,
          connectTimeout: ApiConstants.healthCheckTimeout,
          receiveTimeout: ApiConstants.compileTimeout,
          headers: const {'Content-Type': 'application/json'},
        ),
      ),
      fenix: true,
    );
    Get.lazyPut<WandboxApiService>(
      () => WandboxApiService(Get.find<Dio>()),
      fenix: true,
    );
    Get.lazyPut<GodboltApiService>(
      () => GodboltApiService(Get.find<Dio>()),
      fenix: true,
    );
    Get.lazyPut<CompilerRepository>(
      () => CompilerRepository(
        Get.find<WandboxApiService>(),
        godboltService: Get.find<GodboltApiService>(),
      ),
      fenix: true,
    );
    Get.put<AppShellController>(AppShellController(), permanent: true);
    Get.put<SettingsController>(
      SettingsController(Get.find<WandboxApiService>()),
      permanent: true,
    );
    Get.put<EditorController>(EditorController(), permanent: true);
    Get.put<SnippetController>(
      SnippetController(
        SnippetRepository(),
        Get.find<EditorController>(),
      ),
      permanent: true,
    );
    Get.put<MascotController>(MascotController(), permanent: true);
    Get.put<CompilerController>(
      CompilerController(
        Get.find<CompilerRepository>(),
        Get.find<EditorController>(),
      ),
      permanent: true,
    );
  }
}

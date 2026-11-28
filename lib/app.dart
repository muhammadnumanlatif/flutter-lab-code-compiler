import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/bindings/app_bindings.dart';
import 'core/theme/app_theme.dart';
import 'features/compiler/presentation/screens/ide_workspace_screen.dart';

/// Named routes for the Flutter Lab Code Compiler app.
abstract class AppRoutes {
  static const String home = '/';
  static const String snippet = '/snippet/:id';
}

/// Root GetX application widget.
class FlutterLabCompilerApp extends StatelessWidget {
  const FlutterLabCompilerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Lab Code Compiler',
      debugShowCheckedModeBanner: false,
      initialBinding: AppBindings(),
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      initialRoute: AppRoutes.home,
      getPages: [
        GetPage<void>(
          name: AppRoutes.home,
          page: () => const IdeWorkspaceScreen(),
        ),
        GetPage<void>(
          name: AppRoutes.snippet,
          page: () => IdeWorkspaceScreen(snippetId: Get.parameters['id']),
        ),
      ],
    );
  }
}

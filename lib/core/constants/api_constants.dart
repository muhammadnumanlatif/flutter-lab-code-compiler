/// Compiler Explorer (Godbolt) & Wandbox API endpoints and branding constants.
class ApiConstants {
  ApiConstants._();

  static const String defaultBaseUrl = 'https://godbolt.org/api';
  static const String godboltLanguagesEndpoint = '/languages';
  static const String godboltCompilersEndpoint = '/compilers';

  // Legacy Wandbox endpoints (kept for custom Wandbox server compatibility)
  static const String listEndpoint = '/list.json';
  static const String compileEndpoint = '/compile.json';
  static const String compileStreamEndpoint = '/compile.ndjson';
  static const String permalinkEndpoint = '/permlink';
  static const String templateEndpoint = '/template';

  static const Duration healthCheckTimeout = Duration(seconds: 8);
  static const Duration compileTimeout = Duration(seconds: 30);

  static const String authorName = 'Flutter Lab';
  static const String authorWebsite = 'https://flutter-lab.com';
  static const String wandboxDocsUrl =
      'https://github.com/melpon/wandbox/blob/master/kennel2/API.rst';
  static const String logoAssetPath = 'assets/images/flutter-lab-light-logo.png';
}

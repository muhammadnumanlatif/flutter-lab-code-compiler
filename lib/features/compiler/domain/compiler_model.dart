import 'dart:convert';

/// Represents a single compiler entry returned by GET /api/list.json.
class CompilerInfo {
  CompilerInfo({
    required this.name,
    required this.language,
    required this.version,
    required this.displayName,
    required this.displayCompileName,
    this.switches = const [],
    this.templates = const [],
  });

  factory CompilerInfo.fromJson(Map<String, dynamic> json) => CompilerInfo(
        name: json['name'] as String? ?? '',
        language: json['language'] as String? ?? '',
        version: json['version'] as String? ?? '',
        displayName: json['display-name'] as String? ?? '',
        displayCompileName:
            json['display-compile-command'] as String? ?? '',
        switches: (json['switches'] as List<dynamic>?)
                ?.map((e) => CompilerSwitch.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        templates: (json['templates'] as List<dynamic>?)
                ?.cast<String>() ??
            [],
      );

  final String name;
  final String language;
  final String version;
  final String displayName;
  final String displayCompileName;
  final List<CompilerSwitch> switches;
  final List<String> templates;

  Map<String, dynamic> toJson() => {
        'name': name,
        'language': language,
        'version': version,
        'display-name': displayName,
        'display-compile-command': displayCompileName,
        'switches': switches.map((s) => s.toJson()).toList(),
        'templates': templates,
      };

  String toJsonString() => jsonEncode(toJson());

  @override
  String toString() => 'CompilerInfo($name, $language, $version)';
}

/// A compiler switch/option available for a given compiler.
class CompilerSwitch {
  CompilerSwitch({
    required this.type,
    this.name,
    this.displayName,
    this.defaultValue,
    this.options = const [],
  });

  factory CompilerSwitch.fromJson(Map<String, dynamic> json) => CompilerSwitch(
        type: json['type'] as String? ?? '',
        name: json['name'] as String?,
        displayName: json['display-name'] as String?,
        defaultValue: json['default'],
        options: (json['options'] as List<dynamic>?)
                ?.map((e) => SwitchOption.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );

  final String type;
  final String? name;
  final String? displayName;
  final dynamic defaultValue;
  final List<SwitchOption> options;

  Map<String, dynamic> toJson() => {
        'type': type,
        if (name != null) 'name': name,
        if (displayName != null) 'display-name': displayName,
        if (defaultValue != null) 'default': defaultValue,
        if (options.isNotEmpty)
          'options': options.map((o) => o.toJson()).toList(),
      };
}

/// One option within a select-type compiler switch.
class SwitchOption {
  SwitchOption({required this.name, required this.displayName});

  factory SwitchOption.fromJson(Map<String, dynamic> json) => SwitchOption(
        name: json['name'] as String? ?? '',
        displayName: json['display-name'] as String? ?? '',
      );

  final String name;
  final String displayName;

  Map<String, dynamic> toJson() => {'name': name, 'display-name': displayName};
}

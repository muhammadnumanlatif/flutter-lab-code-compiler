import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A locally saved code snippet or Wandbox permalink run.
class SavedSnippet {
  SavedSnippet({
    required this.id,
    required this.language,
    required this.compiler,
    required this.code,
    required this.createdAt,
    this.permlinkUrl,
  });

  factory SavedSnippet.fromJson(Map<String, dynamic> json) => SavedSnippet(
        id: json['id'] as String? ?? '',
        language: json['language'] as String? ?? 'C++',
        compiler: json['compiler'] as String? ?? '',
        code: json['code'] as String? ?? '',
        permlinkUrl: json['permlinkUrl'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  final String id;
  final String language;
  final String compiler;
  final String code;
  final String? permlinkUrl;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'language': language,
        'compiler': compiler,
        'code': code,
        if (permlinkUrl != null) 'permlinkUrl': permlinkUrl,
        'createdAt': createdAt.toIso8601String(),
      };
}

/// Persists recent snippets and Wandbox permalinks in [SharedPreferences].
class SnippetRepository {
  SnippetRepository({SharedPreferences? prefs}) : _prefs = prefs;

  static const String _storageKey = 'flutter_lab_saved_snippets_v1';
  static const int _maxSnippets = 30;

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<List<SavedSnippet>> getSnippets() async {
    try {
      final prefs = await _getPrefs();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(SavedSnippet.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSnippet(SavedSnippet snippet) async {
    final current = await getSnippets();
    final updated = [
      snippet,
      ...current.where((s) => s.id != snippet.id),
    ].take(_maxSnippets).toList();
    await _persist(updated);
  }

  Future<void> deleteSnippet(String id) async {
    final current = await getSnippets();
    await _persist(current.where((s) => s.id != id).toList());
  }

  Future<void> _persist(List<SavedSnippet> snippets) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _storageKey,
      jsonEncode(snippets.map((s) => s.toJson()).toList()),
    );
  }
}

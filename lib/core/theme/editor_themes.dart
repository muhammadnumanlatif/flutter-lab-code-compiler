import 'package:flutter/material.dart';

/// Syntax highlighting color maps for Dark and Light IDE modes.
class EditorThemes {
  EditorThemes._();

  static const Map<String, TextStyle> dark = {
    'root': TextStyle(
      backgroundColor: Color(0xFF0B1120),
      color: Color(0xFFE2E8F0),
    ),
    'keyword': TextStyle(
      color: Color(0xFF38BDF8),
      fontWeight: FontWeight.w600,
    ),
    'built_in': TextStyle(color: Color(0xFF818CF8)),
    'type': TextStyle(color: Color(0xFF34D399)),
    'literal': TextStyle(color: Color(0xFFF472B6)),
    'number': TextStyle(color: Color(0xFFFBBF24)),
    'string': TextStyle(color: Color(0xFF4ADE80)),
    'comment': TextStyle(
      color: Color(0xFF64748B),
      fontStyle: FontStyle.italic,
    ),
    'title': TextStyle(color: Color(0xFF60A5FA)),
    'params': TextStyle(color: Color(0xFFE2E8F0)),
    'meta': TextStyle(color: Color(0xFFA78BFA)),
  };

  static const Map<String, TextStyle> light = {
    'root': TextStyle(
      backgroundColor: Color(0xFFFFFFFF),
      color: Color(0xFF0F172A),
    ),
    'keyword': TextStyle(
      color: Color(0xFF0284C7),
      fontWeight: FontWeight.w600,
    ),
    'built_in': TextStyle(color: Color(0xFF4F46E5)),
    'type': TextStyle(color: Color(0xFF059669)),
    'literal': TextStyle(color: Color(0xFFDB2777)),
    'number': TextStyle(color: Color(0xFFD97706)),
    'string': TextStyle(color: Color(0xFF16A34A)),
    'comment': TextStyle(
      color: Color(0xFF94A3B8),
      fontStyle: FontStyle.italic,
    ),
    'title': TextStyle(color: Color(0xFF2563EB)),
    'params': TextStyle(color: Color(0xFF0F172A)),
    'meta': TextStyle(color: Color(0xFF7C3AED)),
  };
}

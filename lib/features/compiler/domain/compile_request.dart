/// Payload for POST /api/compile.json
class CompileRequest {
  CompileRequest({
    required this.code,
    required this.compiler,
    this.options = '',
    this.compilerOptionRaw = '',
    this.runtimeOptionRaw = '',
    this.stdin = '',
    this.save = false,
  });

  final String code;
  final String compiler;

  /// Comma-separated option tokens (e.g. "warning,optimize").
  final String options;

  /// Raw newline-separated compiler flags.
  final String compilerOptionRaw;

  /// Raw newline-separated runtime flags passed to the binary.
  final String runtimeOptionRaw;

  /// Standard input text fed into the program.
  final String stdin;

  /// If true, Wandbox generates a shareable permalink.
  final bool save;

  Map<String, dynamic> toJson() => {
        'code': code,
        'compiler': compiler,
        if (options.isNotEmpty) 'options': options,
        if (compilerOptionRaw.isNotEmpty)
          'compiler-option-raw': compilerOptionRaw,
        if (runtimeOptionRaw.isNotEmpty)
          'runtime-option-raw': runtimeOptionRaw,
        if (stdin.isNotEmpty) 'stdin': stdin,
        'save': save,
      };

  CompileRequest copyWith({
    String? code,
    String? compiler,
    String? options,
    String? compilerOptionRaw,
    String? runtimeOptionRaw,
    String? stdin,
    bool? save,
  }) =>
      CompileRequest(
        code: code ?? this.code,
        compiler: compiler ?? this.compiler,
        options: options ?? this.options,
        compilerOptionRaw: compilerOptionRaw ?? this.compilerOptionRaw,
        runtimeOptionRaw: runtimeOptionRaw ?? this.runtimeOptionRaw,
        stdin: stdin ?? this.stdin,
        save: save ?? this.save,
      );
}

/// Parsed response from POST /api/compile.json
class CompileResponse {
  CompileResponse({
    required this.status,
    this.signal,
    this.compilerOutput = '',
    this.compilerError = '',
    this.compilerMessage = '',
    this.programOutput = '',
    this.programError = '',
    this.programMessage = '',
    this.permlink,
    this.url,
  });

  factory CompileResponse.fromJson(Map<String, dynamic> json) =>
      CompileResponse(
        status: json['status'] as String? ?? '',
        signal: json['signal'] as String?,
        compilerOutput: json['compiler_output'] as String? ?? '',
        compilerError: json['compiler_error'] as String? ?? '',
        compilerMessage: json['compiler_message'] as String? ?? '',
        programOutput: json['program_output'] as String? ?? '',
        programError: json['program_error'] as String? ?? '',
        programMessage: json['program_message'] as String? ?? '',
        permlink: json['permlink'] as String?,
        url: json['url'] as String?,
      );

  /// Process exit code as string (e.g. "0" = success).
  final String status;

  /// Termination signal if crashed (e.g. "Segmentation fault").
  final String? signal;
  final String compilerOutput;
  final String compilerError;

  /// Merged compiler stdout + stderr.
  final String compilerMessage;
  final String programOutput;
  final String programError;

  /// Merged program stdout + stderr.
  final String programMessage;

  /// Wandbox permalink hash (only present when save: true).
  final String? permlink;

  /// Full browser URL for the snippet (only present when save: true).
  final String? url;

  bool get isSuccess => status == '0' && signal == null;
  bool get hasCompilerError => compilerError.isNotEmpty;
  bool get hasRuntimeError => programError.isNotEmpty;
  bool get hasPermlink => permlink != null && permlink!.isNotEmpty;
}

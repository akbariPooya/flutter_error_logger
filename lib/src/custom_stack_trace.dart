class CustomStackTrace implements StackTrace {
  final List<String> frames;

  CustomStackTrace(this.frames);

  @override
  String toString() => frames.join("\n");

  static CustomStackTrace fromStackTraceListString(List<dynamic> frames) {
    return CustomStackTrace(frames.map((e) => e.toString()).toList());
  }
}
/// Một bản app tự sao lưu, nằm trong máy.
class AutoBackup {
  final String path;
  final DateTime time;
  final int words;

  const AutoBackup({required this.path, required this.time, required this.words});
}

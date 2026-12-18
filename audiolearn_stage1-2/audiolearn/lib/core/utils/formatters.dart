String _two(int n) => n.toString().padLeft(2, '0');

/// 20:14 ou 1:05:09
String formatClock(Duration d) {
  final total = d.inSeconds < 0 ? 0 : d.inSeconds;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  return h > 0 ? '$h:${_two(m)}:${_two(s)}' : '${_two(m)}:${_two(s)}';
}

/// 28 min restantes / 1h 05 restantes
String formatRemaining(Duration d) {
  final minutes = (d.inSeconds / 60).ceil();
  if (minutes <= 0) return 'Terminé';
  if (minutes >= 60) {
    return '${minutes ~/ 60}h ${_two(minutes % 60)} restantes';
  }
  return minutes == 1 ? '1 min restante' : '$minutes min restantes';
}

String formatSpeed(double speed) => '${speed}x';

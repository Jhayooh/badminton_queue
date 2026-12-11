String formatMatchElapsed(Duration? elapsed) {
  if (elapsed == null) return 'Elapsed time unavailable';
  final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
  final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds elapsed';
}

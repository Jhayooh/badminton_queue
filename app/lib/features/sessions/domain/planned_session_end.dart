DateTime resolveNewSessionEnd(
  DateTime localStart, {
  required int hour,
  required int minute,
}) {
  final comparison = (hour * 60 + minute).compareTo(
    localStart.hour * 60 + localStart.minute,
  );
  if (comparison == 0) return localStart;

  return DateTime(
    localStart.year,
    localStart.month,
    localStart.day + (comparison < 0 ? 1 : 0),
    hour,
    minute,
  );
}

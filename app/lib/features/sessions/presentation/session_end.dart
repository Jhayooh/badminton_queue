// ignore: deprecated_member_use
import 'package:flutter/material.dart';

String formatNewSessionEnd(BuildContext context, DateTime start, DateTime end) {
  final time = TimeOfDay.fromDateTime(end).format(context);
  return DateUtils.isSameDay(start, end) ? time : '$time (next day)';
}

String formatSessionEnd(BuildContext context, DateTime end) {
  final local = end.toLocal();
  final localization = MaterialLocalizations.of(context);
  final date = localization.formatMediumDate(local);
  final time = localization.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '$date, $time';
}

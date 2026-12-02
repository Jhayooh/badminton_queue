// ignore: deprecated_member_use
import 'package:flutter/material.dart';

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

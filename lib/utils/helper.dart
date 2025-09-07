import 'package:flutter/material.dart';

void unfocus() => FocusManager.instance.primaryFocus?.unfocus();

int? intParse(String text) {
  final raw = text.replaceAll(RegExp(r'[^0-9\-]'), '');
  return int.tryParse(raw);
}

int _daysInMonth(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

DateTime _clampedDate(int year, int month, int day) {
  final last = _daysInMonth(DateTime(year, month, 1));
  final d = day.clamp(1, last);
  return DateTime(year, month, d);
}

/// Returns [start, endExclusive] for the current cycle.
/// Example (cutOff=15, today Sep 7): Aug 15 00:00 .. Sep 15 00:00
({DateTime start, DateTime endExclusive}) currentCycle(
  int cutOffDay,
  DateTime now,
) {
  final day = cutOffDay.clamp(1, 31);
  if (now.day >= day) {
    final start = _clampedDate(now.year, now.month, day);
    final endEx = _clampedDate(now.year, now.month + 1, day);
    return (start: start, endExclusive: endEx);
  } else {
    final start = _clampedDate(now.year, now.month - 1, day);
    final endEx = _clampedDate(now.year, now.month, day);
    return (start: start, endExclusive: endEx);
  }
}

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// Injectable "now", so day boundaries are testable.
typedef Clock = DateTime Function();

@Riverpod(keepAlive: true)
Clock clock(Ref ref) => DateTime.now;

/// Local calendar day containing [moment], as a half-open range `[start, end)`.
///
/// Built from date parts rather than `Duration(days: 1)` so it stays correct
/// on daylight-saving days (23 or 25 hours long).
({DateTime start, DateTime end}) localDayRange(DateTime moment) {
  final local = moment.toLocal();
  return (
    start: DateTime(local.year, local.month, local.day),
    end: DateTime(local.year, local.month, local.day + 1),
  );
}

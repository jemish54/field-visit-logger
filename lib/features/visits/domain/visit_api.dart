import '../../../core/result.dart';
import 'visit.dart';

/// Remote endpoint that accepts visits.
///
/// Implementations must be idempotent on [Visit.id]: uploading the same visit
/// twice (e.g. after the app died before seeing the response) stores it once.
abstract interface class VisitApi {
  Future<Result<void>> upload(Visit visit);
}

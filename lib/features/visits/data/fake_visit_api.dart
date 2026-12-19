import 'dart:convert';

import '../../../core/result.dart';
import '../domain/visit.dart';
import '../domain/visit_api.dart';
import 'photo_store.dart';

/// In-memory stand-in for the visits endpoint.
///
/// Behaves like a real idempotent server: it stores the JSON payload keyed by
/// the visit id, so a resend overwrites instead of duplicating. Reviewer
/// controls decide whether the "network" is up and whether the server errors.
class FakeVisitApi implements VisitApi {
  FakeVisitApi({
    required this._isOnline,
    required this._failRequests,
    this.latency = Duration.zero,
    this._photos,
  });

  final bool Function() _isOnline;
  final bool Function() _failRequests;
  final Duration latency;
  final PhotoStore? _photos;

  /// What the "server" has stored, keyed by visit id.
  final Map<String, Map<String, Object?>> stored = {};

  /// Requests that reached the server (successful or not).
  int requestCount = 0;

  @override
  Future<Result<void>> upload(Visit visit) async {
    if (!_isOnline()) return const Err(NetworkFailure());
    requestCount++;
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    // Signal can drop while the request is in flight.
    if (!_isOnline()) return const Err(NetworkFailure());
    if (_failRequests()) return const Err(ServerFailure(503));

    // Round-trip through a JSON string, exactly what would go over the wire.
    final payload = jsonDecode(jsonEncode(visit.toJson()));
    stored[visit.id] = {
      ...payload as Map<String, Object?>,
      // A real API would upload the photo (multipart or a pre-signed URL)
      // and keep its URL; the stub records the bytes it would receive.
      'photoBytes': ?await _photoBytes(visit.photoFile),
    };
    return const Ok(null);
  }

  Future<int?> _photoBytes(String? relative) async {
    final file = relative == null ? null : _photos?.resolve(relative);
    return file != null && await file.exists() ? file.length() : null;
  }
}

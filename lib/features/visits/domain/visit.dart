import 'package:freezed_annotation/freezed_annotation.dart';

part 'visit.freezed.dart';
part 'visit.g.dart';

enum Outcome {
  order('Order placed'),
  followUp('Follow up'),
  noSale('No sale'),
  closed('Shop closed');

  const Outcome(this.label);
  final String label;
}

/// Lifecycle of a visit's upload. Every visit starts as [pending] on device.
///
/// pending ──▶ syncing ──▶ synced
///    ▲           │
///    └───────────┤ (retryable error, or app killed mid-request)
///                ▼
///             failed ── manual retry ──▶ pending
enum SyncStatus { pending, syncing, synced, failed }

@freezed
abstract class Visit with _$Visit {
  const factory Visit({
    /// Client-generated UUID; doubles as the server's idempotency key.
    required String id,
    required String shopName,
    required Outcome outcome,
    required String note,
    required DateTime createdAt,

    /// Shop-front photo, relative to the app's photo store.
    @_local String? photoFile,

    // Device-only bookkeeping below: never sent to the server.
    @_local @Default(SyncStatus.pending) SyncStatus syncStatus,

    /// Failed server attempts since the last success or manual retry.
    @_local @Default(0) int attempts,
    @_local String? lastError,
  }) = _Visit;

  /// The JSON payload is the server contract (see `FakeVisitApi`).
  factory Visit.fromJson(Map<String, dynamic> json) => _$VisitFromJson(json);
}

const _local = JsonKey(includeFromJson: false, includeToJson: false);

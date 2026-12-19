// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NetworkOnline)
final networkOnlineProvider = NetworkOnlineProvider._();

final class NetworkOnlineProvider
    extends $NotifierProvider<NetworkOnline, bool> {
  NetworkOnlineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'networkOnlineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$networkOnlineHash();

  @$internal
  @override
  NetworkOnline create() => NetworkOnline();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$networkOnlineHash() => r'838582cb6040efb5baade1977a4d56a6682b05f2';

abstract class _$NetworkOnline extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ServerErrors)
final serverErrorsProvider = ServerErrorsProvider._();

final class ServerErrorsProvider extends $NotifierProvider<ServerErrors, bool> {
  ServerErrorsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverErrorsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverErrorsHash();

  @$internal
  @override
  ServerErrors create() => ServerErrors();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$serverErrorsHash() => r'b1b61a3464a0af13ecbdca09794725058925b95e';

abstract class _$ServerErrors extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(visitApi)
final visitApiProvider = VisitApiProvider._();

final class VisitApiProvider
    extends $FunctionalProvider<VisitApi, VisitApi, VisitApi>
    with $Provider<VisitApi> {
  VisitApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visitApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visitApiHash();

  @$internal
  @override
  $ProviderElement<VisitApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VisitApi create(Ref ref) {
    return visitApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VisitApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VisitApi>(value),
    );
  }
}

String _$visitApiHash() => r'9492eeb8c7a46401a9b9582cc0bfe9062eb76811';

@ProviderFor(visitRepository)
final visitRepositoryProvider = VisitRepositoryProvider._();

final class VisitRepositoryProvider
    extends
        $FunctionalProvider<VisitRepository, VisitRepository, VisitRepository>
    with $Provider<VisitRepository> {
  VisitRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visitRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visitRepositoryHash();

  @$internal
  @override
  $ProviderElement<VisitRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VisitRepository create(Ref ref) {
    return visitRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VisitRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VisitRepository>(value),
    );
  }
}

String _$visitRepositoryHash() => r'11e870117f391bbe7cf8148986fba595d2ace189';

/// Created at app start (see `App`): recovers interrupted uploads, flushes the
/// queue, and flushes again whenever the network comes back.

@ProviderFor(syncEngine)
final syncEngineProvider = SyncEngineProvider._();

/// Created at app start (see `App`): recovers interrupted uploads, flushes the
/// queue, and flushes again whenever the network comes back.

final class SyncEngineProvider
    extends $FunctionalProvider<SyncEngine, SyncEngine, SyncEngine>
    with $Provider<SyncEngine> {
  /// Created at app start (see `App`): recovers interrupted uploads, flushes the
  /// queue, and flushes again whenever the network comes back.
  SyncEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncEngineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncEngineHash();

  @$internal
  @override
  $ProviderElement<SyncEngine> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncEngine create(Ref ref) {
    return syncEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncEngine>(value),
    );
  }
}

String _$syncEngineHash() => r'471bb16911b2b0f30725ca089fe0aa0dfe08f025';

@ProviderFor(todayVisits)
final todayVisitsProvider = TodayVisitsProvider._();

final class TodayVisitsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Visit>>,
          List<Visit>,
          Stream<List<Visit>>
        >
    with $FutureModifier<List<Visit>>, $StreamProvider<List<Visit>> {
  TodayVisitsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayVisitsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayVisitsHash();

  @$internal
  @override
  $StreamProviderElement<List<Visit>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Visit>> create(Ref ref) {
    return todayVisits(ref);
  }
}

String _$todayVisitsHash() => r'85d8060c7c3278a4a469d253038373d8417bdd44';

@ProviderFor(recentShops)
final recentShopsProvider = RecentShopsProvider._();

final class RecentShopsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          Stream<List<String>>
        >
    with $FutureModifier<List<String>>, $StreamProvider<List<String>> {
  RecentShopsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentShopsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentShopsHash();

  @$internal
  @override
  $StreamProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<String>> create(Ref ref) {
    return recentShops(ref);
  }
}

String _$recentShopsHash() => r'e6176f6e1d4cab1b0a609f94f1896f7f5f2bc6c2';

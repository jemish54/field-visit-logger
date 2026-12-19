import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'photo_store.g.dart';

/// Durable home for shop-front photos.
///
/// Pickers hand back temporary files the OS may purge, so photos are copied
/// here before the visit is saved. The database stores paths *relative* to
/// [root]: iOS can move the app container (changing absolute paths) when the
/// app is updated.
class PhotoStore {
  PhotoStore(this.root);

  final Directory root;

  /// Copies a picked image into app storage; returns its relative path.
  Future<String> keep(String pickedPath) async {
    final relative = 'photos/${const Uuid().v4()}.jpg';
    final target = resolve(relative);
    await target.parent.create(recursive: true);
    await File(pickedPath).copy(target.path);
    return relative;
  }

  File resolve(String relative) => File('${root.path}/$relative');
}

/// Needs the documents directory, which is async: provided in `main()`.
@Riverpod(keepAlive: true)
PhotoStore photoStore(Ref ref) =>
    throw UnimplementedError('Override photoStoreProvider in main()');

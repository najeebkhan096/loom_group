import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/firebase/firebase_failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/draft_image.dart';
import '../../domain/repositories/product_image_store.dart';

/// [ProductImageStore] backed by Firebase Storage.
///
/// Photos go under [folder] with random, never reused names, so a URL
/// always shows the same picture and can be cached for a year. Who may
/// upload, and what, is decided by `storage.rules`, from the `admin` claim
/// in the admin's ID token.
///
/// A token issued before the claim was granted doesn't carry it yet, so a
/// refused upload refreshes the token once and tries again.
class FirebaseProductImageStore implements ProductImageStore {
  FirebaseProductImageStore(this._storage, this._auth, {Random? random})
    : _random = random ?? Random.secure();

  final FirebaseStorage _storage;
  final FirebaseAuth _auth;
  final Random _random;

  static const String folder = 'product-images';

  @override
  Future<Result<String>> upload(PickedImage image) =>
      _guard(() => _withFreshTokenOnRefusal(() => _upload(image)));

  Future<String> _upload(PickedImage image) async {
    final reference = _storage.ref(folder).child(_newName(image));
    await reference.putData(
      image.bytes,
      SettableMetadata(
        contentType: image.contentType,
        cacheControl: 'public, max-age=31536000, immutable',
      ),
    );
    return reference.getDownloadURL();
  }

  Future<T> _withFreshTokenOnRefusal<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error) {
      final user = _auth.currentUser;
      if (error.code != 'unauthorized' || user == null) rethrow;
      await user.getIdToken(true);
      return action();
    }
  }

  @override
  Future<Result<void>> delete(String url) => _guard(() async {
    final reference = _ownReference(url);
    if (reference == null) return;
    try {
      await _withFreshTokenOnRefusal(reference.delete);
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found') rethrow;
    }
  });

  /// The storage object behind [url], when it is one of this store's
  /// photos.
  Reference? _ownReference(String url) {
    if (!url.startsWith('https://firebasestorage.googleapis.com/') &&
        !url.startsWith('gs://')) {
      return null;
    }
    try {
      final reference = _storage.refFromURL(url);
      return reference.fullPath.startsWith('$folder/') ? reference : null;
    } on Object {
      return null;
    }
  }

  String _newName(PickedImage image) {
    final stamp = DateTime.now().toUtc().millisecondsSinceEpoch;
    final suffix = List.generate(
      12,
      (_) => _random.nextInt(36).toRadixString(36),
    ).join();
    return '$stamp-$suffix.${image.extension}';
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on FirebaseException catch (error) {
      return FailureResult(failureFromFirebase(error));
    } on Exception catch (error) {
      return FailureResult(UnexpectedFailure(error.toString()));
    }
  }
}

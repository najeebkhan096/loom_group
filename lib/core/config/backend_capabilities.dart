/// What the connected backend supports.
///
/// Phase 1 ships without a backend: the catalogue is read from a bundled
/// file, and nothing can be written or signed into. Screens read this to
/// explain that up front, instead of letting people discover it through a
/// failed action.
///
/// It is registered next to the repositories, so the two always change
/// together: registering a Firebase or API repository in Phase 2 means
/// registering [BackendCapabilities.full] with it.
class BackendCapabilities {
  const BackendCapabilities({
    this.supportsSignIn = false,
    this.supportsWrites = false,
  });

  /// Phase 1: read-only bundled data, no accounts.
  static const BackendCapabilities none = BackendCapabilities();

  /// A backend with accounts and catalogue writes.
  static const BackendCapabilities full = BackendCapabilities(
    supportsSignIn: true,
    supportsWrites: true,
  );

  final bool supportsSignIn;
  final bool supportsWrites;

  bool get isReadOnly => !supportsWrites;

  /// Without accounts there is nothing to protect, so the admin can be
  /// explored in a read-only preview. With accounts, sign-in is required.
  bool get allowsPreview => !supportsSignIn;
}

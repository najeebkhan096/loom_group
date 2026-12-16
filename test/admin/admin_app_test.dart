import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/admin/admin_app.dart';
import 'package:loom_group/admin/routing/admin_routes.dart';
import 'package:loom_group/core/config/backend_capabilities.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/admin_auth/presentation/pages/sign_in_page.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/draft_image.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/product_draft.dart';
import 'package:loom_group/features/catalogue_admin/presentation/pages/admin_products_page.dart';
import 'package:loom_group/features/catalogue_admin/presentation/pages/dashboard_page.dart';
import 'package:loom_group/features/catalogue_admin/presentation/pages/product_form_page.dart';
import 'package:loom_group/features/catalogue_admin/presentation/widgets/product_draft_messages.dart';

import '../helpers/admin_test_dependencies.dart';
import '../helpers/fake_admin_backend.dart';
import '../helpers/pump_app.dart';

/// The admin app end to end: real router, guard, pages, BLoCs, use cases
/// and catalogue file. Only the backend is absent (Phase 1) or faked
/// (Phase 2 behaviour).
void main() {
  const debounce = Duration(milliseconds: 350);
  const desktop = Size(1280, 900);

  Future<void> pumpAdmin(
    WidgetTester tester, {
    String location = AdminRoutes.dashboard,
    Size size = desktop,
  }) async {
    tester.setScreenSize(size);
    await tester.pumpWidget(AdminApp(initialLocation: location));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> startPreview(WidgetTester tester) =>
      tapText(tester, testL10n.continueInPreview);

  Finder field(String label) => find.widgetWithText(TextField, label);

  group('Phase 1, no backend', () {
    setUp(setUpAdminDependencies);

    testWidgets('opens on sign-in, which explains the read-only preview', (
      tester,
    ) async {
      await pumpAdmin(tester);

      expect(find.byType(SignInView), findsOneWidget);
      expect(find.text(testL10n.signInUnavailableNotice), findsOneWidget);
      expect(find.text(testL10n.continueInPreview), findsOneWidget);
    });

    testWidgets('sign-in validates fields, then says the backend is missing', (
      tester,
    ) async {
      await pumpAdmin(tester);

      await tapText(tester, testL10n.signInButton);
      expect(find.text(testL10n.emailRequired), findsOneWidget);
      expect(find.text(testL10n.passwordRequired), findsOneWidget);

      await tester.enterText(field(testL10n.emailLabel), 'ops@loom.test');
      await tester.enterText(field(testL10n.passwordLabel), 'secret');
      await tapText(tester, testL10n.signInButton);

      expect(find.text(testL10n.errorBackendUnavailable), findsOneWidget);
      expect(find.byType(SignInView), findsOneWidget);
    });

    testWidgets('the password can be revealed and hidden', (tester) async {
      await pumpAdmin(tester);
      bool obscured() =>
          tester.widget<TextField>(field(testL10n.passwordLabel)).obscureText;

      expect(obscured(), isTrue);
      await tester.tap(find.byTooltip(testL10n.showPassword));
      await tester.pump();
      expect(obscured(), isFalse);
    });

    testWidgets('preview opens the dashboard with catalogue figures', (
      tester,
    ) async {
      await pumpAdmin(tester);
      await startPreview(tester);

      expect(find.byType(DashboardView), findsOneWidget);
      expect(find.text(testL10n.readOnlyBanner), findsOneWidget);
      expect(find.text(testL10n.previewSessionLabel), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('4.6'), findsOneWidget);
      expect(find.text(testL10n.statAverageRatingDetail(3998)), findsOneWidget);
      expect(find.text(testL10n.productsPerCategory), findsOneWidget);
      expect(find.text('Clear Shield Sunglasses'), findsOneWidget);
      expect(find.text(testL10n.issueNoReviews), findsOneWidget);
    });

    testWidgets('screen readers can reach the sidebar beside every page', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAdmin(tester);
      await startPreview(tester);

      for (final location in [
        AdminRoutes.dashboard,
        AdminRoutes.products,
        AdminRoutes.editProduct(1),
      ]) {
        final router = tester
            .widget<MaterialApp>(find.byType(MaterialApp))
            .routerConfig!;
        (router as dynamic).go(location);
        await tester.pumpAndSettle();

        // Both only exist in the sidebar.
        expect(
          find.semantics.byPredicate(
            (node) => node.label == testL10n.adminAppTitle,
          ),
          findsOne,
          reason: 'sidebar hidden on $location',
        );
        expect(
          find.semantics.byPredicate(
            (node) => node.tooltip == testL10n.signOut,
          ),
          findsOne,
          reason: 'sign out hidden on $location',
        );
      }
      semantics.dispose();
    });

    testWidgets('a needs-attention product opens in the editor', (
      tester,
    ) async {
      await pumpAdmin(tester);
      await startPreview(tester);

      await tapText(tester, 'Clear Shield Sunglasses');

      expect(find.byType(ProductFormView), findsOneWidget);
      expect(find.text(testL10n.editProductTitle), findsOneWidget);
    });

    testWidgets('a link opened while signed out returns after preview', (
      tester,
    ) async {
      await pumpAdmin(tester, location: AdminRoutes.products);
      expect(find.byType(SignInView), findsOneWidget);

      await startPreview(tester);

      expect(find.byType(AdminProductsView), findsOneWidget);
    });

    testWidgets('products: table, search, category filter, clear filters', (
      tester,
    ) async {
      await pumpAdmin(tester, location: AdminRoutes.products);
      await startPreview(tester);

      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text('20 items'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'gold');
      await tester.pump(debounce);
      await tester.pumpAndSettle();
      expect(find.text('1 item'), findsOneWidget);
      expect(find.text('Gold Bracelet Watch'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '');
      await tester.pump(debounce);
      await tester.pumpAndSettle();
      await tapText(tester, testL10n.allCategories);
      await tapText(tester, 'Eyewear');
      expect(find.text('4 items'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'gold');
      await tester.pump(debounce);
      await tester.pumpAndSettle();
      expect(find.text(testL10n.noMatchesTitle), findsOneWidget);

      await tapText(tester, testL10n.clearFilters);
      expect(find.text('20 items'), findsOneWidget);
    });

    testWidgets('delete is disabled and says why', (tester) async {
      await pumpAdmin(tester, location: AdminRoutes.products);
      await startPreview(tester);

      final delete = find.ancestor(
        of: find.byTooltip(testL10n.writeUnavailableTooltip).first,
        matching: find.byType(IconButton),
      );
      expect(tester.widget<IconButton>(delete).onPressed, isNull);
    });

    testWidgets('the editor loads a product and validates every field', (
      tester,
    ) async {
      await pumpAdmin(tester, location: AdminRoutes.editProduct(11));
      await startPreview(tester);

      expect(find.text(testL10n.editProductTitle), findsOneWidget);
      expect(
        tester.widget<TextField>(field(testL10n.fieldTitle)).controller?.text,
        'Gold Bracelet Watch',
      );
      expect(
        tester.widget<TextField>(field(testL10n.fieldPrice)).controller?.text,
        '219',
      );
      expect(find.text(testL10n.reviewsManagedNotice), findsOneWidget);

      await tester.enterText(field(testL10n.fieldTitle), ' ');
      await tester.enterText(field(testL10n.fieldPrice), '1.999');
      await tapText(tester, testL10n.saveChanges);

      expect(find.text(testL10n.formHasErrors), findsOneWidget);
      expect(find.text(testL10n.titleRequired), findsOneWidget);
      expect(find.text(testL10n.priceInvalid), findsOneWidget);

      // Fixing a field clears its error straight away.
      await tester.enterText(field(testL10n.fieldTitle), 'Gold Watch');
      await tester.pump();
      expect(find.text(testL10n.titleRequired), findsNothing);
    });

    testWidgets('saving a valid product explains the missing backend', (
      tester,
    ) async {
      await pumpAdmin(tester, location: AdminRoutes.newProduct);
      await startPreview(tester);

      await tester.enterText(field(testL10n.fieldTitle), 'Canvas Tote');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Bags'));
      await tester.enterText(field(testL10n.fieldPrice), '45');
      await tapText(tester, testL10n.saveProduct);

      expect(find.text(testL10n.errorBackendUnavailable), findsOneWidget);
      expect(find.byType(ProductFormView), findsOneWidget);
    });

    testWidgets('leaving with unsaved edits asks first', (tester) async {
      await pumpAdmin(tester, location: AdminRoutes.products);
      await startPreview(tester);
      await tapText(tester, 'Gold Bracelet Watch');

      await tester.enterText(field(testL10n.fieldTitle), 'Changed');
      await tapText(tester, testL10n.cancel);
      expect(find.text(testL10n.discardChangesTitle), findsOneWidget);

      await tapText(tester, testL10n.keepEditing);
      expect(find.byType(ProductFormView), findsOneWidget);

      // The sidebar is guarded too.
      await tapText(tester, testL10n.navDashboard);
      await tapText(tester, testL10n.discard);
      expect(find.byType(DashboardView), findsOneWidget);
    });

    testWidgets('leaving without edits does not ask', (tester) async {
      await pumpAdmin(tester, location: AdminRoutes.products);
      await startPreview(tester);
      await tapText(tester, 'Gold Bracelet Watch');

      expect(find.byType(ProductFormView), findsOneWidget);
      // The form's own back link, not the sidebar item with the same label.
      await tester.tap(
        find.widgetWithText(TextButton, testL10n.backToProductList),
      );
      await tester.pumpAndSettle();

      expect(find.text(testL10n.discardChangesTitle), findsNothing);
      expect(find.byType(AdminProductsView), findsOneWidget);
    });

    for (final id in ['abc', '0', '999']) {
      testWidgets('editing product "$id" shows not found', (tester) async {
        await pumpAdmin(tester, location: '/products/$id/edit');
        await startPreview(tester);

        expect(find.text(testL10n.productNotFoundTitle), findsOneWidget);
        await tapText(tester, testL10n.backToProducts);
        expect(find.byType(AdminProductsView), findsOneWidget);
      });
    }

    testWidgets('an unknown page shows page not found', (tester) async {
      await pumpAdmin(tester, location: '/reports');
      await startPreview(tester);

      expect(find.text(testL10n.pageNotFoundTitle), findsOneWidget);
    });

    testWidgets('signing out of the preview returns to sign-in', (
      tester,
    ) async {
      await pumpAdmin(tester);
      await startPreview(tester);

      await tester.tap(find.byTooltip(testL10n.signOut));
      await tester.pumpAndSettle();

      expect(find.byType(SignInView), findsOneWidget);
    });

    testWidgets('narrow windows use a drawer and a card list', (tester) async {
      await pumpAdmin(tester, size: const Size(390, 844));
      await startPreview(tester);
      expect(find.byType(DashboardView), findsOneWidget);

      await tester.tap(find.byTooltip(testL10n.openNavigation));
      await tester.pumpAndSettle();
      await tapText(tester, testL10n.navProducts);

      expect(find.byType(AdminProductsView), findsOneWidget);
      expect(find.byType(DataTable), findsNothing);
      expect(find.byTooltip(testL10n.moreActions), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('Phase 2 behaviour, with a backend', () {
    late FakeProductAdminRepository catalogue;
    late FakeProductImageStore imageStore;
    late FakePhotoLibrary photos;

    setUp(() {
      catalogue = FakeProductAdminRepository();
      imageStore = FakeProductImageStore();
      photos = FakePhotoLibrary();
      setUpAdminDependencies(
        capabilities: BackendCapabilities.full,
        authRepository: FakeAdminAuthRepository(),
        productAdminRepository: catalogue,
        imageStore: imageStore,
        photoLibrary: photos,
      );
    });

    Future<void> signIn(
      WidgetTester tester, {
      String password = 'correct-horse',
    }) async {
      await tester.enterText(field(testL10n.emailLabel), 'ops@loom.test');
      await tester.enterText(field(testL10n.passwordLabel), password);
      await tapText(tester, testL10n.signInButton);
    }

    testWidgets('sign-in is required: no preview, no read-only banner', (
      tester,
    ) async {
      await pumpAdmin(tester);

      expect(find.text(testL10n.continueInPreview), findsNothing);
      expect(find.text(testL10n.signInUnavailableNotice), findsNothing);

      await signIn(tester, password: 'wrong');
      expect(find.text(testL10n.errorInvalidCredentials), findsOneWidget);

      await signIn(tester);
      expect(find.byType(DashboardView), findsOneWidget);
      expect(find.text('Store Ops'), findsOneWidget);
      expect(find.text(testL10n.readOnlyBanner), findsNothing);
    });

    testWidgets('creating a product saves the normalized draft', (
      tester,
    ) async {
      await pumpAdmin(tester, location: AdminRoutes.newProduct);
      await signIn(tester);

      await tester.enterText(field(testL10n.fieldTitle), '  Canvas Tote ');
      await tester.enterText(field(testL10n.fieldCategory), 'Bags');
      await tester.enterText(field(testL10n.fieldPrice), '45.5');
      await tapText(tester, testL10n.saveProduct);

      expect(catalogue.created, const [
        ProductDraft(title: 'Canvas Tote', category: 'Bags', price: 45.5),
      ]);
      expect(find.text(testL10n.productCreated('Canvas Tote')), findsOneWidget);
      expect(find.byType(AdminProductsView), findsOneWidget);
    });

    testWidgets('picked photos are checked, uploaded and saved in order', (
      tester,
    ) async {
      await pumpAdmin(tester, location: AdminRoutes.newProduct);
      await signIn(tester);
      await tester.enterText(field(testL10n.fieldTitle), 'Canvas Tote');
      await tester.enterText(field(testL10n.fieldCategory), 'Bags');
      await tester.enterText(field(testL10n.fieldPrice), '45');

      final front = pickedPhoto('front.jpg');
      final huge = pickedPhoto('huge.jpg', size: PickedImage.maxBytes + 1);
      photos.next = Success([front, huge]);
      await tapText(tester, testL10n.addPhotos);

      expect(find.text(testL10n.coverPhoto), findsOneWidget);
      expect(find.text(testL10n.photoProblemTooLarge), findsOneWidget);
      expect(
        find.text(testL10n.photoCount(2, ProductDraft.maxImages)),
        findsOneWidget,
      );

      await tapText(tester, testL10n.saveProduct);
      expect(find.text(testL10n.imageTooLarge(maxPhotoSize)), findsOneWidget);
      expect(imageStore.uploaded, isEmpty);

      await tester.tap(find.byTooltip(testL10n.photoPosition(2, 2)));
      await tester.pumpAndSettle();
      await tapText(tester, testL10n.removePhoto);
      await tapText(tester, testL10n.saveProduct);

      expect(imageStore.uploaded, [front]);
      expect(catalogue.created.single.images, [
        StoredImage(FakeProductImageStore.urlOf(front)),
      ]);
      expect(find.text(testL10n.productCreated('Canvas Tote')), findsOneWidget);
    });

    testWidgets('editing a product saves it under its id', (tester) async {
      await pumpAdmin(tester, location: AdminRoutes.editProduct(11));
      await signIn(tester);

      await tester.enterText(field(testL10n.fieldPrice), '199');
      await tapText(tester, testL10n.saveChanges);

      expect(catalogue.updated.single.$1, 11);
      expect(catalogue.updated.single.$2.price, 199);
      expect(
        find.text(testL10n.productUpdated('Gold Bracelet Watch')),
        findsOneWidget,
      );
    });

    testWidgets('deleting asks for confirmation first', (tester) async {
      await pumpAdmin(tester, location: AdminRoutes.products);
      await signIn(tester);

      await tester.tap(find.byTooltip(testL10n.deleteAction).first);
      await tester.pumpAndSettle();
      expect(
        find.text(testL10n.deleteProductTitle('Moonphase Chronograph')),
        findsOneWidget,
      );

      await tapText(tester, testL10n.cancel);
      expect(catalogue.deleted, isEmpty);

      await tester.tap(find.byTooltip(testL10n.deleteAction).first);
      await tester.pumpAndSettle();
      await tapText(tester, testL10n.deleteAction);

      expect(catalogue.deleted, [1]);
      expect(
        find.text(testL10n.productDeleted('Moonphase Chronograph')),
        findsOneWidget,
      );
    });

    testWidgets('signing out returns to sign-in', (tester) async {
      await pumpAdmin(tester);
      await signIn(tester);

      await tester.tap(find.byTooltip(testL10n.signOut));
      await tester.pumpAndSettle();

      expect(find.byType(SignInView), findsOneWidget);
    });
  });
}

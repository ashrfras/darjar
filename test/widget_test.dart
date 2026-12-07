import 'package:darjar/features/community/presentation/residence_activity_card.dart';
import 'package:darjar/features/residence/presentation/dues_management_page.dart';
import 'dart:async';

import 'package:darjar/app/app.dart';
import 'package:darjar/app/bootstrap.dart';
import 'package:darjar/app/localization/generated/app_localizations.dart';
import 'package:darjar/app/routing/app_router.dart';
import 'package:darjar/app/theme/app_colors.dart';
import 'package:darjar/app/theme/app_spacing.dart';
import 'package:darjar/app/theme/app_theme.dart';
import 'package:darjar/core/responsive/window_size_class.dart';
import 'package:darjar/core/images/app_image_processing.dart';
import 'package:darjar/core/images/storage_image_provider.dart';
import 'package:darjar/core/utils/darjar_date_format.dart';
import 'package:darjar/core/utils/person_name.dart';
import 'package:darjar/core/utils/phone_number.dart';
import 'package:darjar/core/widgets/darjar_country_code_picker.dart';
import 'package:darjar/core/widgets/darjar_brand.dart';
import 'package:darjar/core/widgets/darjar_button.dart';
import 'package:darjar/core/widgets/darjar_card.dart';
import 'package:darjar/core/widgets/darjar_image_avatar.dart';
import 'package:darjar/features/account/data/account_onboarding_repository.dart';
import 'package:darjar/features/activity_log/data/activity_log_repository.dart';
import 'package:darjar/features/auth/data/auth_repository.dart';
import 'package:darjar/features/assemblies/data/general_assembly_repository.dart';
import 'package:darjar/features/community/data/community_repository.dart';
import 'package:darjar/features/community/data/feed_repository.dart';
import 'package:darjar/features/community/domain/feed_item.dart';
import 'package:darjar/features/directory/data/directory_repository.dart';
import 'package:darjar/features/directory/data/professional_profile_repository.dart';
import 'package:darjar/features/directory/data/service_categories_repository.dart';
import 'package:darjar/features/directory/presentation/service_category_icon.dart';
import 'package:darjar/features/directory/presentation/service_phone_launcher.dart';
import 'package:darjar/features/documents/data/residence_documents_repository.dart';
import 'package:darjar/features/documents/presentation/residence_document_picker.dart';
import 'package:darjar/features/documents/presentation/residence_documents_management_page.dart';
import 'package:darjar/features/notifications/data/notification_push_service.dart';
import 'package:darjar/features/notifications/data/notifications_repository.dart';
import 'package:darjar/features/onboarding/presentation/onboarding_page.dart';
import 'package:darjar/features/profile/data/profile_repository.dart';
import 'package:darjar/features/profile/data/whatsapp_support_repository.dart';
import 'package:darjar/features/profile/data/app_package_info.dart';
import 'package:darjar/features/profile/data/account_deletion_repository.dart';
import 'package:darjar/features/receipts/data/payment_receipt_repository.dart';
import 'package:darjar/features/receipts/domain/payment_receipt.dart';
import 'package:darjar/features/residence/data/residence_repository.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:darjar/features/residence/data/residence_deletion_repository.dart';
import 'package:darjar/features/residence/data/residence_dues_repository.dart';
import 'package:darjar/features/residence/data/residence_finance_repository.dart';
import 'package:darjar/features/residence/data/residence_important_notifications.dart';
import 'package:darjar/features/residence/data/residence_invitation_repository.dart';
import 'package:darjar/features/residence/data/residence_members_repository.dart';
import 'package:darjar/features/residence/data/residence_setup_progress_provider.dart';
import 'package:darjar/features/residence/data/residence_setup_repository.dart';
import 'package:darjar/features/residence/data/residence_settings_repository.dart';
import 'package:darjar/features/residence/presentation/moroccan_cities.dart';
import 'package:darjar/features/shell/presentation/darjar_shell.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:file_selector/file_selector.dart';
import 'package:image/image.dart' as test_image;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/link.dart';

void main() {
  SharedPreferences.setMockInitialValues({});

  group('residence setup checklist', () {
    const creatorResidence = UserResidence(
      id: 'setup-checklist-test',
      name: 'إقامة الاختبار',
      address: '',
      city: '',
      role: 'resident',
      apartmentId: '',
      createdBy: 'test-user',
      isCreatorAwaitingPresident: true,
    );
    const creatorContext = ResidenceContext(
      residences: [creatorResidence],
      activeResidenceId: 'setup-checklist-test',
    );
    const setupCardKey = Key('residence-setup-card');

    testWidgets('links to existing pages and updates completion', (
      tester,
    ) async {
      ResidenceSetupProgress progress = (
        hasUpperFloor: false,
        hasApartment: false,
        hasNeighbor: false,
        hasPresident: false,
      );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.community,
        residenceContext: creatorContext,
        setupProgress: () => progress,
      );
      final card = find.byKey(setupCardKey);
      final feed = find.byKey(const Key('community-feed-page'));
      final container = ProviderScope.containerOf(tester.element(feed));
      final router = container.read(appRouterProvider);
      expect(Directionality.of(tester.element(card)), TextDirection.rtl);
      expect(find.text('1 من 5 خطوات'), findsOneWidget);
      expect(find.text('دعوة الجيران'), findsOneWidget);

      Future<void> openStep(String label, Finder destination) async {
        final row = find.descendant(
          of: card,
          matching: find.widgetWithText(ListTile, label),
        );
        await tester.ensureVisible(row);
        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(destination, findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
      }

      await openStep(
        'تحديد عدد الطوابق',
        find.text('معلومات الإقامة').hitTestable(),
      );
      await openStep('إضافة الشقق', find.byKey(const Key('apartments-view')));
      await openStep('دعوة الجيران', find.byKey(const Key('residents-view')));
      await openStep(
        'تعيين رئيس الإقامة',
        find.byKey(const Key('residence-president-page')),
      );

      progress = (
        hasUpperFloor: false,
        hasApartment: true,
        hasNeighbor: true,
        hasPresident: true,
      );
      container.invalidate(residenceSetupProgressProvider);
      await tester.pumpAndSettle();
      expect(find.text('4 من 5 خطوات'), findsOneWidget);
      final inviteRow = find.widgetWithText(ListTile, 'دعوة الجيران');
      expect(tester.widget<ListTile>(inviteRow).onTap, isNull);
      final floorsRow = find.widgetWithText(ListTile, 'تحديد عدد الطوابق');
      expect(tester.widget<ListTile>(floorsRow).onTap, isNotNull);

      progress = (
        hasUpperFloor: true,
        hasApartment: true,
        hasNeighbor: true,
        hasPresident: true,
      );
      container.invalidate(residenceSetupProgressProvider);
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(feed, findsOneWidget);
    });

    testWidgets('restores a dismissed checklist from the notifications bell', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      addTearDown(() => SharedPreferences.setMockInitialValues({}));
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.community,
        residenceContext: creatorContext,
        notificationsRepository: MockNotificationsRepository(seed: []),
        setupProgress: () => (
          hasUpperFloor: false,
          hasApartment: false,
          hasNeighbor: false,
          hasPresident: false,
        ),
      );
      final card = find.byKey(setupCardKey);
      final bell = find.byKey(const Key('notifications-button'));
      final badge = find.byKey(const Key('notifications-unread-badge'));
      final reminder = find.byKey(
        const Key('residence-setup-reminder-notification'),
      );
      expect(badge, findsNothing);

      final hide = find.text('إخفاء هذه البطاقة');
      await tester.ensureVisible(hide);
      await tester.tap(hide);
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(
        find.descendant(of: badge, matching: find.text('1')),
        findsOneWidget,
      );
      final preferences = await SharedPreferences.getInstance();
      const preferenceKey =
          'residence_setup_visibility/test-user/setup-checklist-test';
      expect(preferences.getString(preferenceKey), 'hiddenUnread');

      final feed = find.byKey(const Key('community-feed-page'));
      final router = ProviderScope.containerOf(
        tester.element(feed),
      ).read(appRouterProvider);
      router.go(AppRoutes.directory);
      await tester.pumpAndSettle();
      await tester.tap(bell);
      await tester.pumpAndSettle();
      expect(reminder, findsOneWidget);
      expect(find.text('تم إخفاء بطاقة الإعداد'), findsOneWidget);
      await tester.tap(find.byKey(const Key('mark-notifications-read-button')));
      await tester.pumpAndSettle();
      expect(badge, findsNothing);
      expect(reminder, findsOneWidget);
      expect(preferences.getString(preferenceKey), 'hiddenRead');

      await tester.tap(reminder);
      await tester.pumpAndSettle();
      expect(feed, findsOneWidget);
      expect(card.hitTestable(), findsOneWidget);
      expect(preferences.getString(preferenceKey), 'visible');

      await tester.tap(bell);
      await tester.pumpAndSettle();
      expect(reminder, findsNothing);
    });

    testWidgets(
      'shows a reminder for legacy dismissals only while incomplete',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'residence_setup_hidden/test-user/setup-checklist-test': true,
        });
        addTearDown(() => SharedPreferences.setMockInitialValues({}));
        var hasPresident = false;
        await _pumpApp(
          tester,
          size: const Size(390, 844),
          initialLocation: AppRoutes.community,
          residenceContext: creatorContext,
          notificationsRepository: MockNotificationsRepository(seed: []),
          setupProgress: () => (
            hasUpperFloor: true,
            hasApartment: true,
            hasNeighbor: true,
            hasPresident: hasPresident,
          ),
        );
        final feed = find.byKey(const Key('community-feed-page'));
        final container = ProviderScope.containerOf(tester.element(feed));
        final badge = find.byKey(const Key('notifications-unread-badge'));
        final reminder = find.byKey(
          const Key('residence-setup-reminder-notification'),
        );
        expect(find.byKey(setupCardKey), findsNothing);
        expect(badge, findsOneWidget);
        await tester.tap(find.byKey(const Key('notifications-button')));
        await tester.pumpAndSettle();
        expect(reminder, findsOneWidget);

        hasPresident = true;
        container.invalidate(residenceSetupProgressProvider);
        await tester.pumpAndSettle();
        expect(reminder, findsNothing);
        expect(badge, findsNothing);
      },
    );

    testWidgets('never loads the checklist for a non-creator', (tester) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.community,
        setupProgress: () =>
            throw StateError('A non-creator loaded the checklist'),
      );
      expect(find.byKey(setupCardKey), findsNothing);
    });
  });

  group('community author names', () {
    test('uses the current residence member name for an existing post', () {
      expect(
        currentCommunityAuthorName(
          storedName: 'الاسم القديم',
          memberData: const {'firstName': 'الاسم', 'lastName': 'الجديد'},
        ),
        'الاسم الجديد',
      );
    });

    test('keeps the stored name when the member no longer exists', () {
      expect(
        currentCommunityAuthorName(storedName: 'الاسم المحفوظ'),
        'الاسم المحفوظ',
      );
    });

    test('hides the name of a member who requested deletion', () {
      expect(
        currentCommunityAuthorName(
          storedName: 'الاسم المحفوظ',
          memberData: const {
            'firstName': 'الاسم',
            'lastName': 'القديم',
            'status': 'deletionRequested',
          },
        ),
        'حساب محذوف',
      );
    });
  });

  group('residence profile image synchronization', () {
    test('repairs a membership created without the existing profile image', () {
      expect(
        shouldSyncMembershipProfileImage({'hasProfileImage': false}, true),
        isTrue,
      );
    });

    test('does not rewrite a membership whose image state is current', () {
      expect(
        shouldSyncMembershipProfileImage({'hasProfileImage': true}, true),
        isFalse,
      );
    });
  });

  group('design foundation', () {
    test('uses the handoff breakpoints', () {
      expect(windowSizeClassFor(599), WindowSizeClass.compact);
      expect(windowSizeClassFor(600), WindowSizeClass.medium);
      expect(windowSizeClassFor(1023), WindowSizeClass.medium);
      expect(windowSizeClassFor(1024), WindowSizeClass.expanded);
    });

    test('uses the DarJar canvas and primary color', () {
      expect(AppTheme.light.scaffoldBackgroundColor, AppColors.canvas);
      expect(AppTheme.light.colorScheme.primary, AppColors.primary);
      expect(AppTheme.light.dialogTheme.backgroundColor, AppColors.surface);
      expect(AppTheme.light.dialogTheme.surfaceTintColor, Colors.transparent);
    });

    test(
      'uses a short native iOS transition and short transitions elsewhere',
      () {
        final transitions = AppTheme.light.pageTransitionsTheme.builders;

        expect(transitions.keys, containsAll(TargetPlatform.values));
        expect(
          transitions[TargetPlatform.iOS],
          isA<CupertinoPageTransitionsBuilder>(),
        );
        expect(
          transitions[TargetPlatform.iOS]!.transitionDuration,
          const Duration(milliseconds: 250),
        );
        expect(
          transitions[TargetPlatform.iOS]!.reverseTransitionDuration,
          const Duration(milliseconds: 250),
        );
        for (final platform in TargetPlatform.values) {
          if (platform == TargetPlatform.iOS) continue;
          final builder = transitions[platform]!;
          expect(builder.transitionDuration, const Duration(milliseconds: 180));
          expect(
            builder.reverseTransitionDuration,
            const Duration(milliseconds: 180),
          );
        }
      },
    );

    testWidgets('profile images preserve aspect ratio and crop to the avatar', (
      tester,
    ) async {
      final source = test_image.Image(width: 120, height: 60);
      final bytes = Uint8List.fromList(test_image.encodeJpg(source));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storageImageBytesProvider.overrideWith(
              (ref, storagePath) async => bytes,
            ),
          ],
          child: const MaterialApp(
            home: Center(
              child: DarJarUserAvatar(userId: 'profile-user', radius: 30),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final profileImage = tester.widget<Image>(find.byType(Image));
      expect(profileImage.width, 60);
      expect(profileImage.height, 60);
      expect(profileImage.fit, BoxFit.cover);
      expect(profileImage.alignment, Alignment.center);
      final resizedImage = profileImage.image as ResizeImage;
      expect(resizedImage.width, 120);
      expect(resizedImage.height, isNull);
      expect(find.byType(ClipOval), findsOneWidget);
    });
  });

  group('application bootstrap', () {
    testWidgets('shows progress before initialization completes', (
      tester,
    ) async {
      final initialization = Completer<void>();

      await tester.pumpWidget(
        DarJarBootstrap(
          initialize: () => initialization.future,
          child: const SizedBox(key: Key('initialized-app')),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('bootstrap-loading')), findsOneWidget);
      expect(find.byKey(const Key('bootstrap-logo')), findsOneWidget);
      expect(find.byKey(const Key('bootstrap-progress-bar')), findsOneWidget);
      expect(find.text('دارجار'), findsNothing);
      expect(find.text('جارٍ تجهيز التطبيق…'), findsNothing);
      expect(find.byKey(const Key('initialized-app')), findsNothing);

      initialization.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('initialized-app')), findsOneWidget);
    });

    testWidgets('offers a retry when initialization fails', (tester) async {
      var attempts = 0;

      await tester.pumpWidget(
        DarJarBootstrap(
          initialize: () async {
            attempts++;
            if (attempts == 1) throw StateError('offline');
          },
          child: const SizedBox(key: Key('initialized-app')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('bootstrap-load-error')), findsOneWidget);
      await tester.tap(find.byKey(const Key('bootstrap-retry-button')));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.byKey(const Key('initialized-app')), findsOneWidget);
    });
  });

  group('public web routes', () {
    testWidgets('install opens directly without authentication', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: null,
        platformInitialLocation: AppRoutes.install,
        authRepository: _FakeAuthRepository(signedIn: false),
      );

      expect(find.byKey(const Key('install-app-page')), findsOneWidget);
      expect(find.text('Google Play'), findsOneWidget);
      expect(find.text('App Store'), findsOneWidget);
      expect(find.byKey(const Key('phone-auth-page')), findsNothing);
    });

    testWidgets('privacy opens directly without authentication', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: null,
        platformInitialLocation: AppRoutes.publicPrivacyPolicy,
        authRepository: _FakeAuthRepository(signedIn: false),
      );

      expect(find.byKey(const Key('public-privacy-page')), findsOneWidget);
      expect(find.byKey(const Key('privacy-policy-content')), findsOneWidget);
      expect(find.text('البيانات التي نجمعها'), findsOneWidget);
      expect(find.textContaining('support@raqmain.ma'), findsOneWidget);
      expect(find.byKey(const Key('phone-auth-page')), findsNothing);
      expect(find.byKey(const Key('onboarding-page')), findsNothing);
      expect(find.byKey(const Key('subpage-back-button')), findsNothing);
      expect(find.byKey(const Key('public-legal-brand')), findsOneWidget);
      expect(find.byKey(const Key('public-legal-back-button')), findsOneWidget);
      expect(find.byKey(const Key('landing-footer')), findsOneWidget);

      await tester.ensureVisible(find.text('الدعم والتواصل'));
      await tester.tap(find.text('الدعم والتواصل'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('public-support-page')), findsOneWidget);
    });

    testWidgets('account deletion opens directly without authentication', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: null,
        platformInitialLocation: AppRoutes.deleteAccount,
        authRepository: _FakeAuthRepository(signedIn: false),
      );

      expect(find.byKey(const Key('delete-account-page')), findsOneWidget);
      expect(find.byKey(const Key('delete-account-content')), findsOneWidget);
      expect(
        find.byKey(const Key('delete-account-sign-in-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('request-account-deletion-button')),
        findsNothing,
      );
      expect(find.byKey(const Key('phone-auth-page')), findsNothing);
      expect(find.byKey(const Key('onboarding-page')), findsNothing);
      expect(find.byKey(const Key('public-legal-brand')), findsOneWidget);
      expect(find.byKey(const Key('public-legal-back-button')), findsOneWidget);
      expect(find.byKey(const Key('landing-footer')), findsOneWidget);
    });

    testWidgets('support opens directly without authentication', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: null,
        platformInitialLocation: AppRoutes.support,
        authRepository: _FakeAuthRepository(signedIn: false),
      );

      expect(find.byKey(const Key('public-support-page')), findsOneWidget);
      expect(find.byKey(const Key('support-page-content')), findsOneWidget);
      expect(find.text('الدعم والتواصل'), findsWidgets);
      expect(find.text('contact@raqmain.ma'), findsOneWidget);
      expect(find.byKey(const Key('support-email-button')), findsOneWidget);
      expect(find.byKey(const Key('phone-auth-page')), findsNothing);
      expect(find.byKey(const Key('onboarding-page')), findsNothing);
      expect(find.byKey(const Key('public-legal-brand')), findsOneWidget);
      expect(find.byKey(const Key('public-legal-back-button')), findsOneWidget);
      expect(find.byKey(const Key('landing-footer')), findsOneWidget);
    });

    testWidgets('signed-in user requests deletion inside the app', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository();
      final deletionRepository = _FakeAccountDeletionRepository();
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.deleteAccount,
        authRepository: authRepository,
        accountDeletionRepository: deletionRepository,
      );

      final requestButton = find.byKey(
        const Key('request-account-deletion-button'),
      );
      await tester.ensureVisible(requestButton);
      await tester.tap(requestButton);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('account-deletion-confirmation-dialog')),
        findsOneWidget,
      );
      expect(deletionRepository.requestedUser, isNull);

      await tester.tap(
        find.byKey(const Key('confirm-account-deletion-button')),
      );
      await tester.pumpAndSettle();

      expect(deletionRepository.requestedUser?.uid, 'test-user');
      expect(deletionRepository.requestedResidenceIds, ['test-residence']);
      expect(authRepository.currentUser, isNull);
      expect(
        find.byKey(const Key('account-deletion-requested-notice')),
        findsOneWidget,
      );
    });

    testWidgets('payment receipt opens directly without authentication', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: null,
        platformInitialLocation: 'https://darjar.app/r/7Kx92',
        authRepository: _FakeAuthRepository(signedIn: false),
        paymentReceiptRepository: const _FakePaymentReceiptRepository(),
      );

      expect(find.byKey(const Key('payment-receipt-page')), findsOneWidget);
      expect(find.byKey(const Key('payment-receipt-card')), findsOneWidget);
      expect(find.text('إقامة الاختبار'), findsOneWidget);
      expect(find.text('300 د'), findsOneWidget);
      expect(find.text('غشت 2026'), findsOneWidget);
      expect(
        find.byKey(const Key('download-payment-receipt-button')),
        findsOneWidget,
      );
      expect(
        find.text('تنزيل نسخة ورقية رسمية معتمدة مع ختم الإدارة'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('share-payment-receipt-button')),
        findsNothing,
      );
      expect(find.byIcon(Icons.ios_share_rounded), findsNothing);
      expect(find.byKey(const Key('phone-auth-page')), findsNothing);
    });

    testWidgets('payment receipt stops loading when its request times out', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.receipt('7Kx92'),
        authRepository: _FakeAuthRepository(signedIn: false),
        paymentReceiptRepository:
            const _NeverCompletingPaymentReceiptRepository(),
      );

      expect(find.byKey(const Key('payment-receipt-loading')), findsNothing);
      expect(
        find.byKey(const Key('retry-payment-receipt-button')),
        findsOneWidget,
      );
    });
  });

  group('mock repositories', () {
    test('residence members are ordered by role importance then name', () {
      const members = [
        ResidenceMember(
          id: 'resident',
          name: 'زياد السالمي',
          phone: '',
          role: ResidenceMemberRole.resident,
        ),
        ResidenceMember(
          id: 'treasurer',
          name: 'أمينة الكتاني',
          phone: '',
          role: ResidenceMemberRole.treasurer,
        ),
        ResidenceMember(
          id: 'president',
          name: 'يوسف العلوي',
          phone: '',
          role: ResidenceMemberRole.president,
        ),
        ResidenceMember(
          id: 'deputy',
          name: 'سلمى المريني',
          phone: '',
          role: ResidenceMemberRole.deputy,
        ),
      ];

      final sorted = [...members]..sort(compareResidenceMembersByRole);

      expect(sorted.map((member) => member.id), [
        'president',
        'deputy',
        'treasurer',
        'resident',
      ]);
    });

    test('notifications are residence-scoped and persist read state', () async {
      final repository = MockNotificationsRepository(
        seed: [
          DarJarNotification(
            id: 'visible',
            residenceId: 'residence-a',
            recipientUserId: 'user-a',
            type: DarJarNotificationType.postCreated,
            occurredAt: DateTime(2026, 7, 30),
            targetId: 'post-a',
            actorName: 'أمينة',
          ),
          DarJarNotification(
            id: 'other-residence',
            residenceId: 'residence-b',
            recipientUserId: 'user-a',
            type: DarJarNotificationType.budgetChanged,
            occurredAt: DateTime(2026, 7, 29),
            targetId: '',
          ),
        ],
      );
      addTearDown(repository.dispose);

      final initial = await repository
          .watch(residenceId: 'residence-a', userId: 'user-a')
          .first;
      expect(initial.map((notification) => notification.id), ['visible']);
      expect(initial.single.isRead, isFalse);

      await repository.markRead('visible');
      final updated = await repository
          .watch(residenceId: 'residence-a', userId: 'user-a')
          .first;
      expect(updated.single.isRead, isTrue);
    });

    test('interaction and payment notifications open their relevant pages', () {
      DarJarNotification notification(DarJarNotificationType type) {
        return DarJarNotification(
          id: type.name,
          residenceId: 'residence-a',
          recipientUserId: 'user-a',
          type: type,
          occurredAt: DateTime(2026, 8, 2),
          targetId: type == DarJarNotificationType.duesMarkedPaid
              ? '2026-08_apartment-a'
              : 'post-a',
        );
      }

      expect(
        notificationRoute(notification(DarJarNotificationType.postLiked)),
        AppRoutes.communityPost('post-a'),
      );
      expect(
        notificationRoute(notification(DarJarNotificationType.postCommented)),
        AppRoutes.communityPost('post-a'),
      );
      expect(
        notificationRoute(notification(DarJarNotificationType.duesMarkedPaid)),
        AppRoutes.dues,
      );
      expect(
        notificationRoute(notification(DarJarNotificationType.paymentRecorded)),
        AppRoutes.dues,
      );
      expect(
        notificationRoute(notification(DarJarNotificationType.residentJoined)),
        AppRoutes.residenceResidents,
      );
    });

    test('dues overview exposes debit, credit, and grouped payment totals', () {
      final now = DateTime.now();
      final currentPeriod = residenceDuesPeriodKey(now);
      final nextPeriod = residenceDuesPeriodKey(
        DateTime(now.year, now.month + 1),
      );
      final paidAt = DateTime(now.year, now.month, 10);
      final overview = ResidenceDuesOverview(
        dues: [
          ResidenceDue(
            id: '${currentPeriod}_apartment-01',
            apartmentId: 'apartment-01',
            apartmentNumber: '01',
            periodKey: currentPeriod,
            amountDue: 150,
            amountPaid: 100,
            status: ResidenceDueStatus.partial,
          ),
          ResidenceDue(
            id: '${nextPeriod}_apartment-01',
            apartmentId: 'apartment-01',
            apartmentNumber: '01',
            periodKey: nextPeriod,
            amountDue: 150,
            amountPaid: 150,
            status: ResidenceDueStatus.paid,
          ),
        ],
        payments: [
          ResidenceDuePayment(
            id: 'payment-2',
            dueId: '${nextPeriod}_apartment-01',
            apartmentId: 'apartment-01',
            apartmentNumber: '01',
            amount: 150,
            paidAt: paidAt,
            note: '',
            recordedBy: 'test-user',
            createdAt: paidAt,
          ),
          ResidenceDuePayment(
            id: 'payment-1',
            dueId: '${currentPeriod}_apartment-01',
            apartmentId: 'apartment-01',
            apartmentNumber: '01',
            amount: 100,
            paidAt: paidAt,
            note: '',
            recordedBy: 'test-user',
            createdAt: paidAt,
          ),
        ],
      );

      expect(overview.debitThroughPeriod(currentPeriod), 50);
      expect(overview.creditAfterPeriod(currentPeriod), 150);
      expect(overview.prepaidDuesAfterPeriod(currentPeriod), hasLength(1));
      expect(overview.paymentGroups.single.totalAmount, 250);
    });

    test('Moroccan city catalog is comprehensive and uses stable IDs', () {
      expect(moroccanCities, hasLength(391));
      expect(
        moroccanCities.map((city) => city.id).toSet(),
        hasLength(moroccanCities.length),
      );
      expect(
        moroccanCities,
        contains(
          const MoroccanCity(
            id: '6141010',
            nameAr: 'الدار البيضاء',
            nameLatin: 'Casablanca',
          ),
        ),
      );
      expect(moroccanCities.any((city) => city.nameAr == 'الداخلة'), isTrue);
      expect(moroccanCities.any((city) => city.nameAr == 'الحسيمة'), isTrue);
    });

    test('Amazigh city names fall back to Arabic', () {
      const city = MoroccanCity(
        id: '6141010',
        nameAr: 'الدار البيضاء',
        nameLatin: 'Casablanca',
      );

      expect(
        city.localizedName(lookupAppLocalizations(const Locale('zgh'))),
        'الدار البيضاء',
      );
      expect(
        city.localizedName(lookupAppLocalizations(const Locale('en'))),
        'Casablanca',
      );
    });

    test('service catalog uses Tifinagh and Arabic as its zgh fallback', () {
      expect(
        _testServiceCategories.single.localizedShortName('zgh'),
        'ⴰⵙⴻⴳⴳⴻⵎ',
      );
      expect(
        _testServiceCategories.single.subcategories.first.localizedName('zgh'),
        'ⴰⵎⴻⵙⵏⴰⵡ ⵏ ⵜⴰⴼⴰⵜ',
      );
      expect(
        const ServiceSubcategory(
          id: 'custom-service',
          nameAr: 'خدمة محلية',
          nameEn: 'Local service',
        ).localizedName('zgh'),
        'خدمة محلية',
      );
    });

    test('create community posts and directory services', () async {
      final community = MockCommunityRepository();
      final directory = _TestDirectoryRepository();

      await community.createPost(content: 'عنوان وتفاصيل');
      await directory.createService(
        residenceId: 'test-residence',
        userId: 'test-user',
        name: 'خدمة جديدة',
        categoryId: 'home-maintenance',
        subcategoryIds: const ['electrician'],
        profession: 'إصلاح الأعطال',
        phone: '+212612345679',
        neighborhood: 'المعاريف',
      );

      expect(community.getPosts().first.content, 'عنوان وتفاصيل');
      expect(directory.entries.first.name, 'خدمة جديدة');
      await directory.dispose();
    });

    test('directory exposes only services from the selected city', () async {
      final directory = _TestDirectoryRepository();
      directory.entries.add(
        const DirectoryEntry(
          id: 'rabat-service',
          name: 'خدمة الرباط',
          categoryId: 'cleaning-care',
          subcategoryIds: ['home-cleaning'],
          profession: 'تنظيف المنازل',
          phone: '+212612345679',
          score: 0,
          recommendationCount: 0,
          localRecommendationCount: 0,
          workedResidences: [],
          reviews: [],
          city: '4010100',
        ),
      );

      final casablancaServices = await directory
          .watchEntries(city: '6141010', limit: 20)
          .first;

      expect(casablancaServices.map((entry) => entry.id), [
        'mohamed-electrician',
      ]);
      await directory.dispose();
    });

    test('equipment category uses a devices icon', () {
      expect(
        serviceCategoryIcon('appliances-equipment'),
        Icons.devices_other_rounded,
      );
    });

    test(
      'community mock supports every post type and local interactions',
      () async {
        final community = MockCommunityRepository();

        expect(
          community.getPosts().map((post) => post.kind).toSet(),
          containsAll(CommunityPostKind.values),
        );

        final post = community.getPost('poll-garden')!;
        final votesBefore = post.pollOptions.first.votes;
        await community.vote(
          postId: post.id,
          optionId: post.pollOptions.first.id,
        );
        await community.toggleLike(postId: post.id);
        await community.toggleSaved(postId: post.id);
        await community.addComment(postId: post.id, body: 'سأشارك بالتأكيد');

        final updated = community.getPost(post.id)!;
        expect(updated.selectedPollOptionId, post.pollOptions.first.id);
        expect(updated.pollOptions.first.votes, votesBefore + 1);
        expect(updated.isLiked, isTrue);
        expect(updated.isSaved, isTrue);
        expect(updated.comments.last.body, 'سأشارك بالتأكيد');

        final createdId = await community.createPost(
          content: 'صور الإقامة: أربع صور كحد أقصى',
          imagePaths: const ['1', '2', '3', '4', '5'],
        );
        final created = community.getPost(createdId)!;
        expect(created.imagePaths, hasLength(4));
      },
    );

    test('people names abbreviate the family name in Arabic', () {
      expect(abbreviatedPersonName('محمد العيساوي'), 'محمد ع.');
      expect(abbreviatedPersonName('أشرف راس'), 'أشرف ر.');
      expect(abbreviatedPersonName('كريم المنيعي'), 'كريم م.');
      expect(abbreviatedPersonName('أحمد'), 'أحمد');
      expect(abbreviatedPersonName('حساب محذوف'), 'حساب محذوف');
      expect(abbreviatedPersonName('حساب محفوظ'), 'حساب م.');
    });

    test(
      'community feed repository respects the requested page size',
      () async {
        final community = MockCommunityRepository();

        final posts = await community
            .watchPosts(residenceId: 'residence', userId: 'resident', limit: 3)
            .first;

        expect(posts, hasLength(3));
      },
    );

    test('activity feed repository respects the requested page size', () async {
      final activities = await MockFeedActivityRepository()
          .watchActivities(
            residenceId: 'residence',
            userId: 'resident',
            limit: 2,
          )
          .first;

      expect(activities, hasLength(2));
      expect(
        activities.first.descriptionAr,
        'تمت إضافة مصروف للتنظيف بقيمة 450 د',
      );
      expect(activities.first.descriptionAr, isNot(contains('أحمد')));
    });

    test('feed orders posts and activities by occurrence time', () {
      final post = CommunityPost(
        id: 'older-post',
        author: 'أحمد',
        timeLabel: 'منذ ساعة',
        content: 'منشور أقدم',
        kind: CommunityPostKind.general,
        likes: 0,
        comments: const [],
        createdAt: DateTime.utc(2026, 8, 15, 10),
      );
      final activity = ResidenceActivity(
        id: 'newer-expense',
        activityType: ResidenceActivityType.expenseAdded,
        category: FeedCategory.finance,
        descriptionAr: 'أضيف مصروف جديد',
        descriptionEn: 'A new expense was added',
        descriptionZgh: 'ⵢⴻⵜⵜⵡⴰⵔⵏⴰ ⵓⵙⵔⵉⴷ',
        timeLabelAr: 'الآن',
        timeLabelEn: 'Now',
        timeLabelZgh: 'ⵜⵓⵔⴰ',
        likes: 0,
        occurredAt: DateTime.utc(2026, 8, 15, 11),
      );

      final items = mergeFeedItems([post], [activity]);

      expect(items.first, same(activity));
      expect((items.last as PostFeedItem).post, same(post));
    });

    test('feed waits for posts and activities before publishing data', () {
      const post = CommunityPost(
        id: 'post',
        author: 'أحمد',
        timeLabel: 'الآن',
        content: 'منشور',
        kind: CommunityPostKind.general,
        likes: 0,
        comments: [],
      );
      const activity = ResidenceActivity(
        id: 'activity',
        activityType: ResidenceActivityType.expenseAdded,
        category: FeedCategory.finance,
        descriptionAr: 'نشاط',
        descriptionEn: 'Activity',
        descriptionZgh: 'ⵜⵉⴳⴰⵡⵜ',
        timeLabelAr: 'الآن',
        timeLabelEn: 'Now',
        timeLabelZgh: 'ⵜⵓⵔⴰ',
        likes: 0,
      );

      final postsOnly = combineFeedStates(
        const AsyncData([post]),
        const AsyncLoading(),
      );
      final complete = combineFeedStates(
        const AsyncData([post]),
        const AsyncData([activity]),
      );

      expect(postsOnly.isLoading, isTrue);
      expect(complete.requireValue, hasLength(2));
    });

    test('feed hides posts that may be preceded by unloaded activities', () {
      final post = CommunityPost(
        id: 'older-post',
        author: 'أحمد',
        timeLabel: 'منذ ساعة',
        content: 'منشور أقدم',
        kind: CommunityPostKind.general,
        likes: 0,
        comments: const [],
        createdAt: DateTime.utc(2026, 8, 15, 10),
      );
      final activities = [
        for (var hour = 20; hour >= 11; hour--)
          ResidenceActivity(
            id: 'activity-$hour',
            activityType: ResidenceActivityType.expenseAdded,
            category: FeedCategory.finance,
            descriptionAr: 'نشاط',
            descriptionEn: 'Activity',
            descriptionZgh: 'ⵜⵉⴳⴰⵡⵜ',
            timeLabelAr: 'الآن',
            timeLabelEn: 'Now',
            timeLabelZgh: 'ⵜⵓⵔⴰ',
            likes: 0,
            occurredAt: DateTime.utc(2026, 8, 15, hour),
          ),
      ];

      final partial = combineFeedStates(
        AsyncData([post]),
        AsyncData(activities),
        postsLimit: 10,
        activitiesLimit: 10,
      ).requireValue;
      final complete = combineFeedStates(
        AsyncData([post]),
        AsyncData(activities),
        postsLimit: 10,
        activitiesLimit: 20,
      ).requireValue;

      expect(partial.whereType<PostFeedItem>(), isEmpty);
      expect(complete.whereType<PostFeedItem>(), hasLength(1));
      expect(complete.last, isA<PostFeedItem>());
    });

    test('community images are resized and converted for efficient upload', () {
      final source = test_image.Image(width: 2400, height: 1800);
      test_image.fill(source, color: test_image.ColorRgb8(34, 139, 94));
      final compressed = compressCommunityImageBytes(
        test_image.encodePng(source),
      );
      final decoded = test_image.decodeJpg(compressed)!;

      expect(decoded.width, lessThanOrEqualTo(communityImageMaxDimension));
      expect(decoded.height, lessThanOrEqualTo(communityImageMaxDimension));
      expect(
        compressed.lengthInBytes,
        lessThan(communityImageMaxStoredSizeBytes),
      );
    });

    test('profile and residence images use compact display dimensions', () {
      final source = test_image.Image(width: 2200, height: 1600);
      test_image.fill(source, color: test_image.ColorRgb8(34, 139, 94));

      final compressed = compressDisplayImageBytes(
        test_image.encodePng(source),
      );
      final decoded = test_image.decodeJpg(compressed)!;

      expect(decoded.width, lessThanOrEqualTo(displayImageMaxDimension));
      expect(decoded.height, lessThanOrEqualTo(displayImageMaxDimension));
      expect(
        compressed.lengthInBytes,
        lessThan(displayImageMaxStoredSizeBytes),
      );
    });

    test('residence dashboard mock covers every dashboard section', () {
      final dashboard = MockResidenceRepository().getDashboardData();

      expect(dashboard.monthlyDue, greaterThan(0));
    });

    test('residence document types are normalized from safe extensions', () {
      expect(
        residenceDocumentContentType('rules.PDF', null),
        'application/pdf',
      );
      expect(
        residenceDocumentContentType('photo.jpeg', 'image/jpeg'),
        'image/jpeg',
      );
      expect(residenceDocumentContentType('archive.zip', null), isEmpty);
      expect(residenceDocumentMaxSizeBytes, 15 * 1024 * 1024);
    });

    test('transaction attachments use stable low-collision numeric names', () {
      final name = residenceTransactionAttachmentName('transaction-1284');

      expect(name, matches(RegExp(r'^مرفق-[0-9]{12}$')));
      expect(residenceTransactionAttachmentName('transaction-1284'), name);
      expect(
        residenceTransactionAttachmentName('transaction-11284'),
        isNot(name),
      );
      expect(name, isNot(contains('transaction')));
    });

    test(
      'important residence notifications are derived and limited to three',
      () {
        final notifications = deriveImportantResidenceNotifications(
          now: DateTime(2026, 7, 29),
          joinedAt: DateTime(2026, 4, 15),
          duesOverview: ResidenceDuesOverview(
            dues: const [
              ResidenceDue(
                id: '2026-05_apartment-01',
                apartmentId: 'apartment-01',
                apartmentNumber: '01',
                periodKey: '2026-05',
                amountDue: 150,
                amountPaid: 150,
                status: ResidenceDueStatus.paid,
              ),
              ResidenceDue(
                id: '2026-04_apartment-01',
                apartmentId: 'apartment-01',
                apartmentNumber: '01',
                periodKey: '2026-04',
                amountDue: 150,
                amountPaid: 25,
                status: ResidenceDueStatus.partial,
              ),
              ResidenceDue(
                id: '2026-03_apartment-01',
                apartmentId: 'apartment-01',
                apartmentNumber: '01',
                periodKey: '2026-03',
                amountDue: 150,
                amountPaid: 0,
                status: ResidenceDueStatus.unpaid,
              ),
            ],
            payments: [
              ResidenceDuePayment(
                id: 'payment-01',
                paymentGroupId: 'payment-group',
                dueId: '2026-05_apartment-01',
                apartmentId: 'apartment-01',
                apartmentNumber: '01',
                amount: 150,
                paidAt: DateTime(2026, 6, 10),
                note: '',
                recordedBy: 'president',
              ),
              ResidenceDuePayment(
                id: 'payment-02',
                paymentGroupId: 'payment-group',
                dueId: '2026-04_apartment-01',
                apartmentId: 'apartment-01',
                apartmentNumber: '01',
                amount: 25,
                paidAt: DateTime(2026, 6, 10),
                note: '',
                recordedBy: 'president',
              ),
            ],
          ),
        );

        expect(notifications, hasLength(3));
        expect(notifications.first.amount, 175);
        expect(notifications.map((notification) => notification.kind), [
          ImportantResidenceNotificationKind.paymentRecorded,
          ImportantResidenceNotificationKind.overdueDues,
          ImportantResidenceNotificationKind.membershipApproved,
        ]);
      },
    );

    test('membership approval is always an important notification', () {
      final notifications = deriveImportantResidenceNotifications(
        now: DateTime(2026, 7, 29),
        joinedAt: null,
        duesOverview: ResidenceDuesOverview.empty,
      );

      expect(notifications, hasLength(1));
      expect(
        notifications.single.kind,
        ImportantResidenceNotificationKind.membershipApproved,
      );
    });

    test('residence finances derive annual totals and all-time balance', () {
      final finances = ResidenceFinances.fromTransactions(
        now: DateTime(2026, 7),
        paidResidents: 1,
        totalResidents: 2,
        transactions: [
          ResidenceTransaction(
            id: 'current-income',
            type: ResidenceTransactionType.income,
            amount: 100,
            date: DateTime(2026, 7, 1),
            name: 'مدخول',
            source: ResidenceTransactionSource.manual,
          ),
          ResidenceTransaction(
            id: 'maintenance',
            type: ResidenceTransactionType.expense,
            amount: 40,
            date: DateTime(2026, 7, 2),
            name: 'صيانة',
            source: ResidenceTransactionSource.manual,
            expenseCategory: ResidenceExpenseCategory.maintenance,
          ),
          ResidenceTransaction(
            id: 'custom-expense',
            type: ResidenceTransactionType.expense,
            amount: 10,
            date: DateTime(2026, 7, 3),
            name: 'مصروف خاص',
            source: ResidenceTransactionSource.manual,
            expenseCategory: ResidenceExpenseCategory.custom,
          ),
          ResidenceTransaction(
            id: 'previous-income',
            type: ResidenceTransactionType.income,
            amount: 200,
            date: DateTime(2025, 12, 1),
            name: 'مدخول سابق',
            source: ResidenceTransactionSource.manual,
          ),
        ],
      );

      expect(finances.totalIncome, 100);
      expect(finances.totalExpenses, 50);
      expect(finances.currentBalance, 250);
      expect(finances.collectionRate, .5);
      expect(finances.breakdown, hasLength(2));
      expect(finances.recentExpenses, hasLength(2));
    });

    test('collection rate excludes dues from deleted apartments', () {
      final paidApartments = countPaidActiveApartments(
        activeTrackedApartmentIds: {'active-apartment', 'unpaid-apartment'},
        paidApartmentIds: {'active-apartment', 'deleted-apartment'},
      );
      final finances = ResidenceFinances.fromTransactions(
        transactions: const [],
        paidResidents: paidApartments,
        totalResidents: 2,
      );

      expect(paidApartments, 1);
      expect(finances.collectionRate, .5);
    });

    test('deleted apartment payments are excluded from finances', () {
      const activeTrackedApartmentIds = {'active-apartment'};

      expect(
        isActiveTrackedApartment('active-apartment', activeTrackedApartmentIds),
        isTrue,
      );
      expect(
        isActiveTrackedApartment(
          'deleted-apartment',
          activeTrackedApartmentIds,
        ),
        isFalse,
      );
    });

    test('opening balance affects balance without becoming income', () {
      final finances = ResidenceFinances.fromTransactions(
        now: DateTime(2026, 8, 6),
        paidResidents: 0,
        totalResidents: 0,
        transactions: [
          ResidenceTransaction(
            id: 'opening-balance',
            type: ResidenceTransactionType.income,
            amount: 1000,
            date: DateTime(2026, 8, 1),
            name: 'openingBalance',
            source: ResidenceTransactionSource.openingBalance,
          ),
          ResidenceTransaction(
            id: 'income',
            type: ResidenceTransactionType.income,
            amount: 150,
            date: DateTime(2026, 8, 2),
            name: 'مدخول',
            source: ResidenceTransactionSource.manual,
          ),
        ],
      );

      expect(finances.hasOpeningBalance, isTrue);
      expect(finances.totalIncome, 150);
      expect(finances.currentBalance, 1150);
    });

    test('residence member assignments reference configured apartments', () {
      final data = _FakeResidenceMembersRepository.initialData;
      final apartmentIds = data.apartments
          .map((apartment) => apartment.id)
          .toSet();

      expect(data.buildings, hasLength(1));
      expect(data.apartments, isNotEmpty);
      expect(data.members, isNotEmpty);
      expect(
        data.members.every((member) => member.phone.startsWith('+')),
        isTrue,
      );
      expect(
        data.members
            .where((member) => member.apartmentId != null)
            .every((member) => apartmentIds.contains(member.apartmentId)),
        isTrue,
      );
    });

    test('residence floors are ordered by their Firestore order field', () {
      final floors = [
        const ResidenceFloor(
          id: 'third',
          nameAr: 'الثالث',
          nameEn: 'Third',
          apartments: [],
          order: 3,
        ),
        const ResidenceFloor(
          id: 'ground',
          nameAr: 'الأرضي',
          nameEn: 'Ground',
          apartments: [],
          order: 0,
        ),
        const ResidenceFloor(
          id: 'without-order',
          nameAr: 'قديم',
          nameEn: 'Legacy',
          apartments: [],
        ),
      ]..sort(compareResidenceFloorsByOrder);

      expect(floors.map((floor) => floor.id), [
        'ground',
        'third',
        'without-order',
      ]);
    });

    test('apartment numbers are ordered numerically', () {
      final numbers = ['10', '9', '02', '1']
        ..sort(compareResidenceApartmentNumbers);

      expect(numbers, ['1', '02', '9', '10']);
    });

    test('residence settings repository persists management changes', () async {
      final repository = _FakeResidenceSettingsRepository();
      final original = await repository.load('test-residence');
      expect(original.city, '6141010');
      expect(original.defaultSubscriptionAmount, 150);
      expect(FirestoreResidenceSetupRepository.defaultSubscriptionAmount, 150);

      await repository.save(
        original.copyWith(
          defaultSubscriptionAmount: 450,
          joinRequestsEnabled: false,
        ),
      );

      final updated = await repository.load('test-residence');
      expect(updated.defaultSubscriptionAmount, 450);
      expect(updated.joinRequestsEnabled, isFalse);
      expect(updated.residenceId, original.residenceId);
      expect(updated.invitationUrl, original.invitationUrl);
      expect(updated.buildings.single.floorCount, 3);
      expect(updated.managementOrganization, isNotEmpty);
      expect(updated.bankAccount, isNotEmpty);
    });

    test('building floor count excludes the ground floor', () {
      expect(
        ResidenceBuildingConfiguration.upperFloorCountFromStoredFloors(5),
        4,
      );
      expect(
        ResidenceBuildingConfiguration.upperFloorCountFromStoredFloors(1),
        0,
      );
      expect(
        ResidenceBuildingConfiguration.upperFloorCountFromStoredFloors(0),
        0,
      );
      expect(
        const ResidenceBuildingConfiguration(
          id: 'main',
          name: 'Main',
          floorCount: 4,
        ).storedFloorCount,
        5,
      );
    });
  });

  group('authentication foundation', () {
    test('limits simulated authentication to web loopback hosts', () {
      expect(
        isLocalhostAuthSimulation(
          isWeb: true,
          uri: Uri.parse('http://localhost:8080/auth/phone'),
        ),
        isTrue,
      );
      expect(
        isLocalhostAuthSimulation(
          isWeb: true,
          uri: Uri.parse('http://127.0.0.1:8080/auth/phone'),
        ),
        isTrue,
      );
      expect(
        isLocalhostAuthSimulation(
          isWeb: true,
          uri: Uri.parse('http://[::1]:8080/auth/phone'),
        ),
        isTrue,
      );
      expect(
        isLocalhostAuthSimulation(
          isWeb: true,
          uri: Uri.parse('https://localhost.example.com/auth/phone'),
        ),
        isFalse,
      );
      expect(
        isLocalhostAuthSimulation(
          isWeb: false,
          uri: Uri.parse('http://localhost:8080/auth/phone'),
        ),
        isFalse,
      );
      expect(
        isLocalhostAuthSimulation(
          isWeb: true,
          uri: Uri.parse('http://localhost:8080/auth/phone'),
          enabled: false,
        ),
        isFalse,
      );
    });

    test('localhost repository authenticates without the SMS API', () async {
      final container = ProviderContainer(
        overrides: [
          localhostAuthSimulationProvider.overrideWithValue(true),
          phoneVerificationApiProvider.overrideWith(
            (ref) => throw StateError('SMS API must not be created'),
          ),
          firebaseAuthProvider.overrideWith(
            (ref) => throw StateError('Firebase Auth must not be created'),
          ),
        ],
      );
      addTearDown(container.dispose);

      final repository = container.read(authRepositoryProvider);
      expect(repository, isA<LocalhostAuthRepository>());

      await repository.sendVerificationCode('+2121', languageCode: 'ar');
      await repository.confirmVerificationCode('7');

      expect(repository.currentUser?.phoneNumber, '+2121');
      expect(repository.currentUser?.uid, 'localhost-2121');
    });

    test('local real authentication is limited to the dedicated phone', () {
      expect(localDevelopmentPhoneNumber, '+212708708001');
      expect(isLoopbackUri(Uri.parse('http://localhost:8080')), isTrue);
      expect(isLoopbackUri(Uri.parse('https://darjar.app')), isFalse);
    });

    test('normalizes trusted absolute invitation launch routes', () {
      expect(
        normalizePlatformInitialLocation(
          'https://darjar.app/join/48273165?source=message',
        ),
        '/join/48273165?source=message',
      );
      expect(
        normalizePlatformInitialLocation('https://example.com/join/48273165'),
        isNull,
      );
      expect(
        normalizePlatformInitialLocation('http://darjar.app/join/48273165'),
        isNull,
      );
    });

    test('normalizes equivalent international phone formats', () {
      expect(normalizePhoneNumber('+212 6 12-34-56-78'), '+212612345678');
      expect(normalizePhoneNumber('00212 6 12 34 56 78'), '+212612345678');
    });

    test('normalizes national and international service phone formats', () {
      for (final number in [
        '06 12 34 56 78',
        '+212 (0)6-12-34-56-78',
        '00212 6 12 34 56 78',
        '212612345678',
        '٠٦ ١٢ ٣٤ ٥٦ ٧٨',
        '۰۶ ۱۲ ۳۴ ۵۶ ۷۸',
      ]) {
        expect(normalizeServicePhoneNumber(number), '+212612345678');
      }
      expect(
        normalizeServicePhoneNumber('06 12 34 56 78', countryCode: '+33'),
        '+33612345678',
      );
      expect(normalizeServicePhoneNumber('+33 6 12 34 56 78'), '+33612345678');
    });

    test('formats phone numbers with a parenthesized country code', () {
      expect(
        formatPhoneNumberForDisplay('+212 6 01 19 13 22'),
        '(212)601191322',
      );
      expect(formatPhoneNumberForDisplay('06 01 19 13 22'), '(212)601191322');
      expect(formatPhoneNumberForDisplay('+33 6 12 34 56 78'), '(33)612345678');
    });

    test('splits and rebuilds international phone numbers', () {
      expect(splitInternationalPhoneNumber('+212 6 00 00 00 01'), (
        countryCode: '+212',
        nationalNumber: '600000001',
      ));
      expect(splitInternationalPhoneNumber('+33 6 12 34 56 78'), (
        countryCode: '+33',
        nationalNumber: '612345678',
      ));
      expect(
        formatInternationalPhoneNumber('+212', '5 22 11 22 33'),
        '+212 5 22 11 22 33',
      );
      expect(splitInternationalPhoneNumber('+353 87 123 4567'), (
        countryCode: '+353',
        nationalNumber: '871234567',
      ));
    });

    test('offers prominent Arab, European, and North American codes', () {
      expect(supportedCountries.length, greaterThanOrEqualTo(30));
      expect(
        supportedCountries.map((country) => country.code).toSet(),
        hasLength(supportedCountries.length),
      );
      expect(
        supportedCountryCallingCodes.toSet(),
        supportedCountries.map((country) => country.code).toSet(),
      );
      expect(
        supportedCountryCallingCodes,
        containsAll(<String>[
          '+212',
          '+966',
          '+971',
          '+33',
          '+44',
          '+49',
          '+1',
        ]),
      );
    });

    test('normalizes supported Moroccan mobile number formats', () {
      expect(normalizeMoroccanPhoneNumber('06 00 00 00 01'), '+212600000001');
      expect(normalizeMoroccanPhoneNumber('+212 600 000 001'), '+212600000001');
      expect(isValidMoroccanMobileNumber('+212600000001'), isTrue);
      expect(isValidMoroccanMobileNumber('+212500000001'), isFalse);
    });

    testWidgets('Arabic phone entry opens the public privacy policy', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.auth,
        authRepository: _FakeAuthRepository(signedIn: false),
      );

      expect(find.text('ابدأ برقم هاتفك'), findsOneWidget);
      expect(
        find.text('أدخل رقم هاتفك للدخول إلى حسابك أو إنشاء حساب جديد.'),
        findsOneWidget,
      );

      final phoneField = find.byKey(const Key('auth-phone-field'));
      await tester.enterText(phoneField, '0612345678');
      final privacyLink = find.text('سياسة الخصوصية');
      await tester.ensureVisible(privacyLink);
      await tester.tap(privacyLink);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('public-privacy-page')), findsOneWidget);
      expect(find.byKey(const Key('privacy-policy-content')), findsOneWidget);

      await tester.tap(find.byKey(const Key('public-legal-back-button')));
      await tester.pumpAndSettle();
      final field = tester.widget<EditableText>(
        find.descendant(of: phoneField, matching: find.byType(EditableText)),
      );
      expect(field.controller.text, '0612345678');
    });

    testWidgets('signed-out resident verifies a phone before residence setup', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository(signedIn: false);
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        authRepository: authRepository,
      );

      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('phone-auth-page')), findsOneWidget);
      expect(find.byKey(const Key('phone-auth-brand')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('phone-auth-brand')),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
      expect(
        tester.getCenter(find.text('+212')).dx,
        lessThan(
          tester.getCenter(find.byKey(const Key('auth-phone-field'))).dx,
        ),
      );
      expect(find.byKey(const Key('auth-country-code-field')), findsOneWidget);
      expect(
        Directionality.of(
          tester.element(find.byKey(const Key('auth-phone-field'))),
        ),
        TextDirection.rtl,
      );
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('auth-phone-field')),
                matching: find.byType(TextField),
              ),
            )
            .textDirection,
        TextDirection.ltr,
      );
      await tester.tap(find.byKey(const Key('auth-country-code-field')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('country-code-picker-sheet')),
        findsOneWidget,
      );
      expect(find.text('المغرب'), findsOneWidget);
      expect(find.text('الدول العربية'), findsOneWidget);
      expect(
        tester
            .getSize(find.byKey(const Key('country-code-picker-sheet')))
            .height,
        480,
      );
      await tester.scrollUntilVisible(
        find.text('فرنسا'),
        300,
        scrollable: find.descendant(
          of: find.byKey(const Key('country-code-options')),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('فرنسا'), findsOneWidget);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('country-code-picker-sheet')), findsNothing);
      await tester.tap(find.byKey(const Key('auth-country-code-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('country-code-option-+212')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('auth-phone-field')),
        '+212 600 000 001',
      );
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('auth-phone-field')),
                matching: find.byType(TextField),
              ),
            )
            .controller
            ?.text,
        '2126000000',
      );
      await tester.enterText(
        find.byKey(const Key('auth-phone-field')),
        '0600000001',
      );
      final phoneField = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('auth-phone-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(phoneField.keyboardType, TextInputType.number);
      await tester.tap(find.byKey(const Key('send-verification-code-button')));
      await tester.pumpAndSettle();

      expect(authRepository.requestedPhoneNumber, '+212600000001');
      expect(authRepository.requestedLanguageCode, 'ar');
      expect(find.textContaining('(212)600000001'), findsOneWidget);
      final codeDescription = tester.widget<Text>(
        find.byKey(const Key('auth-step-description')),
      );
      expect(codeDescription.data, contains('\u2066(212)600000001\u2069'));
      expect(
        find.byKey(const Key('auth-verification-code-field')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('auth-verification-code-field')),
        '123456',
      );
      await tester.tap(
        find.byKey(const Key('confirm-verification-code-button')),
      );
      await tester.pumpAndSettle();

      expect(authRepository.confirmedCode, '123456');
      expect(find.byKey(const Key('residence-setup-page')), findsOneWidget);
      expect(
        find.byKey(const Key('residence-setup-signed-in-footer')),
        findsOneWidget,
      );
      expect(find.text('أنت مسجّل الدخول بالرقم'), findsOneWidget);
      expect(find.text('(212)600000001'), findsOneWidget);

      final signedInFooter = find.byKey(
        const Key('residence-setup-signed-in-footer'),
      );
      final signedInPhone = find.byKey(
        const Key('residence-setup-signed-in-phone'),
      );
      final setupSignOut = find.byKey(
        const Key('residence-setup-sign-out-button'),
      );
      expect(
        tester.getBottomLeft(signedInFooter).dy,
        greaterThan(
          tester.view.physicalSize.height / tester.view.devicePixelRatio - 40,
        ),
      );
      expect(
        tester.getTopLeft(setupSignOut).dy,
        greaterThan(tester.getBottomLeft(signedInPhone).dy),
      );

      await tester.ensureVisible(setupSignOut);
      await tester.tap(setupSignOut);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('sign-out-confirmation-dialog')),
        findsOneWidget,
      );
      expect(authRepository.currentUser, isNotNull);

      await tester.tap(find.byKey(const Key('cancel-sign-out-button')));
      await tester.pumpAndSettle();
      expect(authRepository.currentUser, isNotNull);

      await tester.tap(setupSignOut);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-sign-out-button')));
      await tester.pumpAndSettle();

      expect(authRepository.currentUser, isNull);
      expect(find.byKey(const Key('phone-auth-page')), findsOneWidget);
    });

    testWidgets('phone auth exposes safe verification diagnostics', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository(
        signedIn: false,
        sendFailure: const AuthFailure(
          'unknown',
          message:
              'An unknown error occurred for +212600000001: '
              'ProviderError (verification/billing-not-enabled).',
        ),
      );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        authRepository: authRepository,
      );

      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-phone-field')),
        '0600000001',
      );
      await tester.tap(find.byKey(const Key('send-verification-code-button')));
      await tester.pumpAndSettle();

      final details = tester.widget<SelectableText>(
        find.byKey(const Key('auth-error-technical-details')),
      );
      expect(details.data, contains('Verification code: unknown'));
      expect(details.data, contains('verification/billing-not-enabled'));
      expect(details.data, contains('[phone redacted]'));
      expect(details.data, isNot(contains('+212600000001')));
    });

    testWidgets('wrong verification code hides technical details', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository(
        signedIn: false,
        confirmFailure: const AuthFailure(
          'invalid-verification-code',
          message: 'HTTP 401: verification provider rejected the code',
        ),
      );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        authRepository: authRepository,
      );

      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-phone-field')),
        '0600000001',
      );
      await tester.tap(find.byKey(const Key('send-verification-code-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-verification-code-field')),
        '123456',
      );
      await tester.tap(
        find.byKey(const Key('confirm-verification-code-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('رمز التحقق غير صحيح. راجع الرمز وحاول مجدداً.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('auth-error-technical-details')),
        findsNothing,
      );
      expect(find.textContaining('HTTP 401'), findsNothing);
    });

    testWidgets('phone auth enables resending after a visible countdown', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository(signedIn: false);
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        authRepository: authRepository,
      );

      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-phone-field')),
        '0600000001',
      );
      await tester.tap(find.byKey(const Key('send-verification-code-button')));
      await tester.pump();

      final resendButton = find.byKey(
        const Key('resend-verification-code-button'),
      );
      expect(find.text('إعادة إرسال الرمز بعد 60 ثانية'), findsOneWidget);
      expect(tester.widget<DarJarButton>(resendButton).onPressed, isNull);

      await tester.pump(const Duration(seconds: 30));
      expect(find.text('إعادة إرسال الرمز بعد 30 ثانية'), findsOneWidget);
      expect(tester.widget<DarJarButton>(resendButton).onPressed, isNull);

      await tester.pump(const Duration(seconds: 30));
      expect(find.text('إعادة إرسال الرمز'), findsOneWidget);
      expect(tester.widget<DarJarButton>(resendButton).onPressed, isNotNull);

      await tester.tap(resendButton);
      await tester.pump();
      expect(authRepository.sendVerificationCodeCallCount, 2);
      expect(find.text('إعادة إرسال الرمز بعد 60 ثانية'), findsOneWidget);
    });

    testWidgets('localhost auth accepts any non-empty phone and code', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository(signedIn: false);
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        authRepository: authRepository,
        localhostAuthSimulation: true,
      );

      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('auth-phone-field')), '1');
      await tester.tap(find.byKey(const Key('send-verification-code-button')));
      await tester.pumpAndSettle();

      expect(authRepository.requestedPhoneNumber, '+2121');
      expect(
        find.byKey(const Key('auth-verification-code-field')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('auth-verification-code-field')),
        '7local-test',
      );
      await tester.tap(
        find.byKey(const Key('confirm-verification-code-button')),
      );
      await tester.pumpAndSettle();

      expect(authRepository.confirmedCode, '7');
      expect(find.byKey(const Key('residence-setup-page')), findsOneWidget);
    });

    testWidgets('resident accepts selected invitations from multiple homes', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository(signedIn: false);
      final accountRepository = _FakeAccountOnboardingRepository(
        resolution: const AccountResolution(
          phoneNumber: '+212600000001',
          profile: null,
          invitations: [
            ResidenceInvitation(
              path: 'residences/yasmine/invitations/invitation-1',
              id: 'invitation-1',
              residenceId: 'yasmine',
              residenceName: 'إقامة الياسمين',
              residenceAddress: 'المعاريف، الدار البيضاء',
              suggestedFirstName: 'أمينة',
              suggestedLastName: 'المريني',
              apartmentId: 'apartment-12',
              role: 'resident',
            ),
            ResidenceInvitation(
              path: 'residences/andalous/invitations/invitation-2',
              id: 'invitation-2',
              residenceId: 'andalous',
              residenceName: 'إقامة الأندلس',
              residenceAddress: 'أكدال، الرباط',
              suggestedFirstName: 'أمينة',
              suggestedLastName: 'المريني',
              apartmentId: 'apartment-5',
              role: 'owner',
            ),
          ],
        ),
      );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        authRepository: authRepository,
        accountRepository: accountRepository,
      );

      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-phone-field')),
        '0600000001',
      );
      await tester.tap(find.byKey(const Key('send-verification-code-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-verification-code-field')),
        '123456',
      );
      await tester.tap(
        find.byKey(const Key('confirm-verification-code-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('account-resolution-page')), findsOneWidget);
      expect(find.byKey(const Key('account-resolution-brand')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('account-resolution-brand')),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
      expect(find.text('أمينة المريني'), findsOneWidget);
      expect(find.text('(212)600000001'), findsOneWidget);
      expect(find.text('إقامة الياسمين'), findsOneWidget);
      expect(find.text('إقامة الأندلس'), findsOneWidget);

      await tester.tap(
        find.byKey(
          const ValueKey('residence-invitation-checkbox-invitation-1'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('accept-selected-invitations-button')),
      );
      await tester.tap(
        find.byKey(const Key('accept-selected-invitations-button')),
      );
      await tester.pumpAndSettle();

      expect(accountRepository.acceptedInvitations.map((item) => item.id), [
        'invitation-1',
      ]);
      expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
    });

    testWidgets('resident completes an optional invitation last name', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository(signedIn: false);
      final accountRepository = _FakeAccountOnboardingRepository(
        resolution: const AccountResolution(
          phoneNumber: '+212600000001',
          profile: null,
          invitations: [
            ResidenceInvitation(
              path: 'residences/yasmine/invitations/invitation-1',
              id: 'invitation-1',
              residenceId: 'yasmine',
              residenceName: 'إقامة الياسمين',
              residenceAddress: 'المعاريف، الدار البيضاء',
              suggestedFirstName: 'أمينة',
              suggestedLastName: '',
              apartmentId: 'apartment-12',
              role: 'resident',
            ),
          ],
        ),
      );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        authRepository: authRepository,
        accountRepository: accountRepository,
      );

      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-phone-field')),
        '0600000001',
      );
      await tester.tap(find.byKey(const Key('send-verification-code-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-verification-code-field')),
        '123456',
      );
      await tester.tap(
        find.byKey(const Key('confirm-verification-code-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('account-resolution-last-name-field')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(
          const ValueKey('residence-invitation-checkbox-invitation-1'),
        ),
      );
      await tester.ensureVisible(
        find.byKey(const Key('accept-selected-invitations-button')),
      );
      await tester.tap(
        find.byKey(const Key('accept-selected-invitations-button')),
      );
      await tester.pumpAndSettle();
      expect(accountRepository.acceptedInvitations, isEmpty);

      await tester.enterText(
        find.byKey(const Key('account-resolution-last-name-field')),
        'المريني',
      );
      await tester.tap(
        find.byKey(const Key('accept-selected-invitations-button')),
      );
      await tester.pumpAndSettle();

      expect(accountRepository.acceptedLastName, 'المريني');
      expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
    });

    testWidgets('existing user enters the app without residence setup', (
      tester,
    ) async {
      final accountRepository = _FakeAccountOnboardingRepository(
        resolution: const AccountResolution(
          phoneNumber: '+212600000001',
          profile: UserProfile(
            firstName: 'أمينة',
            lastName: 'المريني',
            phoneNumber: '+212600000001',
          ),
          invitations: [
            ResidenceInvitation(
              path: 'residences/andalous/invitations/invitation-new',
              id: 'invitation-new',
              residenceId: 'andalous',
              residenceName: 'الأندلس',
              residenceAddress: 'أكدال، الرباط',
              suggestedFirstName: 'أمينة',
              suggestedLastName: 'المريني',
              apartmentId: 'apartment-5',
              role: 'resident',
            ),
          ],
        ),
      );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        accountRepository: accountRepository,
      );

      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
      expect(find.byKey(const Key('residence-setup-page')), findsNothing);
      expect(find.byKey(const Key('account-resolution-page')), findsNothing);
    });
  });

  group('residence setup foundation', () {
    test('removes generic residence prefixes from names', () {
      expect(normalizeResidenceName('إقامة النخيل'), 'النخيل');
      expect(normalizeResidenceName('اقامة النخيل'), 'النخيل');
      expect(normalizeResidenceName('Résidence Les Palmiers'), 'Les Palmiers');
      expect(normalizeResidenceName('residence: Alia'), 'Alia');
      expect(normalizeResidenceName('النخيل'), 'النخيل');
    });

    test('normalizes residence codes before lookup', () {
      expect(normalizeResidenceCode('48 27-31 65'), '48273165');
      expect(isValidResidenceCode('48273165'), isTrue);
      expect(isValidResidenceCode('4827316A'), isFalse);
      expect(isValidResidenceCode('1234'), isFalse);
    });

    test(
      'sorts join apartments by floor order and numeric apartment number',
      () {
        const apartment9 = ResidenceJoinApartment(
          id: 'apartment-9',
          number: '9',
          buildingNameAr: 'العمارة الرئيسية',
          buildingNameEn: 'Main building',
          floorNameAr: 'الطابق الأول',
          floorNameEn: 'First floor',
          floorOrder: 1,
        );
        const apartment10 = ResidenceJoinApartment(
          id: 'apartment-10',
          number: '10',
          buildingNameAr: 'العمارة الرئيسية',
          buildingNameEn: 'Main building',
          floorNameAr: 'الطابق الأول',
          floorNameEn: 'First floor',
          floorOrder: 1,
        );
        const groundApartment = ResidenceJoinApartment(
          id: 'apartment-2',
          number: '2',
          buildingNameAr: 'العمارة الرئيسية',
          buildingNameEn: 'Main building',
          floorNameAr: 'الطابق الأرضي',
          floorNameEn: 'Ground floor',
          floorOrder: 0,
        );

        final apartments = [apartment10, apartment9, groundApartment]
          ..sort(compareResidenceJoinApartments);

        expect(apartments.map((apartment) => apartment.id), [
          'apartment-2',
          'apartment-9',
          'apartment-10',
        ]);
      },
    );

    testWidgets('resident finds a residence and joins immediately', (
      tester,
    ) async {
      final setupRepository = _FakeResidenceSetupRepository(
        residence: const ResidenceCodeSummary(
          residenceId: 'residence-yasmine',
          code: '48273165',
          name: 'إقامة الياسمين',
          address: 'حي المعاريف',
          city: '6141010',
          joinRequestsEnabled: true,
          apartments: [
            ResidenceJoinApartment(
              id: 'apartment-12',
              number: '12',
              buildingNameAr: 'العمارة الرئيسية',
              buildingNameEn: 'Main building',
              floorNameAr: 'الطابق الأول',
              floorNameEn: 'First floor',
            ),
          ],
        ),
      );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        residenceSetupRepository: setupRepository,
      );

      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('join-my-residence-option')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('join-first-name-field')), findsNothing);
      await tester.enterText(
        find.byKey(const Key('join-residence-code-field')),
        '48273165',
      );
      await tester.tap(find.byKey(const Key('search-residence-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('residence-search-result')), findsOneWidget);
      expect(find.text('إقامة الياسمين'), findsOneWidget);
      expect(find.textContaining('حي المعاريف'), findsOneWidget);
      expect(find.text('لا يتم إظهار النسب للسكان الآخرين.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('join-first-name-field')),
        'أمين',
      );
      await tester.enterText(
        find.byKey(const Key('join-last-name-field')),
        'المريني',
      );
      await tester.tap(find.byKey(const Key('join-apartment-field')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('الشقة 12 · العمارة الرئيسية · الطابق الأول').last,
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('join-found-residence-button')),
      );
      await tester.tap(find.byKey(const Key('join-found-residence-button')));
      await tester.pumpAndSettle();

      expect(setupRepository.requestedResidence?.code, '48273165');
      expect(setupRepository.requestedApartmentId, 'apartment-12');
      expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
    });

    testWidgets(
      'public invitation displays the existing account name as text',
      (tester) async {
        final setupRepository = _FakeResidenceSetupRepository(
          residence: const ResidenceCodeSummary(
            residenceId: 'residence-yasmine',
            code: '48273165',
            name: 'إقامة الياسمين',
            address: 'حي المعاريف',
            city: '6141010',
            joinRequestsEnabled: true,
            apartments: [
              ResidenceJoinApartment(
                id: 'apartment-12',
                number: '12',
                buildingNameAr: 'العمارة الرئيسية',
                buildingNameEn: 'Main building',
                floorNameAr: 'الطابق الأول',
                floorNameEn: 'First floor',
              ),
            ],
          ),
        );

        await _pumpApp(
          tester,
          size: const Size(390, 844),
          initialLocation: null,
          platformInitialLocation: AppRoutes.residenceInvitation('48273165'),
          useBootstrap: true,
          residenceSetupRepository: setupRepository,
          accountRepository: _FakeAccountOnboardingRepository(
            resolution: const AccountResolution(
              phoneNumber: '+212600000001',
              profile: UserProfile(
                firstName: 'مريم',
                lastName: 'بناني',
                phoneNumber: '+212600000001',
              ),
              invitations: [],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('phone-auth-page')), findsNothing);
        expect(
          find.byKey(const Key('residence-search-result')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<TextField>(
                find.descendant(
                  of: find.byKey(const Key('join-residence-code-field')),
                  matching: find.byType(TextField),
                ),
              )
              .controller
              ?.text,
          '48273165',
        );
        expect(find.byKey(const Key('join-first-name-field')), findsNothing);
        expect(find.byKey(const Key('join-last-name-field')), findsNothing);
        expect(find.text('مريم بناني'), findsOneWidget);
        await tester.tap(find.byKey(const Key('join-apartment-field')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.text('الشقة 12 · العمارة الرئيسية · الطابق الأول').last,
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('join-found-residence-button')),
        );
        await tester.tap(find.byKey(const Key('join-found-residence-button')));
        await tester.pumpAndSettle();
        expect(setupRepository.requestedApartmentId, 'apartment-12');
      },
    );

    testWidgets(
      'invitation link opens the feed for an existing residence member',
      (tester) async {
        final setupRepository = _FakeResidenceSetupRepository(
          residence: const ResidenceCodeSummary(
            residenceId: 'residence-yasmine',
            code: '48273165',
            name: 'إقامة الياسمين',
            address: 'حي المعاريف',
            city: '6141010',
            joinRequestsEnabled: true,
          ),
        );
        final contextRepository = _FakeResidenceContextRepository();

        await _pumpApp(
          tester,
          size: const Size(390, 844),
          initialLocation: null,
          platformInitialLocation: AppRoutes.residenceInvitation('48273165'),
          useBootstrap: true,
          residenceSetupRepository: setupRepository,
          residenceContextRepository: contextRepository,
          residenceContext: const ResidenceContext(
            residences: [
              UserResidence(
                id: 'test-residence',
                name: 'إقامة الاختبار',
                address: 'شارع الاختبار',
                city: '6141010',
                role: 'owner',
                apartmentId: '',
              ),
              UserResidence(
                id: 'residence-yasmine',
                name: 'إقامة الياسمين',
                address: 'حي المعاريف',
                city: '6141010',
                role: 'resident',
                apartmentId: 'apartment-12',
              ),
            ],
            activeResidenceId: 'test-residence',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
        expect(find.byKey(const ValueKey('join-residence-form')), findsNothing);
        expect(contextRepository.selectedResidenceId, 'residence-yasmine');
        expect(setupRepository.requestedResidence, isNull);
      },
    );

    testWidgets('invitation link resumes after the first phone verification', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository(signedIn: false);
      final setupRepository = _FakeResidenceSetupRepository(
        residence: const ResidenceCodeSummary(
          residenceId: 'residence-yasmine',
          code: '48273165',
          name: 'إقامة الياسمين',
          address: 'حي المعاريف',
          city: '6141010',
          joinRequestsEnabled: true,
          apartments: [
            ResidenceJoinApartment(
              id: 'apartment-12',
              number: '12',
              buildingNameAr: 'العمارة الرئيسية',
              buildingNameEn: 'Main building',
              floorNameAr: 'الطابق الأول',
              floorNameEn: 'First floor',
            ),
          ],
        ),
      );

      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: null,
        platformInitialLocation: 'https://darjar.app/join/48273165',
        useBootstrap: true,
        authRepository: authRepository,
        residenceSetupRepository: setupRepository,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('phone-auth-page')), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const Key('phone-auth-page'))),
      );
      // Simulate Android/go_router dropping the nested `from` query while the
      // resident completes phone verification.
      container.read(appRouterProvider).go(AppRoutes.auth);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-phone-field')),
        '600000001',
      );
      await tester.tap(find.byKey(const Key('send-verification-code-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-verification-code-field')),
        '123456',
      );
      await tester.tap(
        find.byKey(const Key('confirm-verification-code-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('phone-auth-page')), findsNothing);
      expect(find.byKey(const Key('residence-search-result')), findsOneWidget);
      expect(authRepository.confirmedCode, '123456');
    });

    for (final existingAccount in [false, true]) {
      testWidgets(
        existingAccount
            ? 'private invitation keeps the account name instead of the suggested name'
            : 'private invitation prefills the editable new account name',
        (tester) async {
          final authRepository = _FakeAuthRepository(signedIn: false);
          final accountRepository = _FakeAccountOnboardingRepository(
            resolution: AccountResolution(
              phoneNumber: '+212600000001',
              profile: existingAccount
                  ? const UserProfile(
                      firstName: 'مريم',
                      lastName: 'بناني',
                      phoneNumber: '+212600000001',
                    )
                  : null,
              invitations: const [],
            ),
            pendingInvitation: const ResidenceInvitation(
              path: 'residences/residence-yasmine/invitations/+212600000001',
              id: '+212600000001',
              residenceId: 'residence-yasmine',
              residenceName: 'إقامة الياسمين',
              residenceAddress: 'حي المعاريف',
              suggestedFirstName: 'أمينة',
              suggestedLastName: 'المريني',
              apartmentId: 'apartment-12',
              role: 'resident',
            ),
          );
          final setupRepository = _FakeResidenceSetupRepository(
            residence: const ResidenceCodeSummary(
              residenceId: 'residence-yasmine',
              code: '48273165',
              name: 'إقامة الياسمين',
              address: 'حي المعاريف',
              city: '6141010',
              joinRequestsEnabled: true,
              apartments: [
                ResidenceJoinApartment(
                  id: 'apartment-12',
                  number: '12',
                  buildingNameAr: 'العمارة الرئيسية',
                  buildingNameEn: 'Main building',
                  floorNameAr: 'الطابق الأول',
                  floorNameEn: 'First floor',
                ),
                ResidenceJoinApartment(
                  id: 'apartment-13',
                  number: '13',
                  buildingNameAr: 'العمارة الرئيسية',
                  buildingNameEn: 'Main building',
                  floorNameAr: 'الطابق الأول',
                  floorNameEn: 'First floor',
                ),
              ],
            ),
          );

          await _pumpApp(
            tester,
            size: const Size(390, 844),
            initialLocation: AppRoutes.residenceInvitation('48273165'),
            authRepository: authRepository,
            accountRepository: accountRepository,
            residenceSetupRepository: setupRepository,
          );
          await tester.pumpAndSettle();

          await tester.enterText(
            find.byKey(const Key('auth-phone-field')),
            '600000001',
          );
          await tester.tap(
            find.byKey(const Key('send-verification-code-button')),
          );
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const Key('auth-verification-code-field')),
            '123456',
          );
          await tester.tap(
            find.byKey(const Key('confirm-verification-code-button')),
          );
          await tester.pumpAndSettle();

          expect(
            find.byKey(const Key('account-resolution-page')),
            findsNothing,
          );
          if (existingAccount) {
            expect(
              find.byKey(const Key('join-first-name-field')),
              findsNothing,
            );
            expect(find.byKey(const Key('join-last-name-field')), findsNothing);
            expect(find.text('مريم بناني'), findsOneWidget);
            expect(find.text('أمينة'), findsNothing);
          } else {
            expect(
              tester
                  .widget<TextField>(
                    find.descendant(
                      of: find.byKey(const Key('join-first-name-field')),
                      matching: find.byType(TextField),
                    ),
                  )
                  .controller
                  ?.text,
              'أمينة',
            );
            expect(
              tester
                  .widget<TextField>(
                    find.descendant(
                      of: find.byKey(const Key('join-last-name-field')),
                      matching: find.byType(TextField),
                    ),
                  )
                  .controller
                  ?.text,
              'المريني',
            );
          }
          expect(
            tester
                .widget<DropdownButton<String>>(
                  find.descendant(
                    of: find.byKey(const Key('join-apartment-field')),
                    matching: find.byType(DropdownButton<String>),
                  ),
                )
                .value,
            'apartment-12',
          );

          if (!existingAccount) {
            await tester.enterText(
              find.byKey(const Key('join-first-name-field')),
              'سلمى',
            );
          }
          await tester.tap(find.byKey(const Key('join-apartment-field')));
          await tester.pumpAndSettle();
          await tester.tap(
            find.text('الشقة 13 · العمارة الرئيسية · الطابق الأول').last,
          );
          await tester.pumpAndSettle();
          await tester.ensureVisible(
            find.byKey(const Key('join-found-residence-button')),
          );
          await tester.tap(
            find.byKey(const Key('join-found-residence-button')),
          );
          await tester.pumpAndSettle();

          expect(
            accountRepository.acceptedFirstName,
            existingAccount ? null : 'سلمى',
          );
          expect(
            accountRepository.acceptedLastName,
            existingAccount ? null : 'المريني',
          );
          expect(accountRepository.acceptedApartmentId, 'apartment-13');
          expect(setupRepository.requestedResidence, isNull);
          expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
        },
      );
    }
  });

  testWidgets('onboarding creates a residence and enters the compact app', (
    tester,
  ) async {
    final support = _FakeWhatsAppSupportRepository();
    addTearDown(support.dispose);
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      whatsAppSupportRepository: support,
      residenceSetupRepository: _FakeResidenceSetupRepository(
        offerWhatsAppSupport: true,
      ),
      residenceContext: const ResidenceContext(
        residences: [
          UserResidence(
            id: 'created-residence',
            name: 'إقامة الياسمين',
            address: 'حي المعاريف',
            city: '6141010',
            role: 'resident',
            apartmentId: '',
            joinedAtCreation: true,
          ),
        ],
        activeResidenceId: 'created-residence',
      ),
    );

    final prompt = find.text('هل تحتاج إلى مساعدة؟');
    expect(find.byKey(const Key('onboarding-page')), findsOneWidget);
    expect(prompt, findsNothing);
    await _enterResidence(tester);

    expect(prompt, findsOneWidget);
    expect(
      find.textContaining('السماح لفريق دارجار بالتواصل معك عبر واتساب'),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(support.answers, isEmpty);
    expect(find.byKey(const Key('compact-shell')), findsOneWidget);
    expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('الإقامة'));
    await tester.pumpAndSettle();
    final notification = find.text('تم إنشاء إقامتك');
    await tester.ensureVisible(notification);
    expect(notification, findsOneWidget);
    expect(find.text('وافق الرئيس على طلب انضمامك إلى الإقامة'), findsNothing);
  });

  for (final (unanswered, choice) in [
    (true, true),
    (true, false),
    (true, null),
    (false, null),
  ]) {
    testWidgets(
      'WhatsApp prompt after residence creation: $unanswered, $choice',
      (tester) async {
        final repository = _FakeWhatsAppSupportRepository();
        addTearDown(repository.dispose);
        final setupRepository = _FakeResidenceSetupRepository(
          offerWhatsAppSupport: unanswered,
        );
        await _pumpApp(
          tester,
          size: const Size(390, 844),
          initialLocation: AppRoutes.community,
          mockStorageImages: true,
          whatsAppSupportRepository: repository,
          residenceSetupRepository: setupRepository,
          developerAccess: true,
          accountRepository: _FakeAccountOnboardingRepository(
            resolution: const AccountResolution(
              phoneNumber: '+212600000001',
              profile: UserProfile(
                firstName: 'مريم',
                lastName: 'بناني',
                phoneNumber: '+212600000001',
              ),
              invitations: [],
            ),
          ),
        );
        final prompt = find.text('هل تحتاج إلى مساعدة؟');
        expect(prompt, findsNothing);
        await tester.tap(find.byKey(const Key('residence-selector')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('residence-switcher-new-residence')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('create-new-residence-option')));
        await tester.pumpAndSettle();

        expect(prompt, findsNothing);
        expect(find.text('مريم بناني'), findsOneWidget);
        expect(
          find.byKey(const Key('resident-first-name-field')),
          findsNothing,
        );
        expect(find.byKey(const Key('resident-last-name-field')), findsNothing);

        await tester.enterText(
          find.byKey(const Key('residence-name-field')),
          'إقامة الياسمين',
        );
        await tester.enterText(
          find.byKey(const Key('residence-address-field')),
          'حي المعاريف',
        );
        await tester.tap(find.byKey(const Key('residence-city-field')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('city-search-field')),
          'الرباط',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('الرباط').last);
        await tester.pumpAndSettle();
        final submit = find.byKey(const Key('enter-residence-button'));
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        final progress = find.widgetWithText(
          AlertDialog,
          'جارٍ إنشاء الإقامة…',
        );
        expect(progress, findsOneWidget);
        expect(prompt, findsNothing);
        expect(find.byKey(const Key('community-feed-page')), findsNothing);
        await tester.pumpAndSettle();

        expect(progress, findsNothing);
        expect(setupRepository.createdInput?.firstName, 'مريم');
        expect(setupRepository.createdInput?.lastName, 'بناني');

        expect(prompt, unanswered ? findsOneWidget : findsNothing);
        expect(repository.answers, isEmpty);
        if (unanswered) {
          if (choice == null) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(
              find.text(choice ? 'نعم، أرحب بالتواصل' : 'لا، شكرًا'),
            );
          }
          await tester.pumpAndSettle();
        }
        expect(prompt, findsNothing);
        expect(repository.answers, choice == null ? [] : [choice]);
        expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
        if (choice != true) return;

        final router = GoRouter.of(
          tester.element(find.byKey(const Key('community-feed-page'))),
        );
        router.push<void>(AppRoutes.profile).ignore();
        await tester.pumpAndSettle();

        final support = find.byKey(const Key('account-support-link'));
        final privacy = find.byKey(const Key('privacy-policy-link'));
        await tester.scrollUntilVisible(support, 150);
        expect(
          tester.getTopLeft(support).dy,
          lessThan(tester.getTopLeft(privacy).dy),
        );
        expect(
          find.descendant(
            of: support,
            matching: find.byIcon(Icons.chat_bubble_outline_rounded),
          ),
          findsOneWidget,
        );

        final signOut = find.byKey(const Key('sign-out-button'));
        await tester.scrollUntilVisible(signOut, 120);
        expect(
          find.descendant(
            of: find.byKey(const Key('app-activity-card')),
            matching: find.byKey(const Key('app-activity-link')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('delete-account-card')),
            matching: signOut,
          ),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(support, -150);
        await tester.tap(support);
        await tester.pumpAndSettle();
        expect(find.text('واتساب: تواصل معنا'), findsOneWidget);
        expect(find.text('البريد الإلكتروني: راسلنا'), findsOneWidget);

        final toggle = find.byType(SwitchListTile);
        expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
        expect(
          find.text('تم سحب موافقتك على التواصل عبر واتساب.'),
          findsOneWidget,
        );
        expect(find.text('البريد الإلكتروني: راسلنا'), findsOneWidget);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
        expect(repository.writes, [false, true]);
        expect(repository.answers, [true]);
      },
    );
  }

  testWidgets('Arabic onboarding copy and start action follow RTL', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));

    expect(find.text('كل ما يخص إقامتك، في مكان واحد.'), findsOneWidget);
    expect(
      find.text(
        'تابع أخبار إقامتك، واكتشف الخدمات المحلية، واطّلع على الشؤون المالية بكل وضوح وشفافية.',
      ),
      findsOneWidget,
    );

    final button = find.byKey(const Key('start-button'));
    final label = find.descendant(of: button, matching: find.text('ابدأ الآن'));
    final arrow = find.descendant(
      of: button,
      matching: find.byIcon(Icons.arrow_forward_rounded),
    );

    expect(tester.getCenter(arrow).dx, lessThan(tester.getCenter(label).dx));
  });

  testWidgets('Web onboarding extends the existing hero into a landing page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('ar')],
        home: const OnboardingPage(showWebLanding: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('web-landing-header')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('web-landing-header'))).height,
      58,
    );
    expect(find.byType(DarJarBrand), findsNWidgets(2));
    final headerBrand = tester.widget<DarJarBrand>(
      find.descendant(
        of: find.byKey(const Key('web-landing-header')),
        matching: find.byType(DarJarBrand),
      ),
    );
    expect(headerBrand.logoSize, 31);
    expect(headerBrand.fontSize, 16);
    expect(find.text('كل ما يخص إقامتك، في مكان واحد.'), findsOneWidget);
    expect(find.byKey(const Key('landing-learn-more-button')), findsOneWidget);
    expect(find.text('تعرّف أكثر'), findsOneWidget);
    expect(find.byKey(const Key('start-button')), findsNothing);
    expect(find.byKey(const Key('onboarding-intro-items')), findsNothing);
    expect(find.byKey(const Key('landing-darjar-section')), findsOneWidget);
    expect(find.byKey(const Key('landing-finance-section')), findsOneWidget);
    expect(find.byKey(const Key('landing-community-section')), findsOneWidget);
    expect(find.byKey(const Key('landing-services-section')), findsOneWidget);
    expect(find.byKey(const Key('landing-management-section')), findsOneWidget);
    expect(find.byKey(const Key('landing-final-cta')), findsOneWidget);
    expect(find.byKey(const Key('landing-footer')), findsOneWidget);
    expect(find.text('سياسة الخصوصية'), findsOneWidget);
    expect(find.text('حذف الحساب'), findsOneWidget);
    expect(find.textContaining('Raqmain'), findsOneWidget);
    expect(find.text('معاينة من التطبيق'), findsNothing);
    expect(
      find.byKey(const Key('landing-preview-non-interactive')),
      findsNWidgets(5),
    );
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
  });

  testWidgets('native onboarding does not build Web landing sections', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('ar')],
        home: const OnboardingPage(showWebLanding: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('كل ما يخص إقامتك، في مكان واحد.'), findsOneWidget);
    expect(find.byKey(const Key('start-button')), findsOneWidget);
    expect(find.byKey(const Key('web-landing-header')), findsNothing);
    expect(find.byKey(const Key('landing-darjar-section')), findsNothing);
    expect(find.byKey(const Key('landing-footer')), findsNothing);
  });

  for (final (themeMode, size, textScale) in [
    (ThemeMode.light, const Size(390, 844), 1.0),
    (ThemeMode.dark, const Size(320, 568), 2.0),
  ]) {
    testWidgets('Arabic onboarding introduces three features in $themeMode', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('ar')],
          home: const OnboardingPage(showWebLanding: false),
        ),
      );
      await tester.pumpAndSettle();

      final row = find.byKey(const Key('onboarding-intro-items'));
      final start = find.byKey(const Key('start-button'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(row).top,
        greaterThan(tester.getRect(start).bottom),
      );

      var previousX = tester.getRect(row).right;
      for (final (label, icon) in [
        ('أنشئ إقامتك', Icons.apartment_outlined),
        ('انضمّ لإقامتك', Icons.people_outline_rounded),
        ('اعرض خدماتك', Icons.handyman_outlined),
      ]) {
        final caption = find.descendant(of: row, matching: find.text(label));
        final symbol = find.descendant(of: row, matching: find.byIcon(icon));
        final center = tester.getCenter(symbol);
        expect(center.dx, lessThan(previousX));
        expect(center.dx, tester.getCenter(caption).dx);
        expect(center.dy, tester.getRect(row).top + AppSpacing.large);
        previousX = center.dx;

        await tester.tap(caption);
        await tester.pumpAndSettle();
        expect(start, findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Web landing remains scrollable on compact browser widths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('ar')],
        home: const OnboardingPage(showWebLanding: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('web-landing-scroll-view')), findsOneWidget);
    expect(tester.takeException(), isNull);
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.pixels, 0);
    await tester.tap(find.byKey(const Key('landing-learn-more-button')));
    await tester.pumpAndSettle();
    expect(scrollable.position.pixels, greaterThan(0));
    await tester.ensureVisible(find.byKey(const Key('landing-final-cta')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('landing-final-start-button')), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('public-footer-copyright')),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.byKey(const Key('public-footer-copyright'))).dx,
      closeTo(195, 1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact header keeps identity right and actions left', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);

    final brand = find.byKey(const Key('compact-brand'));
    final residence = find.byKey(const Key('compact-residence'));
    final notification = find.byKey(const Key('notifications-button'));
    final profile = find.byKey(const Key('profile-button'));

    expect(tester.getCenter(brand).dx, greaterThan(195));
    expect(tester.getTopRight(residence).dx, greaterThan(195));
    expect(tester.getCenter(notification).dx, lessThan(195));
    expect(tester.getCenter(profile).dx, lessThan(195));

    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    final notificationButton = tester.widget<IconButton>(notification);
    expect(appBar.toolbarHeight, 58);
    expect(appBar.leadingWidth, 238);
    expect(notificationButton.iconSize, 21);
    final badgePosition = tester.widget<PositionedDirectional>(
      find.byKey(const Key('notifications-unread-badge-position')),
    );
    expect(badgePosition.top, -4);
    expect(badgePosition.end, -5);
    final bell = find.descendant(
      of: notification,
      matching: find.byIcon(Icons.notifications_none_rounded),
    );
    final badge = find.byKey(const Key('notifications-unread-badge'));
    expect(tester.getCenter(badge).dx, lessThan(tester.getCenter(bell).dx));
    expect(tester.getCenter(badge).dy, lessThan(tester.getCenter(bell).dy));
    final brandImage = tester.widget<Image>(brand);
    expect(
      (brandImage.image as AssetImage).assetName,
      'assets/images/branding/darjar-logo-header-compact.png',
    );
    expect(brandImage.fit, BoxFit.contain);
    expect(
      find.descendant(
        of: brand,
        matching: find.byIcon(Icons.apartment_rounded),
      ),
      findsNothing,
    );

    await tester.tap(notification);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notifications-sheet')), findsOneWidget);
    expect(find.text('منشور جديد'), findsOneWidget);
    expect(find.text('أضاف محمد ع. منشورًا جديدًا.'), findsOneWidget);
    expect(find.textContaining('محمد العلوي'), findsNothing);
    expect(find.text('تأخر الأداء'), findsOneWidget);
    expect(find.text('تحديث الميزانية'), findsOneWidget);
    final unreadNotification = find.byKey(
      const ValueKey('notification-mock-post-created'),
    );
    final unreadTile = tester.widget<ListTile>(
      find.descendant(of: unreadNotification, matching: find.byType(ListTile)),
    );
    expect(unreadTile.tileColor, AppColors.surface);
    final unreadDot = find.byKey(
      const ValueKey('notification-unread-mock-post-created'),
    );
    expect(unreadDot, findsOneWidget);
    final unreadAvatar = find.descendant(
      of: unreadNotification,
      matching: find.byType(CircleAvatar),
    );
    expect(
      tester.getCenter(unreadDot).dx,
      greaterThan(tester.getCenter(unreadAvatar).dx),
    );

    final filter = find.byKey(const ValueKey('community-filter-all'));
    final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    expect(tester.getTopLeft(filter).dy - appBarBottom, 12);
  });

  for (final width in [390.0, 1000.0, 1440.0]) {
    testWidgets('feed header refreshes after appearance changes at $width', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'app_theme_mode': 'light'});
      addTearDown(() => AppColors.configure(ThemeMode.system));
      await _pumpApp(
        tester,
        size: Size(width, 900),
        initialLocation: AppRoutes.community,
        mockStorageImages: true,
      );

      void expectHeaderColor(Color expected) {
        final header = find
            .ancestor(
              of: find.byKey(const Key('community-filter-list')),
              matching: find.byType(Container),
            )
            .first;
        expect(tester.widget<Container>(header).color, expected);
      }

      expectHeaderColor(AppTheme.light.scaffoldBackgroundColor);
      for (final mode in [ThemeMode.dark, ThemeMode.light]) {
        await tester.tap(find.byKey(const Key('profile-button')));
        await tester.pumpAndSettle();
        final selector = find.byKey(const Key('theme-mode-selector'));
        await tester.ensureVisible(selector);
        await tester.tap(selector);
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(mode == ThemeMode.dark ? 'داكن' : 'فاتح').last,
        );
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
        expectHeaderColor(
          (mode == ThemeMode.dark ? AppTheme.dark : AppTheme.light)
              .scaffoldBackgroundColor,
        );
      }
    });
  }

  testWidgets('header brand navigates back to the community', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);

    await tester.tap(find.text('الخدمات'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('directory-page')), findsOneWidget);

    await tester.tap(find.byKey(const Key('brand-home-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
    expect(
      tester
          .widget<MouseRegion>(find.byKey(const Key('brand-home-pointer')))
          .cursor,
      SystemMouseCursors.click,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('brand-home-button')),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
  });

  testWidgets('payment notification shows the total and opens dues', (
    tester,
  ) async {
    final repository = MockNotificationsRepository(
      seed: [
        DarJarNotification(
          id: 'payment-recorded-group',
          residenceId: '*',
          recipientUserId: '*',
          type: DarJarNotificationType.paymentRecorded,
          occurredAt: DateTime(2026, 8, 2),
          targetId: 'group',
          amount: 900,
        ),
      ],
    );
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      notificationsRepository: repository,
    );
    await _enterResidence(tester);
    await tester.tap(find.byKey(const Key('notifications-button')));
    await tester.pumpAndSettle();

    final payment = find.text('تم تسجيل دفعة بقيمة 900 درهم.');
    expect(payment, findsOneWidget);
    await tester.tap(payment);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dues-page')), findsOneWidget);
  });

  testWidgets('notifications sheet shows only the five newest items', (
    tester,
  ) async {
    final now = DateTime(2026, 7, 30, 12);
    final notificationsRepository = MockNotificationsRepository(
      seed: [
        for (var index = 0; index < 7; index++)
          DarJarNotification(
            id: 'preview-$index',
            residenceId: '*',
            recipientUserId: '*',
            type: DarJarNotificationType.postCreated,
            occurredAt: now.subtract(Duration(minutes: index)),
            targetId: 'post-$index',
            actorName: 'أشرف راس',
          ),
      ],
    );
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      notificationsRepository: notificationsRepository,
    );
    await _enterResidence(tester);

    final badge = find.descendant(
      of: find.byKey(const Key('notifications-unread-badge')),
      matching: find.text('7'),
    );
    expect(badge, findsOneWidget);

    await tester.tap(find.byKey(const Key('notifications-button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('apartment-not-assigned-notification')),
      findsOneWidget,
    );

    for (var index = 0; index < 5; index++) {
      expect(
        find.byKey(ValueKey('notification-preview-$index')),
        findsOneWidget,
      );
    }
    for (var index = 5; index < 7; index++) {
      expect(find.byKey(ValueKey('notification-preview-$index')), findsNothing);
    }
  });

  testWidgets(
    'notification times respect calendar days and real elapsed time',
    (tester) async {
      final now = DateTime(2026, 8, 2, 12);
      final notificationsRepository = MockNotificationsRepository(
        seed: [
          DarJarNotification(
            id: 'today-five-hours',
            residenceId: '*',
            recipientUserId: '*',
            type: DarJarNotificationType.postCreated,
            occurredAt: DateTime(2026, 8, 2, 7),
            targetId: 'today-post',
            actorName: 'أشرف راس',
          ),
          DarJarNotification(
            id: 'yesterday-two-hours',
            residenceId: '*',
            recipientUserId: '*',
            type: DarJarNotificationType.budgetChanged,
            occurredAt: DateTime(2026, 8, 1, 23, 30),
            targetId: '',
            readAt: now,
          ),
        ],
      );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        notificationsRepository: notificationsRepository,
        notificationNow: now,
      );
      await _enterResidence(tester);

      await tester.tap(find.byKey(const Key('notifications-button')));
      await tester.pumpAndSettle();

      expect(find.text('منذ 5 س'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('notification-yesterday-two-hours')),
          matching: find.text('أمس'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('notification-unread-today-five-hours')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('notification-unread-yesterday-two-hours')),
        findsNothing,
      );
      final readNotification = find.byKey(
        const ValueKey('notification-yesterday-two-hours'),
      );
      expect(
        tester
            .widget<ListTile>(
              find.descendant(
                of: readNotification,
                matching: find.byType(ListTile),
              ),
            )
            .tileColor,
        AppColors.surface,
      );
    },
  );

  testWidgets('resident sees feedback for an unknown residence code', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));

    await tester.ensureVisible(find.byKey(const Key('start-button')));
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pumpAndSettle();
    expect(find.text('الانضمام إلى إقامتي'), findsOneWidget);
    expect(find.text('إنشاء إقامة جديدة'), findsOneWidget);

    await tester.tap(find.byKey(const Key('join-my-residence-option')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('join-residence-form')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('join-residence-code-field')),
      '48273165',
    );
    await tester.ensureVisible(
      find.byKey(const Key('search-residence-button')),
    );
    await tester.tap(find.byKey(const Key('search-residence-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('residence-not-found')), findsOneWidget);
    expect(find.text('لم نعثر على إقامة بهذا الرمز'), findsOneWidget);
    expect(
      find.text('تحقّق من الرمز مع الشخص الذي أرسله إليك ثم حاول مجدداً.'),
      findsOneWidget,
    );
  });

  testWidgets('medium and expanded shells remain available', (tester) async {
    await _pumpApp(tester, size: const Size(800, 1000));
    await _enterResidence(tester);
    expect(
      tester.widget<Title>(find.byKey(const Key('app-browser-title'))).title,
      'دارجار - كل ما يهمّ إقامتك في مكان واحد',
    );
    expect(find.byKey(const Key('medium-shell')), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);
    final residenceSelectorInkWell = tester.widget<InkWell>(
      find.descendant(
        of: find.byKey(const Key('residence-selector')),
        matching: find.byType(InkWell),
      ),
    );
    expect(residenceSelectorInkWell.hoverColor, Colors.transparent);
    expect(residenceSelectorInkWell.mouseCursor, SystemMouseCursors.click);
    expect(
      find.descendant(
        of: find.byKey(const Key('residence-selector')),
        matching: find.byIcon(Icons.keyboard_arrow_down_rounded),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('residence-selector')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-switcher-sheet')), findsOneWidget);
    final switcher = tester.widget<DecoratedBox>(
      find.byKey(const Key('residence-switcher-sheet')),
    );
    expect((switcher.decoration as BoxDecoration).color, AppColors.surface);
    expect(find.byType(PopupMenuItem<String>), findsNothing);
    expect(find.text('إقامة الاختبار'), findsWidgets);
    expect(find.textContaining('الدار البيضاء'), findsOneWidget);
    expect(find.textContaining('casablanca'), findsNothing);
    await tester.tap(find.text('إقامة الاختبار').last);
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('expanded-shell')), findsOneWidget);
    expect(find.text('إقامة الاختبار'), findsWidgets);
  });

  testWidgets('new residence stays below the scrollable residence options', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      initialLocation: AppRoutes.community,
      residenceContext: ResidenceContext(
        residences: [
          for (var index = 1; index <= 4; index++)
            UserResidence(
              id: 'residence-$index',
              name: 'إقامة $index',
              address: 'شارع الاختبار',
              city: '6141010',
              role: 'resident',
              apartmentId: 'apartment-$index',
            ),
        ],
        activeResidenceId: 'residence-1',
        invitations: const [],
      ),
    );
    final selector = find.byKey(const Key('residence-selector'));
    await tester.tap(selector);
    await tester.pumpAndSettle();

    final sheet = find.byKey(const Key('residence-switcher-sheet'));
    final list = find.byKey(const Key('residence-switcher-list'));
    final firstResidence = find.byKey(
      const Key('residence-switcher-option-residence-1'),
    );
    final secondResidence = find.byKey(
      const Key('residence-switcher-option-residence-2'),
    );
    final thirdResidence = find.byKey(
      const Key('residence-switcher-option-residence-3'),
    );
    final fourthResidence = find.byKey(
      const Key('residence-switcher-option-residence-4'),
    );
    final newResidence = find.byKey(
      const Key('residence-switcher-new-residence'),
    );
    expect(find.text('إضافة فضاء جديد'), findsOneWidget);
    expect(
      find.text('إنشاء إقامة أو الانضمام إليها أو إضافة خدماتك.'),
      findsOneWidget,
    );
    expect(find.text('الحالية'), findsNothing);
    expect(
      find.descendant(
        of: firstResidence,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );
    expect(tester.getSize(firstResidence).height, lessThanOrEqualTo(72));
    expect(
      tester.getRect(secondResidence).top -
          tester.getRect(firstResidence).bottom,
      AppSpacing.xSmall,
    );
    final listRect = tester.getRect(list);
    final thirdResidenceRect = tester.getRect(thirdResidence);
    final fourthResidenceRect = tester.getRect(fourthResidence);
    expect(listRect.top - tester.getRect(sheet).top, AppSpacing.xLarge);
    expect(find.byKey(const Key('close-residence-switcher')), findsNothing);
    expect(
      fourthResidenceRect.top - thirdResidenceRect.bottom,
      AppSpacing.xSmall,
    );
    expect(
      listRect.bottom - fourthResidenceRect.top,
      closeTo(fourthResidenceRect.height / 2, 0.01),
    );
    expect(
      fourthResidence.hitTestable(at: const Alignment(0, -0.5)),
      findsOneWidget,
    );
    expect(
      fourthResidence.hitTestable(at: const Alignment(0, 0.5)),
      findsNothing,
    );
    final footerPosition = tester.getTopLeft(newResidence);

    await tester.drag(list, const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(fourthResidence.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(newResidence), footerPosition);

    await tester.tap(newResidence);
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(find.byKey(const Key('join-my-residence-option')), findsOneWidget);
    expect(
      find.byKey(const Key('create-new-residence-option')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('residence-setup-back-button')));
    await tester.pumpAndSettle();
    expect(selector, findsOneWidget);
    expect(find.text('إقامة 1'), findsOneWidget);

    await tester.tap(selector);
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
  });

  testWidgets(
    'resident switches residences and invitations stay outside notifications',
    (tester) async {
      const invitation = ResidenceInvitation(
        path: 'residences/nakheel/invitations/invitation-3',
        id: 'invitation-3',
        residenceId: 'nakheel',
        residenceName: 'إقامة النخيل',
        residenceAddress: 'حي الرياض، الرباط',
        suggestedFirstName: 'أمينة',
        suggestedLastName: 'المريني',
        apartmentId: 'apartment-8',
        role: 'resident',
      );
      const residenceContext = ResidenceContext(
        residences: [
          UserResidence(
            id: 'yasmine',
            name: 'إقامة الياسمين الحقيقية',
            address: 'المعاريف، الدار البيضاء',
            city: '6141010',
            role: 'resident',
            apartmentId: 'apartment-12',
          ),
          UserResidence(
            id: 'andalous',
            name: 'إقامة الأندلس',
            address: 'أكدال، الرباط',
            city: '4421010',
            role: 'owner',
            apartmentId: 'apartment-5',
          ),
        ],
        activeResidenceId: 'yasmine',
        invitations: [invitation],
      );
      final switchBarrier = Completer<void>();
      final contextRepository = _FakeResidenceContextRepository(
        setActiveResidenceBarrier: switchBarrier,
      );
      final accountRepository = _FakeAccountOnboardingRepository(
        resolution: const AccountResolution(
          phoneNumber: '+212600000001',
          profile: UserProfile(
            firstName: 'أمينة',
            lastName: 'المريني',
            phoneNumber: '+212600000001',
            activeResidenceId: 'yasmine',
          ),
          invitations: [invitation],
        ),
      );
      await _pumpApp(
        tester,
        size: const Size(1280, 900),
        accountRepository: accountRepository,
        residenceContextRepository: contextRepository,
        residenceContext: residenceContext,
      );
      await tester.tap(find.byKey(const Key('start-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('expanded-shell')), findsOneWidget);

      expect(find.text('إقامة الياسمين الحقيقية'), findsOneWidget);
      await tester.tap(find.byKey(const Key('residence-selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إقامة الأندلس'));

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(
        find.byKey(const Key('residence-switching-overlay')),
        findsOneWidget,
      );
      expect(find.text('جارٍ تغيير الإقامة…'), findsOneWidget);
      expect(contextRepository.selectedResidenceId, isNull);

      switchBarrier.complete();
      await tester.pumpAndSettle();
      expect(contextRepository.selectedResidenceId, 'andalous');
      expect(
        find.byKey(const Key('residence-switching-overlay')),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('notifications-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('in-app-invitation-invitation-3')),
        findsNothing,
      );
      expect(find.text('منشور جديد'), findsOneWidget);
    },
  );

  testWidgets('residence loading exposes the Firestore error details', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      accountRepository: _FakeAccountOnboardingRepository(
        resolution: const AccountResolution(
          phoneNumber: '+212600000001',
          profile: UserProfile(
            firstName: 'أمينة',
            lastName: 'المريني',
            phoneNumber: '+212600000001',
          ),
          invitations: [],
        ),
      ),
      residenceContextError: const ResidenceContextFailure(
        'failed-precondition',
        'The query requires a collection group index.',
      ),
    );

    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('residence-context-error-details')),
      findsOneWidget,
    );
    expect(find.textContaining('failed-precondition'), findsOneWidget);
    expect(find.textContaining('collection group index'), findsOneWidget);
  });

  testWidgets('resident can create a community post', (tester) async {
    final communityRepository = MockCommunityRepository()
      ..createBarrier = Completer<void>();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      communityRepository: communityRepository,
    );
    await _enterResidence(tester);

    await tester.tap(find.byKey(const Key('create-post-fab')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('create-post-page')), findsOneWidget);
    expect(find.byType(BackButtonIcon), findsOneWidget);
    expect(find.byKey(const Key('compact-brand')), findsOneWidget);
    expect(find.byKey(const Key('subpage-back-button')), findsOneWidget);
    expect(find.byKey(const Key('subpage-title')), findsOneWidget);
    expect(find.byKey(const Key('title-only-subpage-header')), findsOneWidget);
    expect(find.textContaining('سيظهر هذا المنشور'), findsNothing);
    expect(find.byType(ChoiceChip), findsNWidgets(3));
    for (final kind in CommunityPostKind.values) {
      expect(
        find.byKey(ValueKey('post-type-${kind.name}')),
        [
              CommunityPostKind.general,
              CommunityPostKind.poll,
              CommunityPostKind.event,
            ].contains(kind)
            ? findsOneWidget
            : findsNothing,
      );
    }
    expect(find.text('منشور'), findsNWidgets(2));
    expect(find.text('منشور عام'), findsNothing);

    await tester.tap(find.byKey(const Key('post-type-poll')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('poll-option-field-0')), findsOneWidget);
    expect(find.byKey(const Key('poll-option-field-1')), findsOneWidget);
    expect(find.byKey(const Key('event-date-field')), findsNothing);

    await tester.tap(find.byKey(const Key('post-type-event')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('event-date-field')), findsOneWidget);
    expect(find.byKey(const Key('event-location-field')), findsOneWidget);
    expect(find.byKey(const Key('poll-option-field-0')), findsNothing);

    await tester.tap(find.byKey(const Key('post-type-general')));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(find.byKey(const Key('post-content-field')), findsOneWidget);
    expect(fields, findsOneWidget);
    await tester.enterText(fields.at(0), 'لقاء الجيران');
    await tester.ensureVisible(find.byKey(const Key('publish-post-button')));
    await tester.tap(find.byKey(const Key('publish-post-button')));
    await tester.pump();
    expect(find.text('جارٍ نشر المنشور ورفع الصور…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    communityRepository.createBarrier!.complete();
    await tester.pumpAndSettle();

    expect(find.text('لقاء الجيران'), findsOneWidget);
    final shortContent = tester.widget<Text>(find.text('لقاء الجيران'));
    expect(shortContent.style?.fontSize, 15);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('لقاء الجيران'),
          matching: find.byType(DarJarCard),
        ),
        matching: find.text('عرض المزيد'),
      ),
      findsNothing,
    );
  });

  testWidgets('long community content keeps the same font and opens in full', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -10000));
    await tester.pumpAndSettle();

    final longContent = tester.widget<Text>(
      find.byKey(const ValueKey('post-content-$communityWelcomePostId')),
    );
    expect(longContent.data, communityWelcomePost.content);
    expect(longContent.style?.fontSize, 15);
    expect(longContent.maxLines, 5);

    final showMore = find.byKey(
      const ValueKey('post-show-more-$communityWelcomePostId'),
    );
    expect(showMore, findsOneWidget);
    expect(
      find.descendant(of: showMore, matching: find.text('عرض المزيد')),
      findsOneWidget,
    );
    await tester.ensureVisible(showMore);
    await tester.tap(showMore);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('community-post-detail-page')), findsOneWidget);
    final expandedContent = tester.widget<Text>(
      find.byKey(const ValueKey('post-content-$communityWelcomePostId')),
    );
    expect(expandedContent.data, communityWelcomePost.content);
    expect(expandedContent.style, longContent.style);
    expect(expandedContent.maxLines, isNull);
    expect(showMore, findsNothing);
  });

  testWidgets('selecting a community filter always returns to the beginning', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);
    final scrollView = find.byType(CustomScrollView);
    final controller = tester.widget<CustomScrollView>(scrollView).controller!;

    for (final filter in [
      'saved',
      'posts',
      'updates',
      'polls',
      'events',
      'all',
    ]) {
      controller.jumpTo(0);
      await tester.pumpAndSettle();
      final horizontal = find.descendant(
        of: find.byKey(const Key('community-filter-list')),
        matching: find.byType(Scrollable),
      );
      tester.state<ScrollableState>(horizontal).position.jumpTo(0);
      await tester.pumpAndSettle();
      final all = find.byKey(const Key('community-filter-all'));
      await tester.ensureVisible(all);
      await tester.pumpAndSettle();
      await tester.tap(all);
      await tester.pumpAndSettle();
      final target = find.byKey(ValueKey('community-filter-$filter'));
      // Reveal the horizontal chip before scrolling the vertical feed.
      await tester.scrollUntilVisible(target, 100, scrollable: horizontal);
      await tester.pumpAndSettle();
      controller.jumpTo(400);
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      await tester.tap(target);
      await tester.pump();
      expect(controller.offset, 0, reason: filter);
      await tester.pumpAndSettle();
      expect(controller.offset, 0, reason: filter);
      expect(
        find.byKey(const Key('community-composer')).hitTestable(),
        findsOneWidget,
      );
    }
  });

  testWidgets(
    'community filters separate post kinds, updates, and saved posts',
    (tester) async {
      final repository = MockCommunityRepository();
      await _pumpApp(
        tester,
        size: const Size(1280, 900),
        communityRepository: repository,
      );
      await _enterResidence(tester);

      const filters = ['all', 'saved', 'posts', 'updates', 'polls', 'events'];
      final filterList = find.byKey(const Key('community-filter-list'));
      final filterKeys = tester
          .widgetList(
            find.descendant(
              of: filterList,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget.key is ValueKey<String> &&
                    (widget.key! as ValueKey<String>).value.startsWith(
                      'community-filter-',
                    ),
              ),
            ),
          )
          .map((widget) => (widget.key! as ValueKey<String>).value);
      expect(filterKeys, [
        for (final filter in filters) 'community-filter-$filter',
      ]);
      for (final label in [
        'الكل',
        'المحفوظة',
        'المنشورات',
        'التحديثات',
        'الاستطلاعات',
        'المناسبات',
      ]) {
        expect(
          find.descendant(of: filterList, matching: find.text(label)),
          findsOneWidget,
        );
      }
      expect(find.byKey(const Key('community-filter-finance')), findsNothing);
      expect(
        find.byKey(const Key('community-filter-announcements')),
        findsNothing,
      );

      Future<void> selectFilter(String filter) async {
        await tester.tap(find.byKey(ValueKey('community-filter-$filter')));
        await tester.pumpAndSettle();
      }

      void expectPostKinds(bool Function(CommunityPost post) matches) {
        for (final post in [...repository.getPosts(), communityWelcomePost]) {
          expect(
            find.byKey(ValueKey('community-post-${post.id}')),
            matches(post) ? findsOneWidget : findsNothing,
            reason: post.id,
          );
        }
      }

      await selectFilter('posts');
      expectPostKinds(
        (post) =>
            post.kind != CommunityPostKind.poll &&
            post.kind != CommunityPostKind.event,
      );
      expect(find.byType(ResidenceActivityCard), findsNothing);

      await selectFilter('polls');
      expectPostKinds((post) => post.kind == CommunityPostKind.poll);
      expect(find.byType(ResidenceActivityCard), findsNothing);

      await selectFilter('events');
      expectPostKinds((post) => post.kind == CommunityPostKind.event);
      expect(find.byType(ResidenceActivityCard), findsNothing);

      await selectFilter('updates');
      expectPostKinds((post) => false);
      expect(find.byType(ResidenceActivityCard), findsWidgets);
      for (final id in ['activity-cleaning-expense', 'activity-new-poll']) {
        expect(find.byKey(ValueKey('feed-activity-$id')), findsOneWidget);
      }

      await selectFilter('saved');
      expectPostKinds((post) => post.isSaved);
      expect(find.byType(ResidenceActivityCard), findsNothing);

      // Save a poll using the existing action, then remove it from Saved.
      await selectFilter('polls');
      final savePoll = find.byKey(const ValueKey('save-poll-garden'));
      await tester.ensureVisible(savePoll);
      await tester.pumpAndSettle();
      await tester.tap(savePoll);
      await tester.pumpAndSettle();
      expect(repository.getPost('poll-garden')!.isSaved, isTrue);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 10000));
      await tester.pumpAndSettle();
      await selectFilter('saved');
      expectPostKinds((post) => post.isSaved);
      await tester.ensureVisible(savePoll);
      await tester.pumpAndSettle();
      await tester.tap(savePoll);
      await tester.pumpAndSettle();
      expect(repository.getPost('poll-garden')!.isSaved, isFalse);
      expect(
        find.byKey(const ValueKey('community-post-poll-garden')),
        findsNothing,
      );
      expectPostKinds((post) => post.isSaved);
    },
  );

  testWidgets('community filters posts and opens details with local comments', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(1280, 900));
    await _enterResidence(tester);

    expect(find.text('مجتمعك، صوتك، تفاعلك'), findsNothing);
    expect(
      find.byKey(const ValueKey('community-post-darjar-welcome')),
      findsOneWidget,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -10000));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('community-post-darjar-welcome')),
      findsOneWidget,
    );
    expect(find.textContaining('أهلاً بك في إقامتك الرقمية'), findsOneWidget);
    expect(find.byKey(const Key('darjar-post-avatar')), findsOneWidget);
    final welcomePost = find.byKey(
      const ValueKey('community-post-darjar-welcome'),
    );
    expect(
      find.byKey(const ValueKey('post-author-role-darjar-welcome')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: welcomePost,
        matching: find.byIcon(Icons.verified_rounded),
      ),
      findsOneWidget,
    );
    expect(find.text('فريق دارجار · مرحباً بك'), findsOneWidget);
    final presidentPost = find.byKey(
      const ValueKey('community-post-announcement-elevator'),
    );
    expect(
      find.descendant(
        of: find.byKey(
          const ValueKey('post-author-role-announcement-elevator'),
        ),
        matching: find.text('رئيس'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: presidentPost,
        matching: find.byIcon(Icons.verified_rounded),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: presidentPost,
        matching: find.byIcon(Icons.thumb_up_outlined),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: presidentPost,
        matching: find.byIcon(Icons.favorite_border_rounded),
      ),
      findsNothing,
    );
    expect(find.textContaining('الموجز: تابع نشاط الإقامة'), findsOneWidget);
    expect(
      find.textContaining('الخدمات: اعثر على مقدمي الخدمات'),
      findsOneWidget,
    );
    expect(find.textContaining('الإقامة: تابع اشتراكاتك'), findsOneWidget);
    final welcomeImage = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const ValueKey('post-images-darjar-welcome')),
        matching: find.byType(Image),
      ),
    );
    expect(
      (welcomeImage.image as AssetImage).assetName,
      'assets/images/branding/darjar-logo.png',
    );
    expect(
      tester
          .getTopLeft(
            find.byKey(const ValueKey('community-post-darjar-welcome')),
          )
          .dy,
      greaterThan(
        tester
            .getTopLeft(
              find.byKey(const ValueKey('community-post-general-books')),
            )
            .dy,
      ),
    );
    expect(
      tester
          .getTopLeft(
            find.byKey(const ValueKey('community-post-darjar-welcome')),
          )
          .dy,
      greaterThan(
        tester
            .getTopLeft(
              find.byKey(const ValueKey('feed-activity-activity-new-poll')),
            )
            .dy,
      ),
    );
    expect(
      find.byKey(const ValueKey('post-images-announcement-elevator')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('post-images-alert-water')), findsNothing);

    final announcementImages = find.byKey(
      const ValueKey('post-images-announcement-elevator'),
    );
    await tester.ensureVisible(announcementImages);
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(of: announcementImages, matching: find.byType(InkWell))
          .first,
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(
        const ValueKey(
          'post-image-dialog-assets/images/community/elevator-maintenance.jpg',
        ),
      ),
      findsOneWidget,
    );
    final closeImageButton = tester.widget<IconButton>(
      find.byKey(const Key('close-post-image-dialog')),
    );
    expect(
      closeImageButton.style?.backgroundColor?.resolve({}),
      AppColors.surface,
    );
    expect(closeImageButton.style?.foregroundColor?.resolve({}), AppColors.ink);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('close-post-image-dialog')), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 10000));
    await tester.pumpAndSettle();

    for (final filter in [
      'all',
      'saved',
      'posts',
      'updates',
      'polls',
      'events',
    ]) {
      expect(find.byKey(ValueKey('community-filter-$filter')), findsOneWidget);
    }

    expect(
      find.byKey(const ValueKey('feed-activity-activity-cleaning-expense')),
      findsOneWidget,
    );
    expect(find.text('تمت إضافة مصروف للتنظيف بقيمة 450 د'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(
          const ValueKey('feed-activity-activity-cleaning-expense'),
        ),
        matching: find.byIcon(Icons.chevron_right_rounded),
      ),
      findsOneWidget,
    );

    final updatesFilter = find.byKey(const Key('community-filter-updates'));
    await tester.tap(updatesFilter);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('feed-activity-activity-cleaning-expense')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('community-post-announcement-elevator')),
      findsNothing,
    );

    final activityLike = find.byKey(
      const ValueKey('activity-like-activity-cleaning-expense'),
    );
    expect(
      find.descendant(of: activityLike, matching: find.text('3')),
      findsOneWidget,
    );
    await tester.tap(activityLike);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: activityLike, matching: find.text('4')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('community-filter-updates')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('community-post-announcement-elevator')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('community-post-question-plumber')),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('community-filter-posts')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('community-post-announcement-elevator')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('community-post-question-plumber')),
      findsOneWidget,
    );

    final announcement = find.byKey(
      const ValueKey('community-post-announcement-elevator'),
    );
    await Scrollable.ensureVisible(
      tester.element(announcement),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(announcement);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('community-post-detail-page')), findsOneWidget);
    expect(find.byKey(const Key('subpage-title')), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('subpage-back-button'))).height,
      40,
    );

    await tester.enterText(
      find.byKey(const Key('comment-field')),
      'شكراً على التوضيح',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('submit-comment-button')));
    await tester.tap(find.byKey(const Key('submit-comment-button')));
    await tester.pumpAndSettle();
    expect(find.text('شكراً على التوضيح'), findsOneWidget);
    final submittedCommentFinder = find.ancestor(
      of: find.text('شكراً على التوضيح'),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'community-comment-',
            ),
      ),
    );
    final submittedComment = tester.widget<Container>(submittedCommentFinder);
    expect(
      (submittedComment.decoration as BoxDecoration).color,
      AppColors.surface,
    );
  });

  testWidgets('expense feed activity opens residence finances', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);

    final expenseActivity = find.byKey(
      const ValueKey('feed-activity-activity-cleaning-expense'),
    );
    await tester.ensureVisible(expenseActivity);
    await tester.pumpAndSettle();
    await tester.tap(expenseActivity);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('residence-finances-page')), findsOneWidget);
  });

  testWidgets('payment feed activity opens residence finances', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);

    final paymentActivity = find.byKey(
      const ValueKey('feed-activity-activity-august-due'),
    );
    await tester.ensureVisible(paymentActivity);
    await tester.pumpAndSettle();
    await tester.tap(paymentActivity);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('residence-finances-page')), findsOneWidget);
  });

  for (final role in ['president', 'delegate', 'resident']) {
    testWidgets('$role long press activity deletion permissions', (
      tester,
    ) async {
      final allowed = role != 'resident';
      await _pumpApp(
        tester,
        size: const Size(1280, 900),
        residenceContext: ResidenceContext(
          residences: [
            UserResidence(
              id: 'test-residence',
              name: 'إقامة الاختبار',
              address: 'شارع الاختبار',
              city: '6141010',
              role: role == 'president' ? 'president' : 'resident',
              apartmentId: '',
              hasPresidentPermissions: role == 'delegate',
            ),
          ],
          activeResidenceId: 'test-residence',
        ),
      );
      await _enterResidence(tester);
      final activity = find.byKey(
        const ValueKey('feed-activity-activity-cleaning-expense'),
      );
      await tester.ensureVisible(activity);
      await tester.pumpAndSettle();
      await tester.longPress(activity);
      await tester.pumpAndSettle();
      if (!allowed) {
        expect(find.byType(AlertDialog), findsNothing);
        expect(
          find.byKey(const Key('residence-finances-page')),
          findsOneWidget,
        );
        return;
      }
      expect(find.text('حذف الحدث؟'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'إلغاء'));
      await tester.pumpAndSettle();
      expect(activity, findsOneWidget);
      await tester.longPress(activity);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'حذف'));
      await tester.pumpAndSettle();
      expect(activity, findsNothing);
    });
  }

  testWidgets('author can archive their community post', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 900));
    await _enterResidence(tester);

    expect(find.text('شقة 12 · اليوم'), findsOneWidget);
    final roleBadge = find.byKey(
      const ValueKey('post-author-role-question-plumber'),
    );
    expect(roleBadge, findsNothing);

    final menu = find.byKey(const ValueKey('post-menu-question-plumber'));
    final popupMenu = tester.widget<PopupMenuButton<String>>(menu);
    expect(popupMenu.color, AppColors.surface);
    expect(popupMenu.surfaceTintColor, Colors.transparent);
    expect(
      (popupMenu.shape as RoundedRectangleBorder).side.color,
      AppColors.outline,
    );
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف المنشور'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    await tester.tap(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(FilledButton, 'حذف'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('community-post-question-plumber')),
      findsNothing,
    );
  });

  testWidgets('resident reports a post from its menu', (tester) async {
    final community = MockCommunityRepository();
    await _pumpApp(
      tester,
      size: const Size(1280, 900),
      communityRepository: community,
      residenceContext: const ResidenceContext(
        residences: [
          UserResidence(
            id: 'test-residence',
            name: 'إقامة الاختبار',
            address: 'شارع الاختبار',
            city: '6141010',
            role: 'resident',
            apartmentId: '',
          ),
        ],
        activeResidenceId: 'test-residence',
      ),
    );
    await _enterResidence(tester);

    final menu = find.byKey(const ValueKey('post-menu-announcement-elevator'));
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text('حذف المنشور'), findsNothing);
    await tester.tap(find.text('الإبلاغ عن المنشور'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('send-post-report')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('send-post-report')))
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const ValueKey('report-reason-spam')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('send-post-report')));
    await tester.pumpAndSettle();

    expect(
      community.reports['test-residence/announcement-elevator/test-user'],
      CommunityReportReason.spam,
    );
    expect(find.text('تم إرسال البلاغ.'), findsOneWidget);
  });

  testWidgets('president can archive another resident community post', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(1280, 900));
    await _enterResidence(tester);

    final menu = find.byKey(const ValueKey('post-menu-announcement-elevator'));
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف المنشور'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حذف'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('community-post-announcement-elevator')),
      findsNothing,
    );
  });

  testWidgets(
    'delegated president permissions expose archive for other posts',
    (tester) async {
      await _pumpApp(
        tester,
        size: const Size(1280, 900),
        residenceContext: const ResidenceContext(
          residences: [
            UserResidence(
              id: 'test-residence',
              name: 'إقامة الاختبار',
              address: 'شارع الاختبار',
              city: '6141010',
              role: 'resident',
              apartmentId: '',
              hasPresidentPermissions: true,
            ),
          ],
          activeResidenceId: 'test-residence',
        ),
      );
      await _enterResidence(tester);

      expect(
        find.byKey(const ValueKey('post-menu-announcement-elevator')),
        findsOneWidget,
      );
    },
  );

  testWidgets('resident can browse a service profile and recommend it', (
    tester,
  ) async {
    String? calledPhone;
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      servicePhoneLauncher: (phone) async {
        calledPhone = phone;
        return true;
      },
    );
    await _enterResidence(tester);

    await tester.tap(find.text('الخدمات'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('directory-page')), findsOneWidget);

    expect(find.byKey(const Key('add-service-fab')), findsOneWidget);
    expect(find.text('الصيانة'), findsOneWidget);
    expect(
      find.textContaining('ستظهر هنا الخدمات الأكثر توصية'),
      findsOneWidget,
    );
    expect(find.text('عرض الكل'), findsNothing);

    final service = find.byKey(
      const ValueKey('directory-entry-mohamed-electrician'),
    );
    await tester.ensureVisible(service);
    await tester.tap(service);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('directory-profile-page')), findsOneWidget);
    expect(find.text('محمد الكهربائي'), findsOneWidget);
    expect(find.text('كهربائي · سباك'), findsOneWidget);
    expect(find.text('المعاريف'), findsOneWidget);
    expect(find.byIcon(Icons.handyman_rounded), findsWidgets);
    expect(find.byType(BackButtonIcon), findsOneWidget);
    expect(find.byKey(const Key('subpage-title')), findsNothing);

    await tester.tap(find.text('اتصال'));
    await tester.pump();
    expect(calledPhone, '+212612345678');

    await tester.tap(find.byKey(const Key('recommend-entry-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('recommendation-comment')),
      'خدمة سريعة وموثوقة',
    );
    await tester.tap(find.byKey(const Key('submit-recommendation-button')));
    await tester.pumpAndSettle();
    expect(find.text('خدمة سريعة وموثوقة'), findsOneWidget);
  });

  group('professional spaces', () {
    const listingId = 'mohamed-electrician';
    const candidate = (
      id: listingId,
      name: 'محمد الكهربائي',
      profession: 'كهربائي · إصلاح الأعطال والتركيبات',
      categoryId: 'home-maintenance',
    );
    const namedAccount = AccountResolution(
      phoneNumber: '+212600000001',
      profile: UserProfile(
        firstName: 'محمد',
        lastName: 'العلمي',
        phoneNumber: '+212600000001',
      ),
      invitations: [],
    );

    testWidgets('opens the shared professional profile after sign-in', (
      tester,
    ) async {
      final auth = _FakeAuthRepository(signedIn: false);
      final directory = _TestDirectoryRepository(ownerId: 'professional');
      addTearDown(auth.dispose);
      addTearDown(directory.dispose);
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: null,
        platformInitialLocation: AppRoutes.directoryProfileUrl(
          listingId,
        ).toString(),
        authRepository: auth,
        directoryRepository: directory,
        residenceContext: const ResidenceContext(
          residences: [],
          activeResidenceId: null,
        ),
      );
      expect(find.byKey(const Key('phone-auth-page')), findsOneWidget);
      await auth.confirmVerificationCode('123456');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('directory-profile-page')), findsOneWidget);
      expect(find.text(candidate.name), findsOneWidget);
      expect(find.byKey(const Key('recommend-entry-button')), findsNothing);
    });

    testWidgets('professional reputation encourages sharing once', (
      tester,
    ) async {
      final directory = _TestDirectoryRepository()
        ..claimListing(listingId, 'test-user');
      addTearDown(directory.dispose);
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.professional,
        directoryRepository: directory,
        residenceContext: const ResidenceContext(
          residences: [],
          activeResidenceId: null,
          professionalServiceId: listingId,
        ),
      );
      expect(find.text('ملفي المهني'), findsOneWidget);
      expect(find.text('إدارة معلوماتك المهنية على دارجار'), findsOneWidget);
      expect(find.text('سمعتي المهنية'), findsOneWidget);
      expect(
        find.text(
          'شارك ملفك المهني مع زبائنك وشجّعهم على تقييم وتوصية خدمتك عبر دارجار.',
        ),
        findsOneWidget,
      );
      expect(find.text('مشاركة بطاقتي'), findsOneWidget);
      expect(find.text('آراء حديثة'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final hasResidence in [false, true]) {
      testWidgets(
        hasResidence
            ? 'a resident adds a professional space and keeps their residence'
            : 'a new professional publishes a complete listing without a residence',
        (tester) async {
          final initial = hasResidence
              ? _defaultResidenceContext
              : const ResidenceContext(residences: [], activeResidenceId: null);
          final spaces = _FakeResidenceContextRepository(context: initial);
          final directory = _TestDirectoryRepository(ownerId: 'resident');
          ProfessionalServiceInput? draft;
          final professionals = _TestProfessionalProfileRepository(
            onCreate: (input) {
              draft = input;
              directory.entries.add(
                DirectoryEntry(
                  id: 'new-professional',
                  name: input.name,
                  categoryId: input.categoryId,
                  subcategoryIds: input.subcategoryIds,
                  profession: input.profession,
                  phone: '+212600000001',
                  score: 0,
                  recommendationCount: 0,
                  localRecommendationCount: 0,
                  workedResidences: [],
                  reviews: [],
                  city: input.city,
                  ownerUid: 'test-user',
                  selfListed: true,
                ),
              );
              spaces.context = ResidenceContext(
                residences: initial.residences,
                activeResidenceId: initial.activeResidenceId,
                professionalServiceId: 'new-professional',
                prefersProfessional: true,
              );
            },
          );
          await _pumpApp(
            tester,
            size: const Size(820, 1050),
            initialLocation: AppRoutes.accountResolution,
            residenceContext: initial,
            accountRepository: _FakeAccountOnboardingRepository(
              resolution: hasResidence
                  ? namedAccount
                  : const AccountResolution(
                      phoneNumber: '+212600000001',
                      profile: null,
                      invitations: [],
                    ),
            ),
            mockStorageImages: true,
            loadResidenceContext: true,
            residenceContextRepository: spaces,
            directoryRepository: directory,
            professionalProfileRepository: professionals,
          );
          if (hasResidence) {
            await tester.tap(find.byKey(const Key('residence-selector')));
            await tester.pumpAndSettle();
            await tester.tap(
              find.byKey(const Key('residence-switcher-new-residence')),
            );
            await tester.pumpAndSettle();
          }
          expect(
            find.byKey(const Key('join-my-residence-option')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('create-new-residence-option')),
            findsOneWidget,
          );
          final choice = find.byKey(const Key('professional-option'));
          await tester.ensureVisible(choice);
          await tester.tap(choice);
          await tester.pumpAndSettle();
          expect(find.text('إنشاء ملف مهني'), findsOneWidget);
          expect(
            find.descendant(
              of: find.byKey(const Key('setup-brand-title')),
              matching: find.byType(Image),
            ),
            findsOneWidget,
          );
          expect(find.byKey(const Key('subpage-back-button')), findsNothing);
          if (!hasResidence) {
            await tester.tap(
              find.byKey(const Key('professional-create-back-button')),
            );
            await tester.pumpAndSettle();
            expect(choice, findsOneWidget);
            await tester.ensureVisible(choice);
            await tester.tap(choice);
            await tester.pumpAndSettle();
          }
          expect(draft, isNull);

          await tester.enterText(
            find.byKey(const Key('service-name-field')),
            'شركة النور',
          );
          await tester.tap(find.byKey(const Key('service-category-field')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('صيانة المنزل').last);
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(const ValueKey('service-subcategory-electrician')),
          );
          await tester.tap(find.text('اختر المدينة').last);
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const Key('city-search-field')),
            'الدار البيضاء',
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('city-option-6141010')));
          await tester.pumpAndSettle();
          if (!hasResidence) {
            await tester.enterText(
              find.byKey(const Key('professional-first-name')),
              'أمين',
            );
            await tester.enterText(
              find.byKey(const Key('professional-last-name')),
              'العلمي',
            );
          }
          final save = find.byKey(const Key('save-service-button'));
          await tester.ensureVisible(save);
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(draft?.city, '6141010');
          expect(draft?.subcategoryIds, ['electrician']);
          expect(
            find.byKey(const Key('professional-workspace')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('community-feed-page')), findsNothing);
          expect(spaces.context.activeResidence, isNull);
          expect(spaces.context.residences, initial.residences);
          expect(find.text('شركة النور'), findsWidgets);
        },
      );
    }

    testWidgets(
      'automatically offers an existing listing and keeps its reviews on claim',
      (tester) async {
        final spaces = _FakeResidenceContextRepository();
        final directory = _TestDirectoryRepository(
          ownerId: 'original-resident',
        );
        final recommendations = MockDirectoryRecommendationsRepository();
        await recommendations.recommend(
          entryId: listingId,
          residenceId: 'other-residence',
          userId: 'another-resident',
          comment: 'توصية سابقة محفوظة',
        );
        String? claimedId;
        final professionals = _TestProfessionalProfileRepository(
          candidates: [candidate],
          onClaim: (id) {
            claimedId = id;
            directory.claimListing(id, 'test-user');
            spaces.context = const ResidenceContext(
              residences: [],
              activeResidenceId: null,
              professionalServiceId: listingId,
            );
          },
        );
        await _pumpApp(
          tester,
          size: const Size(820, 900),
          initialLocation: AppRoutes.accountResolution,
          loadResidenceContext: true,
          mockStorageImages: true,
          accountRepository: _FakeAccountOnboardingRepository(
            resolution: namedAccount,
          ),
          residenceContextRepository: spaces,
          directoryRepository: directory,
          professionalProfileRepository: professionals,
          directoryRecommendationsRepository: recommendations,
        );
        expect(
          find.byKey(const Key('professional-claim-dialog')),
          findsOneWidget,
        );
        expect(find.text(candidate.name), findsOneWidget);
        await tester.tap(find.text('إدارة ملفي المهني'));
        await tester.pumpAndSettle();
        expect(claimedId, listingId);
        expect(directory.entries.single.createdBy, 'original-resident');
        expect(find.text('توصية سابقة محفوظة'), findsOneWidget);
        expect(find.text('1  التوصيات', findRichText: true), findsOneWidget);
        expect(find.text('1  الآراء', findRichText: true), findsOneWidget);
        await tester.tap(find.text('معاينة في دليل الخدمات'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('directory-profile-page')), findsOneWidget);
        expect(find.byKey(const Key('brand-home-button')), findsOneWidget);
        expect(find.text('توصية سابقة محفوظة'), findsOneWidget);
        expect(find.byKey(const Key('recommend-entry-button')), findsNothing);
        await tester.tap(find.byKey(const Key('subpage-back-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('تعديل الخدمة'));
        await tester.pumpAndSettle();
        expect(find.text('تعديل الخدمة'), findsOneWidget);
        expect(find.text('حدّث معلومات الخدمة التي أضفتها.'), findsNothing);
        await tester.enterText(
          find.byKey(const Key('service-name-field')),
          'محمد للصيانة',
        );
        final save = find.byKey(const Key('save-service-button'));
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(directory.entries.single.id, listingId);
        expect(directory.entries.single.name, 'محمد للصيانة');
        expect(find.text('توصية سابقة محفوظة'), findsOneWidget);
      },
    );

    testWidgets(
      'defers the automatic offer and can open it later from add space',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        addTearDown(() => SharedPreferences.setMockInitialValues({}));
        final professionals = _TestProfessionalProfileRepository(
          candidates: [candidate],
        );
        await _pumpApp(
          tester,
          size: const Size(820, 900),
          initialLocation: AppRoutes.residenceSetup,
          professionalProfileRepository: professionals,
        );
        expect(
          find.byKey(const Key('professional-claim-dialog')),
          findsOneWidget,
        );
        await tester.tap(find.text('ليس الآن'));
        await tester.pumpAndSettle();
        final preferences = await SharedPreferences.getInstance();
        expect(
          preferences.getStringList('professional-claim-dismissed-test-user'),
          [listingId],
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpApp(
          tester,
          size: const Size(820, 900),
          initialLocation: AppRoutes.residenceSetup,
          professionalProfileRepository: professionals,
        );
        expect(
          find.byKey(const Key('professional-claim-dialog')),
          findsNothing,
        );
        await tester.tap(find.byKey(const Key('professional-option')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('professional-claim-dialog')),
          findsOneWidget,
        );
      },
    );

    testWidgets('a professional joins a residence from the space switcher', (
      tester,
    ) async {
      const initial = ResidenceContext(
        residences: [],
        activeResidenceId: null,
        professionalServiceId: listingId,
      );
      const residence = ResidenceCodeSummary(
        residenceId: 'joined-residence',
        code: '48273165',
        name: 'إقامة الياسمين',
        address: 'المعاريف',
        city: '6141010',
        joinRequestsEnabled: true,
        apartments: [
          ResidenceJoinApartment(
            id: 'a12',
            number: '12',
            buildingNameAr: '',
            buildingNameEn: '',
            floorNameAr: '',
            floorNameEn: '',
          ),
        ],
      );
      final spaces = _FakeResidenceContextRepository(context: initial);
      final directory = _TestDirectoryRepository()
        ..claimListing(listingId, 'test-user');
      final setup = _FakeResidenceSetupRepository(
        residence: residence,
        onJoin: () {
          spaces.context = ResidenceContext(
            residences: [
              UserResidence(
                id: residence.residenceId,
                name: residence.name,
                address: residence.address,
                city: residence.city,
                role: 'resident',
                apartmentId: 'a12',
              ),
            ],
            activeResidenceId: residence.residenceId,
            professionalServiceId: listingId,
          );
        },
      );
      await _pumpApp(
        tester,
        size: const Size(820, 900),
        initialLocation: AppRoutes.professional,
        accountRepository: _FakeAccountOnboardingRepository(
          resolution: namedAccount,
        ),
        residenceContext: initial,
        residenceContextRepository: spaces,
        loadResidenceContext: true,
        directoryRepository: directory,
        residenceSetupRepository: setup,
        mockStorageImages: true,
      );
      await tester.tap(find.byKey(const Key('residence-selector')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('residence-switcher-new-residence')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('join-my-residence-option')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('join-residence-code-field')),
        residence.code,
      );
      await tester.tap(find.byKey(const Key('search-residence-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('join-first-name-field')), findsNothing);
      await tester.tap(find.byKey(const Key('join-apartment-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('الشقة 12').last);
      await tester.pumpAndSettle();
      final join = find.byKey(const Key('join-found-residence-button'));
      await tester.ensureVisible(join);
      await tester.tap(join);
      await tester.pumpAndSettle();
      expect(setup.requestedResidence?.residenceId, residence.residenceId);
      expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
      expect(spaces.context.professionalServiceId, listingId);
      expect(spaces.context.activeResidence?.id, residence.residenceId);
    });

    for (final hasResidence in [true, false]) {
      testWidgets(
        hasResidence
            ? 'deleting a professional listing returns the owner to their residence'
            : 'deleting a professional listing keeps its former owner signed in',
        (tester) async {
          final auth = _FakeAuthRepository();
          final remaining = hasResidence
              ? _defaultResidenceContext
              : const ResidenceContext(residences: [], activeResidenceId: null);
          final initial = ResidenceContext(
            residences: remaining.residences,
            activeResidenceId: remaining.activeResidenceId,
            professionalServiceId: listingId,
            prefersProfessional: true,
          );
          final spaces = _FakeResidenceContextRepository(context: initial);
          final directory = _TestDirectoryRepository()
            ..claimListing(listingId, 'test-user');
          final response = Completer<void>();
          final deletions = <String>[];
          final professionals = _TestProfessionalProfileRepository(
            onDelete: (id) async {
              deletions.add(id);
              directory.removeListing(id);
              spaces.context = remaining;
              await response.future;
            },
          );
          await _pumpApp(
            tester,
            size: const Size(390, 844),
            initialLocation: AppRoutes.professional,
            authRepository: auth,
            accountRepository: _FakeAccountOnboardingRepository(
              resolution: namedAccount,
            ),
            residenceContext: initial,
            residenceContextRepository: spaces,
            loadResidenceContext: true,
            mockStorageImages: true,
            directoryRepository: directory,
            professionalProfileRepository: professionals,
          );

          final link = find.byKey(
            const Key('delete-professional-service-button'),
          );
          final options = find.byKey(const Key('professional-service-options'));
          expect(link, findsNothing);
          await tester.tap(find.text('تعديل الخدمة'));
          await tester.pumpAndSettle();
          expect(link, findsNothing);
          expect(options, findsNothing);
          await tester.tap(find.byKey(const Key('subpage-back-button')));
          await tester.pumpAndSettle();

          await tester.tap(options);
          await tester.pumpAndSettle();
          expect(
            tester
                .getTopLeft(
                  find.byKey(const Key('professional-service-availability')),
                )
                .dy,
            lessThan(tester.getTopLeft(link).dy),
          );
          await tester.tap(link);
          await tester.pumpAndSettle();
          expect(find.textContaining('سيبقى حسابك'), findsOneWidget);
          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.text('إلغاء'),
            ),
          );
          await tester.pumpAndSettle();
          expect(deletions, isEmpty);
          expect(directory.entries.single.id, listingId);

          await tester.tap(options);
          await tester.pumpAndSettle();
          await tester.tap(link);
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(const Key('confirm-delete-professional-service-button')),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          expect(deletions, [listingId]);
          expect(directory.entries, isEmpty);
          response.complete();
          await tester.pumpAndSettle();

          expect(auth.currentUser?.uid, 'test-user');
          expect(find.byKey(const Key('professional-workspace')), findsNothing);
          expect(
            find.byKey(
              Key(
                hasResidence ? 'community-feed-page' : 'residence-setup-page',
              ),
            ),
            findsOneWidget,
          );
        },
      );
    }

    testWidgets(
      'a rated service offers pause and reactivation and keeps its reviews',
      (tester) async {
        const initial = ResidenceContext(
          residences: [],
          activeResidenceId: null,
          professionalServiceId: listingId,
        );
        final directory = _TestDirectoryRepository()
          ..claimListing(listingId, 'test-user');
        final recommendations = MockDirectoryRecommendationsRepository();
        await recommendations.recommend(
          entryId: listingId,
          residenceId: 'review-residence',
          userId: 'reviewer',
          comment: 'توصية موثوقة',
        );
        final changes = <bool>[];
        await _pumpApp(
          tester,
          size: const Size(390, 844),
          initialLocation: AppRoutes.professional,
          residenceContext: initial,
          mockStorageImages: true,
          directoryRepository: directory,
          directoryRecommendationsRepository: recommendations,
          professionalProfileRepository: _TestProfessionalProfileRepository(
            onSetPaused: (id, paused) {
              changes.add(paused);
              directory.setPaused(id, paused);
            },
          ),
        );
        final options = find.byKey(const Key('professional-service-options'));
        final delete = find.byKey(
          const Key('delete-professional-service-button'),
        );
        final changeAvailability = find.byKey(
          const Key('professional-service-availability'),
        );
        await tester.tap(options);
        await tester.pumpAndSettle();
        expect(delete, findsNothing);
        await tester.tap(changeAvailability);
        await tester.pumpAndSettle();
        expect(find.text('إيقاف نشاطك المهني؟'), findsOneWidget);
        expect(
          find.text(
            'لن يظهر ملفك في دليل الخدمات، ولن يتمكن السكان من العثور عليه من خلال البحث. يمكنك إعادة تفعيله في أي وقت، مع الاحتفاظ بتوصياتك وتقييماتك السابقة.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('إلغاء'));
        await tester.pumpAndSettle();
        expect(changes, isEmpty);
        await tester.tap(options);
        await tester.pumpAndSettle();
        await tester.tap(changeAvailability);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('confirm-pause-professional-service-button')),
        );
        await tester.pumpAndSettle();
        expect(changes, [true]);
        expect(find.text('النشاط متوقف'), findsOneWidget);
        expect(find.text('توصية موثوقة'), findsOneWidget);
        expect(
          (await directory.watchEntries(city: '6141010', limit: 10).first),
          isEmpty,
        );

        await tester.tap(options);
        await tester.pumpAndSettle();
        expect(delete, findsNothing);
        expect(find.text('تفعيل النشاط'), findsOneWidget);
        await tester.tap(changeAvailability);
        await tester.pumpAndSettle();
        expect(changes, [true, false]);
        expect(find.text('النشاط متوقف'), findsNothing);
        expect(find.text('توصية موثوقة'), findsOneWidget);
        expect(
          (await directory.watchEntries(city: '6141010', limit: 10).first)
              .single
              .id,
          listingId,
        );
      },
    );

    testWidgets(
      'restores the professional space and switches between it and two residences',
      (tester) async {
        const otherResidence = UserResidence(
          id: 'other-residence',
          name: 'إقامة ثانية',
          address: 'شارع الاختبار',
          city: '6141010',
          role: 'resident',
          apartmentId: 'a1',
        );
        final residences = [
          ..._defaultResidenceContext.residences,
          otherResidence,
        ];
        final saved = ResidenceContext(
          residences: residences,
          activeResidenceId: 'test-residence',
          professionalServiceId: listingId,
          prefersProfessional: true,
        );
        final spaces = _FakeResidenceContextRepository(context: saved);
        final directory = _TestDirectoryRepository()
          ..claimListing(listingId, 'test-user');
        final professionals = _TestProfessionalProfileRepository(
          onActivate: () {
            spaces.context = ResidenceContext(
              residences: residences,
              activeResidenceId: spaces.context.activeResidenceId,
              professionalServiceId: listingId,
              prefersProfessional: true,
            );
          },
        );
        await _pumpApp(
          tester,
          size: const Size(820, 900),
          initialLocation: AppRoutes.accountResolution,
          accountRepository: _FakeAccountOnboardingRepository(
            resolution: namedAccount,
          ),
          residenceContext: saved,
          mockStorageImages: true,
          residenceContextRepository: spaces,
          loadResidenceContext: true,
          directoryRepository: directory,
          professionalProfileRepository: professionals,
        );
        expect(find.byKey(const Key('professional-workspace')), findsOneWidget);
        final brand = find.byKey(const Key('brand-home-button'));
        for (final (width, shell, asset) in [
          (390.0, 'compact-shell', 'darjar-logo-header-compact.png'),
          (820.0, 'medium-shell', 'darjar-logo-header-compact.png'),
          (1280.0, 'expanded-shell', 'darjar-logo-header.png'),
        ]) {
          tester.view.physicalSize = Size(width, 900);
          await tester.pumpAndSettle();

          expect(find.byKey(Key(shell)), findsOneWidget);
          final logo = tester.widget<Image>(
            find.descendant(of: brand, matching: find.byType(Image)),
          );
          expect((logo.image as AssetImage).assetName, endsWith(asset));
          expect(find.byType(NavigationBar), findsNothing);
          expect(find.byType(NavigationRail), findsNothing);
          expect(find.byKey(const Key('notifications-button')), findsNothing);
          expect(find.byKey(const Key('profile-button')), findsOneWidget);
        }
        await tester.tap(find.byKey(const Key('profile-button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('profile-page')), findsOneWidget);
        await tester.tap(brand);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('professional-workspace')), findsOneWidget);
        expect(find.byKey(const Key('community-feed-page')), findsNothing);
        tester.view.physicalSize = const Size(820, 900);
        await tester.pumpAndSettle();
        final selector = find.byKey(const Key('residence-selector'));
        await tester.tap(selector);
        await tester.pumpAndSettle();
        final professional = find.byKey(
          const ValueKey('professional-switcher-option-$listingId'),
        );
        expect(
          find.descendant(
            of: professional,
            matching: find.byIcon(Icons.check_circle_rounded),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const ValueKey('residence-switcher-option-test-residence'),
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(
            const ValueKey('residence-switcher-option-other-residence'),
          ),
        );
        await tester.pumpAndSettle();
        expect(spaces.context.activeResidence?.id, 'other-residence');
        expect(find.byKey(const Key('professional-workspace')), findsNothing);
        await tester.tap(selector);
        await tester.pumpAndSettle();
        await tester.tap(professional);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('professional-workspace')), findsOneWidget);
        expect(spaces.context.activeResidence, isNull);
        expect(spaces.context.activeResidenceId, 'other-residence');
      },
    );
  });

  Future<void> submitDirectoryService(WidgetTester tester, String phone) async {
    await tester.tap(find.text('الخدمات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-service-fab')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('create-service-page')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('service-name-field')),
      'شركة النور',
    );
    await tester.tap(find.byKey(const Key('service-category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صيانة المنزل').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('service-subcategory-electrician')),
    );
    await tester.tap(find.byKey(const ValueKey('service-subcategory-plumber')));
    await tester.enterText(find.byKey(const Key('service-phone-field')), phone);
    await tester.enterText(
      find.byKey(const Key('service-neighborhood-field')),
      'المعاريف',
    );
    await tester.ensureVisible(find.byKey(const Key('save-service-button')));
    await tester.tap(find.byKey(const Key('save-service-button')));
    await tester.pumpAndSettle();
  }

  testWidgets('resident can add a directory service', (tester) async {
    final directory = _TestDirectoryRepository(emitCreateChange: false);
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      directoryRepository: directory,
    );
    await _enterResidence(tester);
    await submitDirectoryService(tester, '6 12 34 56 79');

    expect(find.byKey(const Key('directory-profile-page')), findsOneWidget);
    expect(find.text('شركة النور'), findsOneWidget);
    expect(find.text('كهربائي · سباك'), findsOneWidget);
    expect(find.text('إصلاح الأعطال والتركيبات الكهربائية'), findsNothing);
    expect(directory.entries.first.phone, '+212612345679');
  });

  testWidgets('resident cannot add the same phone as an existing service', (
    tester,
  ) async {
    final directory = _TestDirectoryRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      directoryRepository: directory,
    );
    await _enterResidence(tester);
    await submitDirectoryService(tester, '06 12-34-56-78');

    expect(find.text('يوجد ملف مهني بنفس رقم الهاتف.'), findsOneWidget);
    expect(directory.entries, hasLength(1));
    await tester.tap(find.text('الانتقال إلى الملف المهني'));
    await tester.pumpAndSettle();
    expect(find.text('محمد الكهربائي'), findsOneWidget);
  });

  for (final paused in [false, true]) {
    testWidgets('shows a phone match for a ${paused ? 'paused' : 'active'} '
        'professional profile outside the current city', (tester) async {
      final directory = _TestDirectoryRepository();
      directory.entries.add(
        DirectoryEntry(
          id: 'other-city-professional',
          name: 'مهني من مدينة أخرى',
          categoryId: 'home-maintenance',
          subcategoryIds: const ['electrician'],
          profession: 'صيانة',
          phone: '+212612345680',
          score: 0,
          recommendationCount: 0,
          localRecommendationCount: 0,
          workedResidences: const [],
          reviews: const [],
          city: '4211010',
          ownerUid: 'another-user',
          selfListed: true,
          isPaused: paused,
        ),
      );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        directoryRepository: directory,
      );
      await _enterResidence(tester);
      await submitDirectoryService(tester, '٠٠٢١٢ ٦ ١٢ ٣٤ ٥٦ ٨٠');

      expect(directory.entries, hasLength(2));
      final openProfile = find.text('الانتقال إلى الملف المهني');
      if (paused) {
        expect(
          find.text(
            'يوجد ملف مهني بنفس رقم الهاتف، لكن صاحبه أوقف نشاطه مؤقتًا.',
          ),
          findsOneWidget,
        );
        expect(openProfile, findsNothing);
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('إغلاق'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('create-service-page')), findsOneWidget);
      } else {
        expect(find.text('يوجد ملف مهني بنفس رقم الهاتف.'), findsOneWidget);
        await tester.tap(openProfile);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('directory-profile-page')), findsOneWidget);
        expect(find.text('مهني من مدينة أخرى'), findsOneWidget);
      }
    });
  }

  testWidgets('service creator can edit their service from its profile', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);

    await tester.tap(find.text('الخدمات'));
    await tester.pumpAndSettle();
    final service = find.byKey(
      const ValueKey('directory-entry-mohamed-electrician'),
    );
    await tester.ensureVisible(service);
    await tester.tap(service);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit-service-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-service-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit-service-page')), findsOneWidget);
    expect(find.text('محمد الكهربائي'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('service-description-field')),
      'وصف محدث لخدمة الكهرباء',
    );
    await tester.ensureVisible(find.byKey(const Key('save-service-button')));
    await tester.tap(find.byKey(const Key('save-service-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('directory-profile-page')), findsOneWidget);
    expect(find.text('وصف محدث لخدمة الكهرباء'), findsOneWidget);
  });

  testWidgets('service edit action is hidden from non-creators', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      directoryRepository: _TestDirectoryRepository(ownerId: 'another-user'),
    );
    await _enterResidence(tester);

    await tester.tap(find.text('الخدمات'));
    await tester.pumpAndSettle();
    final service = find.byKey(
      const ValueKey('directory-entry-mohamed-electrician'),
    );
    await tester.ensureVisible(service);
    await tester.tap(service);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('directory-profile-page')), findsOneWidget);
    expect(find.byKey(const Key('edit-service-button')), findsNothing);
  });

  for (final hasAnotherResidence in [false, true]) {
    testWidgets('leaving updates navigation (other residence: '
        '$hasAnotherResidence)', (tester) async {
      const leaving = UserResidence(
        id: 'leaving',
        name: 'إقامة النخيل',
        address: '',
        city: '',
        role: 'resident',
        apartmentId: 'apartment-01',
      );
      const other = UserResidence(
        id: 'other',
        name: 'إقامة الياسمين',
        address: '',
        city: '',
        role: 'resident',
        apartmentId: '',
      );
      final membership = _FakeResidenceContextRepository();
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.residenceResidents,
        loadResidenceContext: true,
        residenceContextRepository: membership,
        residenceContext: ResidenceContext(
          residences: [leaving, if (hasAnotherResidence) other],
          activeResidenceId: leaving.id,
        ),
      );
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('مغادرة الإقامة'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'مغادرة الإقامة'));
      await tester.pumpAndSettle();

      expect(membership.context.residences, [if (hasAnotherResidence) other]);
      expect(find.byKey(const Key('residence-members-page')), findsNothing);
      if (hasAnotherResidence) {
        expect(find.byKey(const Key('residence-home-page')), findsOneWidget);
        expect(find.text(other.name), findsWidgets);
      } else {
        expect(find.byKey(const Key('residence-setup-page')), findsOneWidget);
      }
    });
  }

  testWidgets('residence exposes account, finances, and management routes', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);

    await tester.tap(find.text('الإقامة'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-home-page')), findsOneWidget);
    expect(
      find.byKey(const Key('apartment-not-assigned-alert')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const Key('compact-residence-address-and-city')),
          )
          .data,
      'شارع الاختبار • الدار البيضاء',
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('residence-building-count')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('residence-apartment-count')),
        matching: find.text('7'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('residence-construction-year')),
        matching: find.text('2018'),
      ),
      findsOneWidget,
    );

    final directoryCard = find.byKey(const Key('residence-directory-card'));
    expect(
      find.descendant(
        of: directoryCard,
        matching: find.byIcon(Icons.arrow_forward_ios_rounded),
      ),
      findsOneWidget,
    );
    await tester.tap(directoryCard);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('residence-members-page')), findsOneWidget);
    expect(find.text('سكان الإقامة'), findsOneWidget);
    expect(find.text('يوسف ع.'), findsOneWidget);
    expect(find.text('كريم ت.'), findsOneWidget);
    expect(find.text('الشقة 12 · الطابق الأول'), findsOneWidget);
    expect(find.text('رئيس'), findsOneWidget);
    expect(find.text('ساكن'), findsOneWidget);
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('residence-member-test-user')))
          .dy,
      lessThan(
        tester
            .getTopLeft(
              find.byKey(const ValueKey('residence-member-member-karim')),
            )
            .dy,
      ),
    );

    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-home-page')), findsOneWidget);

    await tester.tap(find.text('حالة الواجبات'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dues-page')), findsOneWidget);
    expect(find.byType(BackButtonIcon), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('subpage-back-button')));
    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-home-page')), findsOneWidget);

    await tester.ensureVisible(find.text('مالية الإقامة'));
    await tester.tap(find.text('مالية الإقامة'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-finances-page')), findsOneWidget);
    expect(find.byKey(const Key('title-only-subpage-header')), findsOneWidget);
    expect(find.byKey(const Key('finance-total-income')), findsOneWidget);
    expect(find.byKey(const Key('finance-total-expenses')), findsOneWidget);
    expect(find.byKey(const Key('finance-current-balance')), findsOneWidget);
    expect(find.byKey(const Key('finance-collection-rate')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('residence-expense-elevator-service-july')),
      findsOneWidget,
    );
    expect(find.text('تمت صيانة محرك المصعد'), findsOneWidget);
    final recentExpenseAttachment = find.byKey(
      const ValueKey('residence-expense-attachment-elevator-service-july'),
    );
    await tester.ensureVisible(recentExpenseAttachment);
    await tester.tap(recentExpenseAttachment);
    await tester.pump();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    final incomeCard = tester.getRect(
      find.byKey(const Key('finance-total-income')),
    );
    final expensesCard = tester.getRect(
      find.byKey(const Key('finance-total-expenses')),
    );
    expect(incomeCard.top, expensesCard.top);
    expect(incomeCard.left, isNot(expensesCard.left));

    await tester.ensureVisible(
      find.byKey(const Key('view-all-transactions-button')),
    );
    await tester.tap(find.byKey(const Key('view-all-transactions-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('finance-transactions-page')), findsOneWidget);
    expect(find.byKey(const Key('finance-period-picker')), findsOneWidget);
    expect(find.byKey(const Key('period-income-total')), findsOneWidget);
    expect(find.byKey(const Key('period-expenses-total')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('finance-transaction-dues-july')),
      findsOneWidget,
    );
    expect(find.text('تمت صيانة محرك المصعد'), findsOneWidget);
    final transactionAttachment = find.byKey(
      const ValueKey('finance-transaction-attachment-elevator-service-july'),
    );
    await tester.ensureVisible(transactionAttachment);
    await tester.tap(transactionAttachment);
    await tester.pump();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();
    final financeStart = DateTime.now();
    final financeEnd = DateTime(financeStart.year, financeStart.month + 3);
    expect(
      find.text(
        'اشتراك الشقة 01 عن '
        '${financeStart.month.toString().padLeft(2, '0')}-${financeStart.year} '
        'إلى '
        '${financeEnd.month.toString().padLeft(2, '0')}-${financeEnd.year}',
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('subpage-back-button')));
    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-finances-page')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('subpage-back-button')));
    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('معلومات الإدارة'));
    await tester.tap(find.text('معلومات الإدارة'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('management-page')), findsOneWidget);
    expect(find.byType(BackButtonIcon), findsOneWidget);
    expect(find.byKey(const Key('title-only-subpage-header')), findsOneWidget);
  });

  for (final (presidentId, includeProfile, bankFails, expectedMessage) in [
    ('member-karim', true, false, 'كريم التازي'),
    ('member-karim', false, false, 'بيانات رئيس الإقامة غير متاحة مؤقتًا.'),
    (null, false, false, 'لم يتم تعيين رئيس لهذه الإقامة بعد'),
    ('member-karim', true, true, 'كريم التازي'),
  ]) {
    testWidgets(
      'resident management shows $expectedMessage with bank error: $bankFails',
      (tester) async {
        final members = _FakeResidenceMembersRepository()
          ..data = ResidenceMembersData(
            buildings: _FakeResidenceMembersRepository.initialData.buildings,
            members: [
              if (includeProfile)
                const ResidenceMember(
                  id: 'member-karim',
                  name: 'كريم التازي',
                  phone: '+212 6 56 78 90 12',
                  role: ResidenceMemberRole.president,
                  apartmentId: 'apartment-12',
                ),
            ],
          );
        final settings = _FakeResidenceSettingsRepository()
          ..loadFailure = bankFails
              ? const ResidenceSettingsFailure('permission-denied')
              : null;
        await _pumpApp(
          tester,
          size: const Size(390, 844),
          residenceMembersRepository: members,
          residenceSettingsRepository: settings,
          residenceContext: ResidenceContext(
            residences: [
              UserResidence(
                id: 'test-residence',
                name: 'إقامة الاختبار',
                address: 'شارع الاختبار',
                city: '6141010',
                role: 'resident',
                apartmentId: 'apartment-01',
                presidentId: presidentId,
              ),
            ],
            activeResidenceId: 'test-residence',
          ),
        );
        await _enterResidence(tester);
        await tester.tap(find.text('الإقامة'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('معلومات الإدارة'));
        await tester.tap(find.text('معلومات الإدارة'));
        await tester.pumpAndSettle();

        final page = find.byKey(const Key('management-page'));
        expect(page, findsOneWidget);
        expect(find.text(expectedMessage), findsOneWidget);
        expect(find.text('أمين المريني'), findsNothing);
        expect(find.text('تعيين الرئيس'), findsNothing);
        expect(find.text('تغيير الرئيس'), findsNothing);
        expect(
          find.descendant(of: page, matching: find.byType(TextField)),
          findsNothing,
        );
        if (presidentId != null) {
          expect(find.text('لم يتم تعيين رئيس لهذه الإقامة بعد'), findsNothing);
        }
        if (includeProfile) {
          expect(
            find.descendant(of: page, matching: find.byType(DarJarUserAvatar)),
            findsOneWidget,
          );
          expect(find.text('الشقة 12'), findsOneWidget);
          expect(
            find.text(formatPhoneNumberForDisplay('+212 6 56 78 90 12')),
            findsOneWidget,
          );
        }

        final bankAccount = find.byWidgetPredicate(
          (widget) =>
              widget is SelectableText &&
              widget.data == settings.settings.bankAccount,
        );
        final copyAccount = find.descendant(
          of: page,
          matching: find.widgetWithIcon(IconButton, Icons.copy_outlined),
        );
        if (bankFails) {
          expect(copyAccount, findsNothing);
          expect(
            find.text('تعذّر جلب المعلومات البنكية للإقامة.'),
            findsOneWidget,
          );
          expect(bankAccount, findsNothing);
          settings.loadFailure = null;
          final retry = find.text('إعادة المحاولة');
          await tester.ensureVisible(retry);
          await tester.tap(retry);
          await tester.pumpAndSettle();
        }
        expect(bankAccount, findsOneWidget);
        expect(copyAccount, findsOneWidget);
        expect(
          tester.widget<IconButton>(copyAccount).tooltip,
          'نسخ رقم الحساب',
        );
        expect(find.text('نسخ رقم الحساب'), findsNothing);
        if (includeProfile && !bankFails) {
          String? copiedText;
          final messenger = tester.binding.defaultBinaryMessenger;
          messenger.setMockMethodCallHandler(SystemChannels.platform, (
            call,
          ) async {
            if (call.method == 'Clipboard.setData') {
              copiedText =
                  (call.arguments as Map<Object?, Object?>)['text'] as String?;
            }
            return null;
          });
          addTearDown(
            () => messenger.setMockMethodCallHandler(
              SystemChannels.platform,
              null,
            ),
          );

          await tester.ensureVisible(copyAccount);
          await tester.tap(copyAccount);
          await tester.pumpAndSettle();
          expect(copiedText, settings.settings.bankAccount);
          expect(find.text('تم نسخ رقم الحساب البنكي'), findsOneWidget);
        }
        expect(find.text(expectedMessage), findsOneWidget);
        expect(members.lastIncludeInvitations, isFalse);
      },
    );
  }

  testWidgets('residence dashboard exposes its five resident modules', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(1280, 1100));
    await _enterResidence(tester);
    await tester.tap(find.text('الإقامة'));
    await tester.pumpAndSettle();

    expect(find.text('حسابي'), findsWidgets);
    for (final section in [
      'مالية الإقامة',
      'الوثائق',
      'إشعارات هامة',
      'معلومات الإدارة',
    ]) {
      expect(find.text(section), findsOneWidget);
    }
    expect(
      find.text('وافق الرئيس على طلب انضمامك إلى الإقامة'),
      findsOneWidget,
    );
    expect(find.text('عرض كل الإشعارات'), findsNothing);

    await tester.tap(find.text('الوثائق'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-documents-page')), findsOneWidget);
    expect(find.text('الوثائق الإدارية'), findsNothing);
    expect(
      find.text('الوثائق الرسمية التي رفعتها إدارة الإقامة.'),
      findsNothing,
    );
    expect(find.text('الوثائق المرفقة'), findsNothing);
    expect(
      find.byKey(const Key('administrative-documents-section')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('transaction-attachments-section')),
      findsNothing,
    );
    expect(find.text('القانون الداخلي'), findsOneWidget);
    expect(find.text('محضر الاجتماع'), findsOneWidget);
    expect(
      find.text(residenceTransactionAttachmentName('elevator-service-july')),
      findsNothing,
    );

    await tester.tap(find.text('محضر الاجتماع'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('download-document-button')), findsOneWidget);
    expect(find.byIcon(Icons.download_rounded), findsOneWidget);
    final downloadButton = tester.widget<FloatingActionButton>(
      find.byKey(const Key('download-document-button')),
    );
    expect(downloadButton.backgroundColor, AppColors.surface);
    expect(downloadButton.foregroundColor, AppColors.primary);
    expect(find.byIcon(Icons.share_outlined), findsNothing);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('view-all-administrative-documents')),
      findsNothing,
    );
  });

  testWidgets('PDF pages use white paper in dark mode', (tester) async {
    SharedPreferences.setMockInitialValues({'app_theme_mode': 'dark'});
    addTearDown(() {
      SharedPreferences.setMockInitialValues({});
      AppColors.configure(ThemeMode.system);
    });
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);
    await tester.tap(find.text('الإقامة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('الوثائق'));
    await tester.tap(find.text('الوثائق'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('القانون الداخلي'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final preview = find.byType(PdfPreviewCustom);
    final context = tester.element(preview);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(AppColors.surface, isNot(Colors.white));

    final transparentPage = test_image.Image(
      width: 1,
      height: 1,
      numChannels: 4,
    );
    final pageImage = MemoryImage(test_image.encodePng(transparentPage));
    final pages = tester.widget<PdfPreviewCustom>(preview).pagesBuilder!(
      context,
      [PdfPreviewPageData(image: pageImage, width: 1, height: 1)],
    );
    await tester.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: pages));

    final page = find.descendant(
      of: find.byKey(const Key('pdf-interactive-viewer')),
      matching: find.byType(DecoratedBox),
    );
    final decoration = tester.widget<DecoratedBox>(page).decoration;
    expect((decoration as BoxDecoration).color, Colors.white);
  });

  testWidgets('documents page reveals more documents near the bottom', (
    tester,
  ) async {
    final documentsRepository = _FakeResidenceDocumentsRepository(
      initialDocuments: List.generate(
        8,
        (index) => ResidenceDocument(
          id: 'document-$index',
          title: 'وثيقة ${index + 1}',
          originalFileName: 'document-$index.pdf',
          storagePath: 'documents/document-$index',
          contentType: 'application/pdf',
          sizeBytes: 2048,
          uploadedBy: 'test-user',
          createdAt: DateTime(2026, 8, 19 - index),
          updatedAt: DateTime(2026, 8, 19 - index),
        ),
      ),
    );
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceDocumentsRepository: documentsRepository,
    );
    await _enterResidence(tester);
    await tester.tap(find.text('الإقامة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('الوثائق'));
    await tester.tap(find.text('الوثائق'));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(390, 500);
    await tester.pumpAndSettle();

    expect(find.text('وثيقة 5'), findsOneWidget);
    expect(find.text('وثيقة 6'), findsNothing);

    await tester.drag(
      find.byKey(const Key('residence-documents-page')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();

    expect(find.text('وثيقة 6'), findsOneWidget);
    expect(find.text('وثيقة 8'), findsOneWidget);
  });

  testWidgets('system back returns from a subpage instead of exiting', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      initialLocation: AppRoutes.community,
    );

    expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-page')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('community-feed-page')), findsOneWidget);
    expect(find.byKey(const Key('profile-page')), findsNothing);
  });

  testWidgets('profile exposes real editable account and residence data', (
    tester,
  ) async {
    final profileRepository = _FakeProfileRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      profileRepository: profileRepository,
    );
    await _enterResidence(tester);

    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-page')), findsOneWidget);
    expect(find.text('(212)612345678'), findsOneWidget);
    expect(find.text('أمين المريني'), findsOneWidget);
    expect(find.text('الإقامات'), findsOneWidget);
    expect(find.text('إقامة الاختبار'), findsWidgets);
    expect(find.text('الشقة رقم 12'), findsOneWidget);
    expect(find.text('الحالية'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('profile-residences-card')),
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );
    expect(find.text('الإدارة'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsNothing);
    expect(find.text('الإعدادات'), findsNothing);
    expect(find.text('إعادة عرض البداية'), findsNothing);
    expect(find.byKey(const Key('profile-appearance-card')), findsOneWidget);
    expect(find.byKey(const Key('theme-mode-selector')), findsOneWidget);
    expect(find.byKey(const Key('profile-phone-number')), findsOneWidget);
    expect(find.byKey(const Key('profile-image-menu-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile-image-menu-button')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('select-profile-image-button')),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final profilePhone = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('profile-phone-number')),
        matching: find.byType(Text),
      ),
    );
    expect(profilePhone.data, '(212)612345678');
    expect(profilePhone.style?.fontWeight, isNot(FontWeight.w600));
    expect(find.byType(TextField), findsNothing);
    expect(
      tester.getCenter(find.byKey(const Key('profile-full-name'))).dx,
      closeTo(
        tester.getCenter(find.byKey(const Key('profile-information-card'))).dx,
        1,
      ),
    );
    expect(
      tester.getSize(find.byKey(const Key('subpage-back-button'))).height,
      40,
    );
    expect(
      tester.getCenter(find.byKey(const Key('subpage-title'))).dy,
      closeTo(
        tester.getCenter(find.byKey(const Key('subpage-back-button'))).dy,
        1,
      ),
    );
    final compactHeader = find.byKey(const Key('title-only-subpage-header'));
    final profileCard = find.byType(DarJarCard).first;
    expect(
      tester.getTopLeft(profileCard).dy -
          tester.getBottomLeft(compactHeader).dy,
      AppSpacing.small,
    );

    await tester.tap(find.byKey(const Key('edit-profile-name-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit-profile-name-sheet')), findsOneWidget);
    expect(find.text('تعديل الاسم والنسب'), findsOneWidget);
    expect(find.text('لا يتم إظهار النسب للسكان الآخرين.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    final editSheet = tester.widget<DecoratedBox>(
      find.byKey(const Key('edit-profile-name-sheet')),
    );
    expect((editSheet.decoration as BoxDecoration).color, AppColors.surface);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('profile-first-name-field')),
        matching: find.byType(TextField),
      ),
      'يوسف',
    );
    await tester.ensureVisible(find.byKey(const Key('save-profile-button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('save-profile-button')));
    await tester.pumpAndSettle();
    expect(profileRepository.profile.firstName, 'يوسف');
    expect(find.text('يوسف المريني'), findsOneWidget);
    expect(find.text('تم حفظ معلومات الحساب.'), findsOneWidget);
  });

  testWidgets('profile residence items change the active residence', (
    tester,
  ) async {
    const residenceContext = ResidenceContext(
      residences: [
        UserResidence(
          id: 'yasmine',
          name: 'إقامة الياسمين',
          address: 'المعاريف، الدار البيضاء',
          city: '6141010',
          role: 'resident',
          apartmentId: 'apartment-12',
        ),
        UserResidence(
          id: 'andalous',
          name: 'إقامة الأندلس',
          address: 'أكدال، الرباط',
          city: '4421010',
          role: 'resident',
          apartmentId: 'apartment-5',
        ),
      ],
      activeResidenceId: 'yasmine',
    );
    final contextRepository = _FakeResidenceContextRepository();
    final profileRepository = _FakeProfileRepository(
      profile: const ResidentProfile(
        firstName: 'أمين',
        lastName: 'المريني',
        phoneNumber: '+212 6 12 34 56 78',
        residences: [
          ProfileResidence(
            id: 'yasmine',
            name: 'إقامة الياسمين',
            apartmentNumber: '12',
          ),
          ProfileResidence(
            id: 'andalous',
            name: 'إقامة الأندلس',
            apartmentNumber: '5',
          ),
        ],
      ),
    );
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      initialLocation: AppRoutes.community,
      residenceContext: residenceContext,
      residenceContextRepository: contextRepository,
      profileRepository: profileRepository,
    );

    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();

    final currentResidence = find.byKey(
      const ValueKey('profile-residence-yasmine'),
    );
    final currentTile = tester.widget<ListTile>(currentResidence);
    final otherResidence = find.byKey(
      const ValueKey('profile-residence-andalous'),
    );
    expect(currentTile.enabled, isTrue);
    expect(currentTile.onTap, isNull);
    expect(tester.widget<ListTile>(otherResidence).enabled, isTrue);
    final currentTitle = find.descendant(
      of: currentResidence,
      matching: find.text('إقامة الياسمين'),
    );
    final otherTitle = find.descendant(
      of: otherResidence,
      matching: find.text('إقامة الأندلس'),
    );
    expect(
      DefaultTextStyle.of(tester.element(currentTitle)).style.color,
      DefaultTextStyle.of(tester.element(otherTitle)).style.color,
    );

    await tester.ensureVisible(otherResidence);
    await tester.tap(otherResidence);
    await tester.pumpAndSettle();

    expect(contextRepository.selectedResidenceId, 'andalous');
  });

  testWidgets('profile signs out through a DarJar confirmation dialog', (
    tester,
  ) async {
    final authRepository = _FakeAuthRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      authRepository: authRepository,
    );
    await _enterResidence(tester);
    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();

    final signOutButton = find.byKey(const Key('sign-out-button'));
    await tester.ensureVisible(signOutButton);

    await tester.tap(signOutButton);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('sign-out-confirmation-dialog')),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('تسجيل الخروج؟'), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirm-sign-out-button')));
    await tester.pumpAndSettle();

    expect(authRepository.currentUser, isNull);
    expect(find.byKey(const Key('phone-auth-page')), findsOneWidget);
  });

  testWidgets('profile hides language selection', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);
    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();

    final privacyLink = find.byKey(const Key('privacy-policy-link'));
    await tester.ensureVisible(privacyLink);

    expect(find.byKey(const Key('profile-language-card')), findsNothing);
    expect(find.byKey(const Key('language-selection-link')), findsNothing);
    expect(find.byKey(const Key('language-selection-sheet')), findsNothing);
    expect(find.text('اختيار اللغة'), findsNothing);
  });

  testWidgets(
    'developer sees app activity just below About and can open its details',
    (tester) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.profile,
        developerAccess: true,
        activityLogRepository: _FakeActivityLogRepository(),
      );
      final activity = find.byKey(const Key('app-activity-link'));
      final about = find.byKey(const Key('about-app-link'));
      await tester.ensureVisible(activity);
      expect(
        tester.getTopLeft(activity).dy,
        greaterThan(tester.getTopLeft(about).dy),
      );
      expect(find.byKey(const Key('app-settings-link')), findsNothing);

      await tester.tap(activity);
      await tester.pumpAndSettle();

      expect(find.text('نشاط التطبيق'), findsOneWidget);
      expect(find.textContaining('فاطمة العلمي'), findsOneWidget);
      expect(find.textContaining('(212)612345678'), findsOneWidget);
      expect(find.textContaining('إقامة النخيل'), findsOneWidget);
      expect(find.textContaining('residence-123'), findsOneWidget);
      expect(find.textContaining('hidden-account-id'), findsNothing);
    },
  );

  testWidgets(
    'support uses the normal navigation and keeps the selected residence',
    (tester) async {
      const supportResidence = UserResidence(
        id: 'residence-123',
        name: 'إقامة النخيل',
        address: '',
        city: '',
        role: 'developer',
        apartmentId: '',
        hasPresidentPermissions: true,
      );
      final membership = _FakeResidenceContextRepository();
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        initialLocation: AppRoutes.appActivityLog,
        mockStorageImages: true,
        developerAccess: true,
        activityLogRepository: _FakeActivityLogRepository(
          type: ActivityType.residenceCreated,
        ),
        supportResidence: supportResidence,
        residenceContextRepository: membership,
      );

      await tester.tap(find.text('فتح الإقامة للدعم'));
      await tester.pumpAndSettle();
      expect(find.text('وضع الدعم'), findsOneWidget);
      expect(find.text('إقامة النخيل'), findsOneWidget);
      expect(
        find.byKey(const Key('residence-administration-page')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('reset-residence-button')), findsNothing);
      expect(membership.selectedResidenceId, isNull);

      final navigation = find.byType(NavigationDestination);
      expect(navigation, findsNWidgets(4));
      for (final (index, page) in [
        (0, 'community-feed-page'),
        (1, 'directory-page'),
        (2, 'residence-home-page'),
        (3, 'residence-administration-page'),
      ]) {
        await tester.tap(navigation.at(index));
        await tester.pumpAndSettle();
        final pageFinder = find.byKey(Key(page));
        expect(pageFinder, findsOneWidget);
        expect(
          find.byKey(const Key('residence-support-banner')),
          findsOneWidget,
        );
        final container = ProviderScope.containerOf(tester.element(pageFinder));
        expect(
          container
              .read(residenceContextProvider)
              .requireValue
              .activeResidenceId,
          supportResidence.id,
        );
      }

      await tester.tap(find.byKey(const Key('profile-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profile-page')), findsOneWidget);
      expect(find.byKey(const Key('residence-support-banner')), findsOneWidget);

      await tester.tap(find.text('إنهاء الدعم'));
      await tester.pumpAndSettle();
      expect(find.text('نشاط التطبيق'), findsOneWidget);
      expect(find.text('وضع الدعم'), findsNothing);
      expect(membership.selectedResidenceId, isNull);
    },
  );

  testWidgets('a regular user cannot open activity through its URL', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      initialLocation: AppRoutes.appActivityLog,
      developerAccess: false,
    );

    expect(find.text('هذه الصفحة مخصّصة لمطوّري التطبيق.'), findsOneWidget);
    expect(find.text('عرض أحداث أقدم'), findsNothing);
  });

  testWidgets('account support opens the DarJar WhatsApp number', (
    tester,
  ) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    final openedUrls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'launch');
      openedUrls.add(call.arguments['url'] as String);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final support = _FakeWhatsAppSupportRepository();
    addTearDown(support.dispose);
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      whatsAppSupportRepository: support,
    );
    await _enterResidence(tester);
    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();
    final supportLink = find.byKey(const Key('account-support-link'));
    await tester.ensureVisible(supportLink);
    await tester.tap(supportLink);
    await tester.pumpAndSettle();

    expect(find.textContaining('212708113590'), findsNothing);
    expect(find.text('تلجرام'), findsNothing);
    await tester.tap(find.text('واتساب: تواصل معنا'));
    await tester.pumpAndSettle();
    expect(openedUrls, ['https://wa.me/212708113590']);
  });

  testWidgets('profile opens privacy policy and about app before sign out', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);
    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();

    final privacyLink = find.byKey(const Key('privacy-policy-link'));
    final aboutLink = find.byKey(const Key('about-app-link'));
    expect(find.byKey(const Key('app-activity-link')), findsNothing);
    final signOutButton = find.byKey(const Key('sign-out-button'));
    final deleteAccountLink = find.byKey(const Key('delete-account-link'));
    await tester.ensureVisible(deleteAccountLink);

    final informationCard = find.ancestor(
      of: privacyLink,
      matching: find.byType(DarJarCard),
    );
    final signOutCard = find.ancestor(
      of: signOutButton,
      matching: find.byType(DarJarCard),
    );
    final deleteAccountCard = find.ancestor(
      of: deleteAccountLink,
      matching: find.byType(DarJarCard),
    );
    expect(
      deleteAccountCard.evaluate().single,
      same(signOutCard.evaluate().single),
    );
    expect(
      deleteAccountCard.evaluate().single,
      isNot(same(informationCard.evaluate().single)),
    );

    expect(
      tester.getTopLeft(privacyLink).dy,
      lessThan(tester.getTopLeft(aboutLink).dy),
    );
    expect(
      tester.getTopLeft(aboutLink).dy,
      lessThan(tester.getTopLeft(signOutButton).dy),
    );
    expect(
      tester.getTopLeft(signOutButton).dy,
      lessThan(tester.getTopLeft(deleteAccountLink).dy),
    );

    await tester.ensureVisible(privacyLink);
    await tester.tap(privacyLink);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('privacy-policy-page')), findsOneWidget);
    expect(find.text('البيانات التي نجمعها'), findsOneWidget);
    expect(find.text('مشاركة البيانات'), findsOneWidget);

    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(aboutLink);
    await tester.tap(aboutLink);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('about-app-page')), findsOneWidget);
    expect(find.text('0.0.0'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Raqmain®'), findsOneWidget);
    final detailsCard = tester.widget<DecoratedBox>(
      find.byKey(const Key('about-details-card')),
    );
    expect((detailsCard.decoration as BoxDecoration).color, AppColors.surface);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('app-publisher-value')))
          .textDirection,
      TextDirection.ltr,
    );
    expect(tester.widget<DarJarBrand>(find.byType(DarJarBrand)).logoSize, 44);
    final instagramLink = tester.widget<Link>(find.byType(Link));
    expect(
      instagramLink.uri,
      Uri.parse('https://www.instagram.com/darjar.app'),
    );
    expect(find.text('إنستغرام'), findsNothing);
    expect(
      find.text('جميع الحقوق محفوظة © 2026 \u2066Raqmain®\u2069'),
      findsOneWidget,
    );
  });

  testWidgets('resident keeps the current month due up to date while opening', (
    tester,
  ) async {
    final now = DateTime.now();
    final duesRepository = _FakeResidenceDuesRepository()
      ..overview = ResidenceDuesOverview(
        dues: [
          for (var index = 0; index < 3; index++)
            ResidenceDue(
              id:
                  '${residenceDuesPeriodKey(DateTime(now.year, now.month - index - 1))}'
                  '_apartment-01',
              apartmentId: 'apartment-01',
              apartmentNumber: '01',
              periodKey: residenceDuesPeriodKey(
                DateTime(now.year, now.month - index - 1),
              ),
              amountDue: 150,
              amountPaid: 0,
              status: ResidenceDueStatus.unpaid,
            ),
        ],
        payments: const [],
      );
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceDuesRepository: duesRepository,
      residenceContext: const ResidenceContext(
        residences: [
          UserResidence(
            id: 'test-residence',
            name: 'إقامة الاختبار',
            address: 'شارع الاختبار',
            city: '6141010',
            role: 'resident',
            apartmentId: 'apartment-01',
          ),
        ],
        activeResidenceId: 'test-residence',
        invitations: [],
      ),
    );
    await _enterResidence(tester);
    final loadsBeforeHome = duesRepository.ensurePeriodCallCount;
    await tester.tap(find.text('الإقامة'));
    await tester.pumpAndSettle();
    expect(duesRepository.overview.dues, hasLength(4));
    expect(duesRepository.ensurePeriodCallCount, loadsBeforeHome + 1);
    expect(
      find.descendant(
        of: find.byKey(const Key('account-dues-status')),
        matching: find.text('المبلغ المتبقي: 600 د'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('حالة الواجبات'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dues-page')), findsOneWidget);
    expect(find.byKey(const Key('dues-total-debit')), findsOneWidget);
    final debitCard = find.byKey(const Key('dues-total-debit'));
    final creditCard = find.byKey(const Key('dues-total-credit'));
    final prepaidCard = find.byKey(const Key('dues-prepaid-months'));
    expect(tester.getSize(debitCard).width, lessThan(130));
    expect(tester.getTopLeft(debitCard).dy, tester.getTopLeft(creditCard).dy);
    expect(tester.getTopLeft(debitCard).dy, tester.getTopLeft(prepaidCard).dy);
    tester.view.physicalSize = const Size(300, 844);
    await tester.pumpAndSettle();
    expect(tester.getSize(debitCard).width, greaterThan(250));
    expect(
      tester.getTopLeft(creditCard).dy,
      greaterThan(tester.getBottomLeft(debitCard).dy),
    );
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(
      find.text('عرض مبسط لحالة واجبات السكن المسجلة من الإدارة.'),
      findsNothing,
    );
    expect(
      find.byKey(
        ValueKey(
          'resident-due-${residenceDuesPeriodKey(DateTime.now())}_apartment-01',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('غير مؤدى'), findsNWidgets(3));
    expect(find.text('لا توجد اشتراكات مسجلة لهذه الشقة بعد.'), findsNothing);
  });

  for (final (role, delegated) in [
    ('president', false),
    ('resident', true),
    ('resident', false),
  ]) {
    testWidgets(
      'unassigned apartment guidance for $role, delegated: $delegated',
      (tester) async {
        await _pumpApp(
          tester,
          size: const Size(390, 844),
          initialLocation: AppRoutes.residence,
          residenceContext: ResidenceContext(
            activeResidenceId: 'test-residence',
            residences: [
              UserResidence(
                id: 'test-residence',
                name: 'إقامة الاختبار',
                address: '',
                city: '6141010',
                role: role,
                apartmentId: '',
                hasPresidentPermissions: delegated,
              ),
            ],
          ),
        );
        final message = role == 'president' || delegated
            ? 'لم يتم ربط حسابك بشقة بعد. قم بتعيين شقتك في صفحة الإدارة.'
            : 'لم يتم ربط حسابك بشقة بعد. تواصل مع إدارة الإقامة.';
        final alert = find.byKey(const Key('apartment-not-assigned-alert'));
        expect(
          find.descendant(of: alert, matching: find.text(message)),
          findsOneWidget,
        );

        GoRouter.of(tester.element(alert)).push<void>(AppRoutes.dues).ignore();
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byKey(const Key('dues-no-apartment')),
            matching: find.text(message),
          ),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('resident dues refresh on visits, return, resume, and pull', (
    tester,
  ) async {
    final repository = _FakeResidenceDuesRepository();
    void recordPayment(int amount) {
      repository.overview = ResidenceDuesOverview(
        dues: [
          for (final due in repository.overview.dues)
            if (due.apartmentId == 'apartment-01')
              due.copyWithPayment(amount)
            else
              due,
        ],
        payments: repository.overview.payments,
      );
    }

    void expectAccountBalance(int amount) {
      expect(
        find.descendant(
          of: find.byKey(const Key('account-dues-status')),
          matching: find.text('المبلغ المتبقي: $amount د'),
        ),
        findsOneWidget,
      );
    }

    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceDuesRepository: repository,
      residenceContext: const ResidenceContext(
        residences: [
          UserResidence(
            id: 'test-residence',
            name: 'إقامة الاختبار',
            address: 'شارع الاختبار',
            city: '6141010',
            role: 'resident',
            apartmentId: 'apartment-01',
          ),
        ],
        activeResidenceId: 'test-residence',
      ),
    );
    await _enterResidence(tester);
    recordPayment(10);
    await tester.tap(find.text('الإقامة'));
    await tester.pumpAndSettle();
    expectAccountBalance(140);
    final loadsBeforeOpening = repository.ensurePeriodCallCount;

    recordPayment(50);
    await tester.tap(find.text('حالة الواجبات'));
    await tester.pumpAndSettle();
    expect(repository.ensurePeriodCallCount, loadsBeforeOpening + 1);
    expect(find.text('مؤدى جزئياً'), findsOneWidget);

    final duesPage = find.byKey(const Key('dues-page'));
    final router = ProviderScope.containerOf(
      tester.element(duesPage),
    ).read(appRouterProvider);
    for (final path in [AppRoutes.settings, AppRoutes.support]) {
      final loadsBeforePush = repository.ensurePeriodCallCount;
      unawaited(router.push<void>(path));
      await tester.pumpAndSettle();
      expect(duesPage, findsNothing);
      expect(repository.ensurePeriodCallCount, loadsBeforePush);

      router.pop();
      await tester.pumpAndSettle();
      expect(duesPage, findsOneWidget);
      expect(repository.ensurePeriodCallCount, loadsBeforePush + 1);
    }

    final loadsBeforeResume = repository.ensurePeriodCallCount;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(repository.ensurePeriodCallCount, loadsBeforeResume + 1);

    await tester.dragFrom(
      tester.getTopLeft(duesPage) + const Offset(180, 60),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    expect(repository.ensurePeriodCallCount, loadsBeforeResume + 2);

    recordPayment(10);
    router.pop();
    await tester.pumpAndSettle();
    expectAccountBalance(80);

    recordPayment(10);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expectAccountBalance(70);

    recordPayment(10);
    final homePage = find.byKey(const Key('residence-home-page'));
    await tester.dragFrom(
      tester.getTopLeft(homePage) + const Offset(180, 60),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    expectAccountBalance(60);
  });

  testWidgets('resident sees prepaid credit and the full last payment total', (
    tester,
  ) async {
    final now = DateTime.now();
    final currentPeriod = residenceDuesPeriodKey(now);
    final nextPeriod = residenceDuesPeriodKey(
      DateTime(now.year, now.month + 1),
    );
    final paidAt = DateTime(now.year, now.month, 10);
    final membersRepository = _FakeResidenceMembersRepository();
    final duesRepository = _FakeResidenceDuesRepository()
      ..overview = ResidenceDuesOverview(
        dues: [
          ResidenceDue(
            id: '${currentPeriod}_apartment-01',
            apartmentId: 'apartment-01',
            apartmentNumber: '01',
            periodKey: currentPeriod,
            amountDue: 150,
            amountPaid: 150,
            status: ResidenceDueStatus.paid,
          ),
          ResidenceDue(
            id: '${nextPeriod}_apartment-01',
            apartmentId: 'apartment-01',
            apartmentNumber: '01',
            periodKey: nextPeriod,
            amountDue: 150,
            amountPaid: 150,
            status: ResidenceDueStatus.paid,
          ),
        ],
        payments: [
          ResidenceDuePayment(
            id: 'payment-next',
            dueId: '${nextPeriod}_apartment-01',
            apartmentId: 'apartment-01',
            apartmentNumber: '01',
            amount: 150,
            paidAt: paidAt,
            note: '',
            recordedBy: 'test-user',
            paymentGroupId: 'payment-group-attachment',
            supportingDocument: 'receipt.pdf',
            attachmentStoragePath:
                'residences/test-residence/attachments/dues-payment-group-attachment/content',
            attachmentContentType: 'application/pdf',
            attachmentSizeBytes: 1024,
            createdAt: paidAt,
          ),
          ResidenceDuePayment(
            id: 'payment-current',
            dueId: '${currentPeriod}_apartment-01',
            apartmentId: 'apartment-01',
            apartmentNumber: '01',
            amount: 150,
            paidAt: paidAt,
            note: '',
            recordedBy: 'test-user',
            paymentGroupId: 'payment-group-attachment',
            supportingDocument: 'receipt.pdf',
            attachmentStoragePath:
                'residences/test-residence/attachments/dues-payment-group-attachment/content',
            attachmentContentType: 'application/pdf',
            attachmentSizeBytes: 1024,
            createdAt: paidAt,
          ),
        ],
      );

    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceDuesRepository: duesRepository,
      residenceMembersRepository: membersRepository,
      residenceContext: const ResidenceContext(
        residences: [
          UserResidence(
            id: 'test-residence',
            name: 'إقامة الاختبار',
            address: 'شارع الاختبار',
            city: '6141010',
            role: 'resident',
            apartmentId: 'apartment-01',
          ),
        ],
        activeResidenceId: 'test-residence',
        invitations: [],
      ),
    );
    await _enterResidence(tester);
    await tester.tap(find.text('الإقامة'));
    await tester.pumpAndSettle();

    expect(membersRepository.lastIncludeInvitations, isFalse);
    expect(
      find.descendant(
        of: find.byKey(const Key('residence-apartment-count')),
        matching: find.text('7'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('account-last-payment-total')),
        matching: find.text('300 د', findRichText: true),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('حالة الواجبات'));
    await tester.pumpAndSettle();
    final paymentChevron = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(
          const ValueKey('resident-payment-payment-group-attachment'),
        ),
        matching: find.byIcon(Icons.chevron_left_rounded),
      ),
    );
    expect(paymentChevron.textDirection, TextDirection.ltr);
    expect(
      find.descendant(
        of: find.byKey(const Key('dues-total-credit')),
        matching: find.text('150 د'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('dues-prepaid-months')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    final attachmentButton = find.byKey(
      const ValueKey('resident-payment-attachment-payment-group-attachment'),
    );
    await tester.ensureVisible(attachmentButton);
    expect(attachmentButton, findsOneWidget);
    expect(
      find.descendant(of: attachmentButton, matching: find.text('عرض المرفق')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: attachmentButton,
        matching: find.text(
          residenceTransactionAttachmentName('payment-group-attachment'),
        ),
      ),
      findsOneWidget,
    );
    expect(tester.getSize(attachmentButton).height, lessThan(36));
    await tester.tap(attachmentButton);
    await tester.pump();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('resident-payment-payment-group-attachment')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('payment-receipt-page')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('payment-receipt-card')),
        matching: find.text('300 د'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButtonIcon));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('subpage-back-button')));
    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('مالية الإقامة'));
    await tester.tap(find.text('مالية الإقامة'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-finances-page')), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('view-all-transactions-button')),
    );
    await tester.tap(find.byKey(const Key('view-all-transactions-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('finance-transactions-page')), findsOneWidget);
  });

  testWidgets('dues status loads three months at a time', (tester) async {
    final now = DateTime.now();
    final dues = [
      for (var index = 0; index < 7; index++)
        ResidenceDue(
          id:
              '${residenceDuesPeriodKey(DateTime(now.year, now.month - index))}'
              '_apartment-01',
          apartmentId: 'apartment-01',
          apartmentNumber: '01',
          periodKey: residenceDuesPeriodKey(
            DateTime(now.year, now.month - index),
          ),
          amountDue: 150,
          amountPaid: 150,
          status: ResidenceDueStatus.paid,
        ),
    ];
    final duesRepository = _FakeResidenceDuesRepository()
      ..overview = ResidenceDuesOverview(dues: dues, payments: const []);
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceDuesRepository: duesRepository,
      residenceContext: const ResidenceContext(
        residences: [
          UserResidence(
            id: 'test-residence',
            name: 'إقامة الاختبار',
            address: 'شارع الاختبار',
            city: '6141010',
            role: 'resident',
            apartmentId: 'apartment-01',
          ),
        ],
        activeResidenceId: 'test-residence',
        invitations: [],
      ),
    );
    await _enterResidence(tester);
    await tester.tap(find.text('الإقامة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حالة الواجبات'));
    await tester.pumpAndSettle();

    expect(find.byKey(ValueKey('resident-due-${dues[2].id}')), findsOneWidget);
    expect(find.byKey(ValueKey('resident-due-${dues[3].id}')), findsNothing);
    final showMore = find.byKey(const Key('show-more-dues'));
    expect(showMore, findsOneWidget);
    await tester.ensureVisible(showMore);
    await tester.tap(showMore);
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('resident-due-${dues[5].id}')), findsOneWidget);
    expect(find.byKey(ValueKey('resident-due-${dues.last.id}')), findsNothing);
    await tester.ensureVisible(showMore);
    await tester.tap(showMore);
    await tester.pumpAndSettle();
    expect(
      find.byKey(ValueKey('resident-due-${dues.last.id}')),
      findsOneWidget,
    );
    expect(showMore, findsNothing);
  });

  for (final openingPaid in [false, true]) {
    testWidgets(
      'management excludes opening balances from collections (paid: $openingPaid)',
      (tester) async {
        final repository = _FakeResidenceDuesRepository();
        final members = _FakeResidenceMembersRepository();
        final building = members.data.buildings.first;
        members.data = ResidenceMembersData(
          buildings: [
            ResidenceBuilding(
              id: building.id,
              nameAr: building.nameAr,
              nameEn: building.nameEn,
              floors: [building.floors.first],
            ),
          ],
          members: members.data.members,
        );
        final period = residenceDuesPeriodKey(DateTime.now());
        repository.overview = ResidenceDuesOverview(
          dues: [
            ResidenceDue(
              id: '${period}_apartment-01',
              apartmentId: 'apartment-01',
              apartmentNumber: '01',
              periodKey: period,
              amountDue: 150,
              amountPaid: openingPaid ? 150 : 0,
              status: openingPaid
                  ? ResidenceDueStatus.paid
                  : ResidenceDueStatus.unpaid,
            ),
            ...repository.overview.dues.where(
              (due) => due.apartmentId == 'apartment-02',
            ),
          ],
          payments: repository.overview.payments,
        );
        await _pumpApp(
          tester,
          size: const Size(390, 844),
          residenceDuesRepository: repository,
          residenceMembersRepository: members,
        );
        await _enterResidence(tester);
        await _openAdministration(tester);
        await tester.ensureVisible(find.byKey(const Key('manage-dues-link')));
        await tester.tap(find.byKey(const Key('manage-dues-link')));
        await tester.pumpAndSettle();

        void expectTotal(String key, int amount) {
          expect(
            find.descendant(
              of: find.byKey(Key('management-dues-$key')),
              matching: find.text('$amount د'),
            ),
            findsOneWidget,
          );
        }

        expectTotal('collected', 150);
        expectTotal('remaining', openingPaid ? 0 : 150);
        expectTotal('expected', openingPaid ? 150 : 300);

        // With no recorded payments, settled opening dues are still not cash.
        repository.overview = ResidenceDuesOverview(
          dues: repository.overview.dues,
          payments: const [],
        );
        final container = ProviderScope.containerOf(
          tester.element(find.byKey(const Key('dues-management-page'))),
        );
        container.invalidate(residenceDuesManagementProvider);
        await tester.pumpAndSettle();
        expectTotal('collected', 0);
        expectTotal('remaining', openingPaid ? 0 : 150);
        expectTotal('expected', openingPaid ? 0 : 150);
      },
    );
  }

  for (final allMonths in [false, true]) {
    testWidgets(
      'management exempts oldest dues and refreshes totals (all: $allMonths)',
      (tester) async {
        final repository = _FakeResidenceDuesRepository();
        final now = DateTime.now();
        final periods = [
          for (var offset = 0; offset < 3; offset++)
            residenceDuesPeriodKey(DateTime(now.year, now.month - offset)),
        ];
        repository.overview = ResidenceDuesOverview(
          dues: [
            for (final period in periods)
              ResidenceDue(
                id: '${period}_apartment-01',
                apartmentId: 'apartment-01',
                apartmentNumber: '01',
                periodKey: period,
                amountDue: 150,
                amountPaid: 0,
                status: ResidenceDueStatus.unpaid,
              ),
            ...repository.overview.dues.where(
              (due) => due.apartmentId != 'apartment-01',
            ),
          ],
          payments: repository.overview.payments,
        );
        await _pumpApp(
          tester,
          size: const Size(390, 844),
          residenceDuesRepository: repository,
        );
        await _enterResidence(tester);
        await _openAdministration(tester);
        await tester.ensureVisible(find.byKey(const Key('manage-dues-link')));
        await tester.tap(find.byKey(const Key('manage-dues-link')));
        await tester.pumpAndSettle();
        final container = ProviderScope.containerOf(
          tester.element(find.byType(DuesManagementPage)),
        );
        final before = await container.read(
          residenceDuesManagementProvider.future,
        );
        final remainingBefore = before.dues.fold<int>(
          0,
          (total, due) => total + due.remainingAmount,
        );
        await tester.tap(
          find.byKey(const ValueKey('open-periods-apartment-01')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('exempt-dues-apartment-01')),
        );
        await tester.pumpAndSettle();
        expect(find.text('إعفاء اشتراكات الشقة'), findsOneWidget);
        if (!allMonths) {
          await tester.tap(find.byType(DropdownButtonFormField<bool>));
          await tester.pumpAndSettle();
          await tester.tap(find.text('تحديد عدد الأشهر').last);
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const Key('exemption-month-count')),
            '4',
          );
          await tester.tap(find.byKey(const Key('confirm-dues-exemption')));
          await tester.pumpAndSettle();
          expect(
            find.text('أدخل عددًا صحيحًا بين 1 وعدد الأشهر غير المؤداة.'),
            findsOneWidget,
          );
          expect(repository.overview.dues.any((due) => due.isExempt), isFalse);
          await tester.enterText(
            find.byKey(const Key('exemption-month-count')),
            '٢',
          );
        }
        await tester.tap(find.byKey(const Key('confirm-dues-exemption')));
        await tester.pumpAndSettle();
        final exemptCount = allMonths ? 3 : 2;
        expect(find.text('معفى'), findsNWidgets(exemptCount));
        expect(
          repository.overview.dues
              .singleWhere((due) => due.id == '${periods.last}_apartment-01')
              .isExempt,
          isTrue,
        );
        expect(
          repository.overview.dues
              .singleWhere((due) => due.id == '${periods.first}_apartment-01')
              .isExempt,
          allMonths,
        );
        expect(repository.overview.payments, hasLength(1));
        final after = await container.read(
          residenceDuesManagementProvider.future,
        );
        expect(
          after.dues.fold<int>(0, (total, due) => total + due.remainingAmount),
          remainingBefore - exemptCount * 150,
        );
        await tester.tap(
          find.descendant(
            of: find.byKey(const Key('period-details-sheet')),
            matching: find.byIcon(Icons.close_rounded),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byKey(const Key('management-dues-remaining')),
            matching: find.text('${remainingBefore - exemptCount * 150} د'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('management allocates arrears first and prepays future months', (
    tester,
  ) async {
    final duesRepository = _FakeResidenceDuesRepository();
    final now = DateTime.now();
    final apartmentOnePeriods = [
      residenceDuesPeriodKey(DateTime(now.year, now.month - 2)),
      residenceDuesPeriodKey(DateTime(now.year, now.month - 1)),
      residenceDuesPeriodKey(now),
    ];
    duesRepository.overview = ResidenceDuesOverview(
      dues: [
        for (final periodKey in apartmentOnePeriods)
          ResidenceDue(
            id: '${periodKey}_apartment-01',
            apartmentId: 'apartment-01',
            apartmentNumber: '01',
            periodKey: periodKey,
            amountDue: 150,
            amountPaid: 0,
            status: ResidenceDueStatus.unpaid,
          ),
        ...duesRepository.overview.dues.where(
          (due) => due.apartmentId == 'apartment-02',
        ),
      ],
      payments: duesRepository.overview.payments,
    );
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceDuesRepository: duesRepository,
    );
    await _enterResidence(tester);
    await _openAdministration(tester);

    await tester.ensureVisible(find.byKey(const Key('manage-dues-link')));
    await tester.tap(find.byKey(const Key('manage-dues-link')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dues-management-page')), findsOneWidget);
    expect(find.byKey(const Key('title-only-subpage-header')), findsOneWidget);
    expect(
      find.text('أنشئ واجبات الشهر تلقائياً لكل شقة وسجّل الأداءات اليدوية.'),
      findsNothing,
    );
    expect(find.byKey(const Key('management-dues-expected')), findsOneWidget);
    expect(find.byKey(const Key('management-dues-collected')), findsOneWidget);
    expect(find.byKey(const Key('management-dues-remaining')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('share-management-payment-')),
      findsOneWidget,
    );
    final paymentRow = find.byKey(const ValueKey('management-payment-'));
    final paymentActions = find.byKey(
      const ValueKey('management-payment-actions-'),
    );
    expect(
      find.descendant(
        of: paymentRow,
        matching: find.byIcon(Icons.chevron_left_rounded),
      ),
      findsNothing,
    );
    expect(tester.widget<InkWell>(paymentRow).onTap, isNotNull);
    expect(tester.getSize(paymentActions).width, 80);
    final expectedCard = find.byKey(const Key('management-dues-expected'));
    final collectedCard = find.byKey(const Key('management-dues-collected'));
    final remainingCard = find.byKey(const Key('management-dues-remaining'));
    expect(tester.getSize(expectedCard).width, lessThan(130));
    expect(
      tester.getTopLeft(expectedCard).dy,
      tester.getTopLeft(collectedCard).dy,
    );
    expect(
      tester.getTopLeft(expectedCard).dy,
      tester.getTopLeft(remainingCard).dy,
    );
    tester.view.physicalSize = const Size(300, 844);
    await tester.pumpAndSettle();
    expect(tester.getSize(expectedCard).width, greaterThan(250));
    expect(
      tester.getTopLeft(collectedCard).dy,
      greaterThan(tester.getBottomLeft(expectedCard).dy),
    );
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.text('الأشهر غير المؤداة: 3'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('share-dues-reminder-apartment-01')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('open-periods-apartment-01')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('period-details-sheet')), findsOneWidget);
    expect(
      find.byKey(
        ValueKey('managed-due-${apartmentOnePeriods.first}_apartment-01'),
      ),
      findsOneWidget,
    );
    final shareReminder = find.byKey(
      const ValueKey('share-dues-reminder-apartment-01'),
    );
    expect(shareReminder, findsOneWidget);
    await tester.tap(shareReminder);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dues-reminder-share-dialog')), findsOneWidget);
    final reminderField = tester.widget<TextField>(
      find.byKey(const Key('dues-reminder-message-field')),
    );
    expect(reminderField.controller?.text, contains('إشعار بتأخر أداء'));
    expect(reminderField.controller?.text, contains('*إقامة الاختبار*'));
    expect(reminderField.controller?.text, isNot(contains('إقامة إقامة')));
    expect(reminderField.controller?.text, contains('*الشقة:* 01'));
    expect(reminderField.controller?.text, contains('450 د'));
    expect(reminderField.controller?.text, contains('تاريخ الإشعار'));
    expect(reminderField.controller?.text, contains('عبر تطبيق Darjar'));
    for (final periodKey in apartmentOnePeriods) {
      final parts = periodKey.split('-');
      expect(
        reminderField.controller?.text,
        contains(
          DarJarDateFormat.yMMMM(
            DateTime(int.parse(parts.first), int.parse(parts.last)),
            'ar',
          ),
        ),
      );
    }
    await tester.enterText(
      find.byKey(const Key('dues-reminder-message-field')),
      'نص إشعار معدل',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const Key('dues-reminder-message-field')),
          )
          .controller
          ?.text,
      'نص إشعار معدل',
    );
    await tester.tap(find.byKey(const Key('close-dues-reminder-share-dialog')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('period-details-sheet')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('record-payment-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('record-payment-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('record-payment-sheet')), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byKey(const Key('payment-amount-field')), findsNothing);
    await tester.tap(find.byKey(const Key('payment-apartment-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الشقة رقم 01').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('payment-amount-field')), findsOneWidget);
    expect(
      find.byKey(const Key('payment-supporting-document-field')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('select-payment-attachment-button')),
      findsOneWidget,
    );

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('payment-amount-field')),
        matching: find.byType(TextField),
      ),
      '500',
    );
    await tester.tap(find.byKey(const Key('save-payment-button')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'أدخل مبلغاً صحيحاً. يجب أن يساوي الجزء المدفوع مسبقاً قيمة شهر كامل أو عدة أشهر.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('record-payment-sheet')), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('payment-amount-field')),
        matching: find.byType(TextField),
      ),
      '750',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('payment-note-field')),
        matching: find.byType(TextField),
      ),
      'أداء نقدي',
    );
    tester
        .widget<DarJarButton>(find.byKey(const Key('save-payment-button')))
        .onPressed
        ?.call();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('تم تسجيل الأداء بنجاح.'), findsOneWidget);
    expect(
      find.byKey(const Key('payment-receipt-share-dialog')),
      findsOneWidget,
    );
    final sharedReceiptMessage = tester
        .widget<SelectableText>(
          find.descendant(
            of: find.byKey(const Key('payment-receipt-share-message')),
            matching: find.byType(SelectableText),
          ),
        )
        .data;
    expect(sharedReceiptMessage, contains('تم تسجيل أداء واجبات الإقامة'));
    expect(sharedReceiptMessage, contains('بقيمة 750 د'));
    expect(sharedReceiptMessage, contains('وصل الأداء:'));
    expect(sharedReceiptMessage, contains('https://darjar.app/r/'));
    await tester.tap(
      find.byKey(const Key('close-payment-receipt-share-dialog')),
    );
    await tester.pumpAndSettle();
    final apartmentOneDues = duesRepository.overview.dues
        .where((due) => due.apartmentId == 'apartment-01')
        .toList();
    expect(apartmentOneDues, hasLength(5));
    // The full recorded payment counts, including its two prepaid months.
    expect(
      find.descendant(
        of: find.byKey(const Key('management-dues-collected')),
        matching: find.text('900 د'),
      ),
      findsOneWidget,
    );
    expect(
      apartmentOneDues.every(
        (due) => due.amountPaid == 150 && due.status == ResidenceDueStatus.paid,
      ),
      isTrue,
    );
    expect(
      apartmentOneDues.map((due) => due.periodKey),
      containsAll([
        residenceDuesPeriodKey(DateTime(now.year, now.month + 1)),
        residenceDuesPeriodKey(DateTime(now.year, now.month + 2)),
      ]),
    );
    final apartmentOnePayments = duesRepository.overview.payments
        .where((payment) => payment.apartmentId == 'apartment-01')
        .toList();
    expect(apartmentOnePayments, hasLength(5));
    expect(
      apartmentOnePayments.map((payment) => payment.paymentGroupId).toSet(),
      hasLength(1),
    );
    expect(duesRepository.overview.payments.first.note, 'أداء نقدي');
    expect(
      find.descendant(
        of: find.byKey(
          ValueKey(
            'management-payment-${apartmentOnePayments.first.paymentGroupId}',
          ),
        ),
        matching: find.text('750 د'),
      ),
      findsOneWidget,
    );

    final paymentGroupId = apartmentOnePayments.first.paymentGroupId;
    final deletePayment = find.byKey(
      ValueKey('delete-management-payment-$paymentGroupId'),
    );
    await tester.ensureVisible(deletePayment);
    await tester.tap(deletePayment);
    await tester.pumpAndSettle();
    expect(find.text('حذف الأداء'), findsOneWidget);
    expect(
      find.textContaining('هل تريد حذف أداء الشقة رقم 01 بقيمة 750 د؟'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('confirm-delete-dues-payment')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(
      duesRepository.overview.payments.where(
        (payment) => payment.paymentGroupId == paymentGroupId,
      ),
      isEmpty,
    );
    final remainingApartmentOneDues = duesRepository.overview.dues
        .where((due) => due.apartmentId == 'apartment-01')
        .toList();
    expect(remainingApartmentOneDues, hasLength(3));
    expect(
      remainingApartmentOneDues.every(
        (due) => due.amountPaid == 0 && due.status == ResidenceDueStatus.unpaid,
      ),
      isTrue,
    );
  });

  testWidgets(
    'management excludes deleted apartments and their payment history',
    (tester) async {
      final membersRepository = _FakeResidenceMembersRepository();
      membersRepository.data = ResidenceMembersData(
        buildings: [
          for (final building in membersRepository.data.buildings)
            ResidenceBuilding(
              id: building.id,
              nameAr: building.nameAr,
              nameEn: building.nameEn,
              floors: [
                for (final floor in building.floors)
                  ResidenceFloor(
                    id: floor.id,
                    nameAr: floor.nameAr,
                    nameEn: floor.nameEn,
                    apartments: floor.apartments
                        .where((apartment) => apartment.id != 'apartment-02')
                        .toList(),
                  ),
              ],
            ),
        ],
        members: membersRepository.data.members,
      );

      await _pumpApp(
        tester,
        size: const Size(390, 844),
        residenceMembersRepository: membersRepository,
      );
      await _enterResidence(tester);
      await _openAdministration(tester);
      await tester.ensureVisible(find.byKey(const Key('manage-dues-link')));
      await tester.tap(find.byKey(const Key('manage-dues-link')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('managed-apartment-apartment-01')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('managed-apartment-apartment-02')),
        findsNothing,
      );
      expect(find.text('الشقة رقم 02'), findsNothing);

      await tester.tap(find.byKey(const Key('record-payment-button')));
      await tester.pumpAndSettle();
      final dropdown = tester.widget<DropdownButton<String>>(
        find.byType(DropdownButton<String>),
      );
      expect(
        dropdown.items?.map((item) => item.value),
        isNot(contains('apartment-02')),
      );
    },
  );

  testWidgets('residence management is hidden from regular residents', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceContext: const ResidenceContext(
        residences: [
          UserResidence(
            id: 'test-residence',
            name: 'إقامة الاختبار',
            address: 'شارع الاختبار',
            city: '6141010',
            role: 'resident',
            apartmentId: '',
          ),
        ],
        activeResidenceId: 'test-residence',
        invitations: [],
      ),
    );
    await _enterResidence(tester);
    expect(find.text('الإدارة'), findsNothing);
    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('residence-management-section')), findsNothing);
    expect(find.byKey(const Key('manage-residence-link')), findsNothing);
    expect(find.byKey(const Key('manage-documents-link')), findsNothing);
    expect(find.byKey(const Key('reset-residence-button')), findsNothing);
  });

  for (final (mode, selfAppointment, changing) in [
    ('sole resident appointing themselves', true, false),
    ('creator appointing another resident', false, false),
    ('president transferring to another resident', false, true),
  ]) {
    testWidgets('residence presidency: $mode', (tester) async {
      ResidenceContext residenceContext({
        required String role,
        bool awaiting = false,
        String? presidentId,
      }) => ResidenceContext(
        residences: [
          UserResidence(
            id: 'test-residence',
            name: 'إقامة الاختبار',
            address: 'شارع الاختبار',
            city: '6141010',
            role: role,
            apartmentId: 'apartment-12',
            isCreatorAwaitingPresident: awaiting,
            presidentId: presidentId,
          ),
        ],
        activeResidenceId: 'test-residence',
      );

      final contextData = residenceContext(
        role: changing ? 'president' : 'resident',
        awaiting: !changing,
        presidentId: changing ? 'test-user' : null,
      );
      final contextRepository = _FakeResidenceContextRepository();
      final membersRepository = _FakeResidenceMembersRepository()
        ..data = ResidenceMembersData(
          buildings: _FakeResidenceMembersRepository.initialData.buildings,
          members: [
            ResidenceMember(
              id: 'test-user',
              name: 'يوسف العلوي',
              phone: '+212 6 12 34 56 78',
              role: changing
                  ? ResidenceMemberRole.president
                  : ResidenceMemberRole.resident,
              apartmentId: 'apartment-12',
            ),
            if (!selfAppointment)
              _FakeResidenceMembersRepository.initialData.members.last,
            if (!selfAppointment && !changing)
              for (var index = 0; index < 7; index++)
                ResidenceMember(
                  id: 'joined-$index',
                  name: 'ساكن $index',
                  phone: '',
                  role: ResidenceMemberRole.resident,
                ),
          ],
          pendingInvitations: const [
            ResidencePendingInvitation(
              id: 'pending',
              name: 'جار مدعو',
              phone: '+212600000002',
              apartmentId: 'apartment-01',
            ),
          ],
        )
        ..onPresidencyTransferred = (id) {
          contextRepository.context = residenceContext(
            role: id == 'test-user' ? 'president' : 'resident',
            presidentId: id,
          );
        };

      await _pumpApp(
        tester,
        size: const Size(390, 844),
        residenceContextRepository: contextRepository,
        residenceContext: contextData,
        loadResidenceContext: true,
        residenceMembersRepository: membersRepository,
      );
      await _enterResidence(tester);
      await _openAdministration(tester);
      await tester.tap(find.byKey(const Key('manage-residence-link')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          changing ? 'يوسف العلوي' : 'لم يتم تعيين رئيس لهذه الإقامة بعد',
        ),
        findsOneWidget,
      );
      final changeAction = find.byKey(const Key('change-residence-president'));
      void expectChangeActionBesideName() {
        final button = tester.widget<TextButton>(changeAction);
        final label = button.child! as Text;
        expect(label.data, 'تغيير الرئيس');
        expect(label.style?.decoration, TextDecoration.none);
        final action = tester.getTopLeft(changeAction);
        final name = tester.getTopLeft(find.text('يوسف العلوي'));
        expect(action.dx, lessThan(name.dx));
        expect(action.dy, closeTo(name.dy, 1));
      }

      final presidentLink = changing
          ? changeAction
          : find.byKey(const Key('residence-president-link'));
      await tester.ensureVisible(presidentLink);
      if (changing) {
        expectChangeActionBesideName();
      } else {
        final button = tester.widget<FilledButton>(presidentLink);
        expect((button.child! as Text).data, 'تعيين الرئيس');
      }
      final bankAccount = find.byKey(
        const Key('management-bank-account-field'),
      );
      final bankField = find.descendant(
        of: bankAccount,
        matching: find.byType(TextField),
      );
      final originalAccount = tester
          .widget<TextField>(bankField)
          .controller!
          .text;
      await tester.tap(presidentLink);
      await tester.pumpAndSettle();

      if (changing) {
        expectChangeActionBesideName();
        expect(find.text('يوسف العلوي'), findsOneWidget);
        expect(find.text('الشقة 12'), findsOneWidget);
      } else {
        expect(
          find.text('لم يتم تعيين رئيس لهذه الإقامة بعد.'),
          findsOneWidget,
        );
      }

      final start = find.text(changing ? 'تغيير الرئيس' : 'تعيين الرئيس');
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(find.text('أنت'), findsOneWidget);
      expect(find.text('جار مدعو'), findsNothing);
      if (changing) {
        final current = find.ancestor(
          of: find.text('الرئيس الحالي'),
          matching: find.byType(ListTile),
        );
        expect(tester.widget<ListTile>(current).onTap, isNull);
      }
      if (!selfAppointment && !changing) {
        await tester.tap(find.text('دعوة السكان'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('group-invitation-page')), findsOneWidget);
        await tester.tap(find.byKey(const Key('subpage-back-button')));
        await tester.pumpAndSettle();
        await tester.tap(start);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'كريم');
        await tester.pumpAndSettle();
        expect(find.text('يوسف العلوي'), findsNothing);
      }
      if (!selfAppointment) {
        await tester.tap(find.text('كريم التازي'));
        await tester.pumpAndSettle();
      }
      await tester.tap(
        find.text(selfAppointment ? 'تعيين نفسي رئيسًا' : 'متابعة'),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          changing ? 'من يوسف العلوي إلى كريم التازي' : 'ستصبح رئيسًا',
        ),
        selfAppointment || changing ? findsOneWidget : findsNothing,
      );
      if (!selfAppointment && !changing) {
        expect(find.textContaining('سيصبح كريم التازي رئيسًا'), findsOneWidget);
      }

      if (selfAppointment) {
        await tester.tap(find.text('إلغاء'));
        await tester.pumpAndSettle();
        expect(membersRepository.presidencyTransferCount, 0);
        await tester.tap(start);
        await tester.pumpAndSettle();
        await tester.tap(find.text('تعيين نفسي رئيسًا'));
        await tester.pumpAndSettle();
      }
      final confirmText = selfAppointment
          ? 'تولي الرئاسة'
          : changing
          ? 'تأكيد تغيير الرئيس'
          : 'تأكيد التعيين';
      expect(membersRepository.presidencyTransferCount, 0);
      await tester.tap(find.text(confirmText));
      await tester.pumpAndSettle();
      expect(membersRepository.presidencyTransferCount, 1);
      expect(
        membersRepository.data.members
            .where((member) => member.role == ResidenceMemberRole.president)
            .single
            .id,
        selfAppointment ? 'test-user' : 'member-karim',
      );
      expect(
        find.byKey(const Key('residence-president-page')),
        selfAppointment ? findsOneWidget : findsNothing,
      );
      if (selfAppointment) {
        expect(find.text('يوسف العلوي'), findsOneWidget);
        expect(find.text('تم تعيين رئيس الإقامة.'), findsOneWidget);
        await tester.tap(find.byKey(const Key('subpage-back-button')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('management-information-section')),
          findsOneWidget,
        );
        expect(find.text('يوسف العلوي'), findsOneWidget);
        expect(find.text('تغيير الرئيس'), findsOneWidget);
        expect(find.text('لم يتم تعيين رئيس لهذه الإقامة بعد'), findsNothing);
        expect(
          tester.widget<TextField>(bankField).controller!.text,
          originalAccount,
        );
      } else {
        expect(find.text('تغيير الرئيس'), findsNothing);
        expect(find.text('الإدارة'), findsNothing);
      }
    });
  }

  for (final (presidentId, includeProfile, expectedMessage) in [
    ('other-president', true, 'نادية أمين'),
    ('other-president', false, 'بيانات رئيس الإقامة غير متاحة مؤقتًا.'),
    (null, false, 'لم يتم تعيين رئيس لهذه الإقامة بعد'),
  ]) {
    testWidgets('management information shows $expectedMessage to a delegate', (
      tester,
    ) async {
      final members = _FakeResidenceMembersRepository()
        ..data = ResidenceMembersData(
          buildings: _FakeResidenceMembersRepository.initialData.buildings,
          members: [
            if (includeProfile)
              const ResidenceMember(
                id: 'other-president',
                name: 'نادية أمين',
                phone: '+212600000002',
                role: ResidenceMemberRole.president,
              ),
          ],
        );
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        residenceMembersRepository: members,
        residenceContext: ResidenceContext(
          residences: [
            UserResidence(
              id: 'test-residence',
              name: 'إقامة الاختبار',
              address: 'شارع الاختبار',
              city: '6141010',
              role: 'resident',
              hasPresidentPermissions: true,
              apartmentId: '',
              presidentId: presidentId,
            ),
          ],
          activeResidenceId: 'test-residence',
        ),
      );
      await _enterResidence(tester);
      await _openAdministration(tester);
      await tester.tap(find.byKey(const Key('manage-residence-link')));
      await tester.pumpAndSettle();

      expect(find.text(expectedMessage), findsOneWidget);
      expect(find.byKey(const Key('residence-president-link')), findsNothing);
      expect(find.byKey(const Key('change-residence-president')), findsNothing);
      if (presidentId != null) {
        expect(find.text('لم يتم تعيين رئيس لهذه الإقامة بعد'), findsNothing);
      }
      expect(
        find.byKey(const Key('management-bank-account-field')),
        findsOneWidget,
      );
    });
  }

  testWidgets('residence creator can edit settings and prepare apartments', (
    tester,
  ) async {
    final membersRepository = _FakeResidenceMembersRepository();
    final settingsRepository = _FakeResidenceSettingsRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceMembersRepository: membersRepository,
      residenceSettingsRepository: settingsRepository,
      residenceContext: const ResidenceContext(
        residences: [
          UserResidence(
            id: 'test-residence',
            name: 'إقامة الاختبار',
            address: 'شارع الاختبار',
            city: '6141010',
            role: 'resident',
            apartmentId: '',
            isCreatorAwaitingPresident: true,
          ),
        ],
        activeResidenceId: 'test-residence',
      ),
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    expect(find.text('إقامتك بانتظار تعيين رئيس'), findsOneWidget);
    expect(
      find.textContaining(
        'يمكنك البدء بإضافة الشقق والسكان ودعوة جيرانك. لتفعيل بقية أدوات الإدارة والمالية، يجب',
      ),
      findsOneWidget,
    );
    ListTile managementTile(String key) => tester.widget<ListTile>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(ListTile),
      ),
    );
    for (final link in [
      'manage-dues-link',
      'manage-finances-link',
      'manage-reports-link',
      'manage-general-assemblies-link',
      'manage-documents-link',
    ]) {
      final tile = managementTile(link);
      expect(tile.enabled, isFalse, reason: link);
      expect(tile.onTap, isNull, reason: link);
    }
    final apartments = find.byKey(const Key('manage-apartments-link'));
    expect(managementTile('manage-apartments-link').enabled, isTrue);
    final settings = find.byKey(const Key('manage-residence-link'));
    expect(managementTile('manage-residence-link').enabled, isTrue);

    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-settings-page')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('residence-name-field')),
      'إقامة الياسمين',
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const Key('save-residence-settings-button')).hitTestable(),
    );
    await tester.pumpAndSettle();
    expect(settingsRepository.settings.name, 'إقامة الياسمين');
    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();

    expect(find.text('تعيين رئيس الإقامة'), findsNothing);
    await tester.tap(find.text('تعيين رئيس للإقامة'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residence-president-page')), findsOneWidget);
    expect(find.text('رئيس الإقامة'), findsWidgets);
    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();

    final router = GoRouter.of(tester.element(apartments));
    router.go(AppRoutes.manageFinances);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('residence-administration-page')),
      findsOneWidget,
    );

    await tester.ensureVisible(apartments);
    await tester.tap(apartments);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-apartment-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-apartment-number-field')),
      '999',
    );
    expect(
      find.byKey(const Key('apartment-dues-tracking-field')),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('confirm-add-apartment-button')));
    await tester.pumpAndSettle();
    expect(
      membersRepository.data.apartments
          .singleWhere((apartment) => apartment.number == '999')
          .duesTrackingStatus,
      ResidenceDuesTrackingStatus.notStarted,
    );
    await tester.tap(find.text('السكان').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('group-invitation-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('group-invitation-page')), findsOneWidget);
  });

  testWidgets(
    'residence management is visible with delegated president permissions',
    (tester) async {
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        residenceContext: const ResidenceContext(
          residences: [
            UserResidence(
              id: 'test-residence',
              name: 'إقامة الاختبار',
              address: 'شارع الاختبار',
              city: '6141010',
              role: 'resident',
              apartmentId: '',
              hasPresidentPermissions: true,
            ),
          ],
          activeResidenceId: 'test-residence',
          invitations: [],
        ),
      );
      await _enterResidence(tester);

      expect(find.text('الإدارة'), findsOneWidget);
      await tester.tap(find.byKey(const Key('profile-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile-page')), findsOneWidget);
      expect(
        find.byKey(const Key('residence-management-section')),
        findsNothing,
      );
      expect(find.byKey(const Key('manage-residence-link')), findsNothing);
      await tester.tap(find.byKey(const Key('subpage-back-button')));
      await tester.pumpAndSettle();
      await _openAdministration(tester);

      expect(
        find.byKey(const Key('residence-management-section')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('manage-residence-link')), findsOneWidget);
      expect(find.byKey(const Key('reset-residence-button')), findsNothing);
    },
  );

  for (final awaitingPresident in [true, false]) {
    testWidgets(
      'eligible creator sees standalone deletion in administration (awaiting president: $awaitingPresident)',
      (tester) async {
        await _pumpApp(
          tester,
          size: const Size(390, 844),
          initialLocation: AppRoutes.residence,
          canDeleteResidence: true,
          residenceContext: ResidenceContext(
            activeResidenceId: 'test-residence',
            residences: [
              UserResidence(
                id: 'test-residence',
                name: 'إقامة الاختبار',
                address: '',
                city: '6141010',
                role: 'resident',
                apartmentId: '',
                createdBy: 'test-user',
                isCreatorAwaitingPresident: awaitingPresident,
              ),
            ],
          ),
        );

        final deletion = find.byKey(const Key('delete-residence-row'));
        expect(find.byKey(const Key('residence-home-page')), findsOneWidget);
        expect(deletion, findsNothing);
        await _openAdministration(tester);

        final card = find.byKey(const Key('residence-reset-and-deletion-card'));
        expect(find.descendant(of: card, matching: deletion), findsOneWidget);
        expect(find.byKey(const Key('reset-residence-button')), findsNothing);
        if (!awaitingPresident) {
          expect(
            find.byKey(const Key('residence-management-section')),
            findsNothing,
          );
          GoRouter.of(tester.element(card)).go(AppRoutes.manageFinances);
          await tester.pumpAndSettle();
          expect(deletion, findsOneWidget);
          expect(find.byKey(const Key('manage-finances-link')), findsNothing);
        }
      },
    );
  }

  testWidgets(
    'president reset moves to management and account stays standard',
    (tester) async {
      await _pumpApp(tester, size: const Size(390, 844));
      await _enterResidence(tester);
      await tester.tap(find.byKey(const Key('profile-button')));
      await tester.pumpAndSettle();

      final signOut = find.byKey(const Key('sign-out-button'));
      expect(signOut, findsOneWidget);
      expect(find.byKey(const Key('reset-residence-button')), findsNothing);

      await tester.tap(find.byKey(const Key('subpage-back-button')));
      await tester.pumpAndSettle();
      await _openAdministration(tester);
      final reset = find.byKey(const Key('reset-residence-button'));
      await tester.ensureVisible(reset);
      expect(reset, findsOneWidget);
      expect(find.byKey(const Key('sign-out-button')), findsNothing);

      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('reset-residence-confirmation-dialog')),
        findsOneWidget,
      );
      expect(find.text('إعادة ضبط الإقامة؟'), findsOneWidget);
      expect(find.textContaining('ستؤرشف جميع المنشورات'), findsOneWidget);
    },
  );

  testWidgets('residence management links are visible and navigate', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await _enterResidence(tester);
    await _openAdministration(tester);

    expect(
      find.byKey(const Key('residence-management-section')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.settings_rounded), findsOneWidget);
    expect(find.byIcon(Icons.admin_panel_settings_rounded), findsNothing);
    expect(find.text('الإدارة'), findsWidgets);
    expect(find.text('إدارة الشقق وتوزيع السكان داخل الإقامة'), findsOneWidget);
    expect(find.byKey(const Key('manage-projects-link')), findsNothing);
    expect(
      find.text('هيكلة الإقامة، معلومات الإقامة، قيمة الاشتراك'),
      findsOneWidget,
    );
    expect(find.text('إعدادات الإقامة'), findsOneWidget);

    final residenceLink = find.byKey(const Key('manage-residence-link'));
    final apartmentsLink = find.byKey(const Key('manage-apartments-link'));
    expect(
      tester.getTopLeft(residenceLink).dy,
      lessThan(tester.getTopLeft(apartmentsLink).dy),
    );

    final chevrons = find.descendant(
      of: find.byKey(const Key('residence-management-section')),
      matching: find.byIcon(Icons.chevron_left_rounded),
    );
    expect(chevrons, findsNWidgets(7));
    for (final icon in tester.widgetList<Icon>(chevrons)) {
      expect(icon.textDirection, TextDirection.ltr);
    }

    for (final navigation in [
      (link: 'manage-residence-link', page: 'residence-settings-page'),
      (link: 'manage-apartments-link', page: 'apartments-management-page'),
      (link: 'manage-dues-link', page: 'dues-management-page'),
      (link: 'manage-finances-link', page: 'finance-management-page'),
      (link: 'manage-reports-link', page: 'residence-reports-page'),
      (link: 'manage-documents-link', page: 'documents-management-page'),
      (link: 'manage-general-assemblies-link', page: 'general-assemblies-page'),
    ]) {
      await tester.ensureVisible(find.byKey(Key(navigation.link)));
      await tester.tap(find.byKey(Key(navigation.link)));
      await tester.pumpAndSettle();
      expect(find.byKey(Key(navigation.page)), findsOneWidget);
      expect(find.byIcon(Icons.settings_rounded), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.home_rounded), findsNothing);
      await tester.tap(find.byKey(const Key('subpage-back-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('residence-administration-page')),
        findsOneWidget,
      );
    }
  });

  testWidgets('management uploads, renames, and deletes residence documents', (
    tester,
  ) async {
    final uploadBarrier = Completer<void>();
    final documentsRepository = _FakeResidenceDocumentsRepository(
      uploadBarrier: uploadBarrier,
    );
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceDocumentsRepository: documentsRepository,
      residenceDocumentPicker: () async => XFile.fromData(
        Uint8List.fromList([1, 2, 3, 4]),
        mimeType: 'application/pdf',
        name: 'budget.pdf',
      ),
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    await tester.ensureVisible(find.byKey(const Key('manage-documents-link')));
    await tester.tap(find.byKey(const Key('manage-documents-link')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('documents-management-page')), findsOneWidget);
    expect(find.text('القانون الداخلي'), findsOneWidget);

    await tester.tap(find.byKey(const Key('upload-residence-document-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('document-title-field')),
      'ميزانية 2026',
    );
    await tester.tap(find.byKey(const Key('select-document-file-button')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('submit-document-upload-button')),
    );
    await tester.tap(find.byKey(const Key('submit-document-upload-button')));
    await tester.pump();

    expect(
      find.byKey(const Key('document-upload-progress-card')),
      findsOneWidget,
    );
    expect(find.text('50%'), findsOneWidget);

    uploadBarrier.complete();
    await tester.pumpAndSettle();

    expect(documentsRepository.documents.first.title, 'ميزانية 2026');
    final uploadedId = documentsRepository.documents.first.id;
    expect(
      find.byKey(ValueKey('residence-document-$uploadedId')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(ValueKey('edit-residence-document-$uploadedId')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('edit-document-title-field')),
      'الميزانية السنوية 2026',
    );
    await tester.tap(find.byKey(const Key('save-document-title-button')));
    await tester.pumpAndSettle();
    expect(documentsRepository.documents.first.title, 'الميزانية السنوية 2026');

    await tester.tap(
      find.byKey(ValueKey('delete-residence-document-$uploadedId')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-document-button')));
    await tester.pumpAndSettle();
    expect(
      documentsRepository.documents.any(
        (document) => document.id == uploadedId,
      ),
      isFalse,
    );
  });

  testWidgets('management records, edits, and deletes manual finances', (
    tester,
  ) async {
    final financeRepository = _FakeResidenceFinanceRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceFinanceRepository: financeRepository,
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    await tester.ensureVisible(find.byKey(const Key('manage-finances-link')));
    await tester.tap(find.byKey(const Key('manage-finances-link')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('finance-management-page')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('edit-finance-transaction-dues-july')),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('add-finance-transaction-button')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Material>(find.byKey(const Key('finance-transaction-sheet')))
          .color,
      AppColors.surface,
    );
    await tester.tap(find.byKey(const Key('finance-transaction-type-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مداخيل').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('finance-supporting-document-field')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('select-finance-attachment-button')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const Key('finance-transaction-name-field')),
      'كراء موقف إضافي',
    );
    await tester.enterText(
      find.byKey(const Key('finance-transaction-amount-field')),
      '300,50',
    );
    await tester.ensureVisible(
      find.byKey(const Key('save-finance-transaction-button')),
    );
    final saveBarrier = Completer<void>();
    final reloadBarrier = Completer<void>();
    financeRepository.addTransactionBarrier = saveBarrier.future;
    financeRepository.loadBarrier = reloadBarrier.future;
    final saveButton = find.byKey(const Key('save-finance-transaction-button'));
    final submit = tester.widget<DarJarButton>(saveButton).onPressed!;
    submit();
    submit();
    await tester.pump();

    final savingIndicator = find.descendant(
      of: find.byKey(const Key('finance-transaction-sheet')),
      matching: find.byType(LinearProgressIndicator),
    );
    expect(savingIndicator, findsOneWidget);
    expect(tester.widget<DarJarButton>(saveButton).onPressed, isNull);

    saveBarrier.complete();
    await tester.pump();
    expect(savingIndicator, findsOneWidget);
    expect(
      financeRepository.transactions.where(
        (transaction) => transaction.name == 'كراء موقف إضافي',
      ),
      hasLength(1),
    );

    reloadBarrier.complete();
    await tester.pumpAndSettle();
    expect(savingIndicator, findsNothing);
    expect(find.byKey(const Key('finance-transaction-sheet')), findsNothing);

    expect(
      financeRepository.transactions.any(
        (transaction) =>
            transaction.name == 'كراء موقف إضافي' &&
            transaction.type == ResidenceTransactionType.income &&
            transaction.amount == 300.5,
      ),
      isTrue,
    );
    expect(
      find.byKey(const ValueKey('managed-finance-transaction-manual-1')),
      findsOneWidget,
    );

    final editManualTransactionButton = find.byKey(
      const ValueKey('edit-finance-transaction-manual-1'),
    );
    await tester.ensureVisible(editManualTransactionButton);
    await tester.tap(editManualTransactionButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('finance-transaction-name-field')),
      'كراء موقف',
    );
    await tester.ensureVisible(
      find.byKey(const Key('save-finance-transaction-button')),
    );
    tester
        .widget<DarJarButton>(
          find.byKey(const Key('save-finance-transaction-button')),
        )
        .onPressed
        ?.call();
    await tester.pumpAndSettle();
    expect(
      financeRepository.transactions
          .singleWhere((transaction) => transaction.id == 'manual-1')
          .name,
      'كراء موقف',
    );

    final deleteManualTransactionButton = find.byKey(
      const ValueKey('delete-finance-transaction-manual-1'),
    );
    await tester.ensureVisible(deleteManualTransactionButton);
    await tester.tap(deleteManualTransactionButton);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('confirm-delete-finance-transaction')),
    );
    await tester.pumpAndSettle();
    expect(
      financeRepository.transactions.any(
        (transaction) => transaction.id == 'manual-1',
      ),
      isFalse,
    );

    await tester.tap(find.byKey(const Key('add-finance-transaction-button')));
    await tester.pumpAndSettle();
    expect(
      tester
          .state<FormFieldState<ResidenceTransactionType>>(
            find.byKey(const Key('finance-transaction-type-field')),
          )
          .value,
      ResidenceTransactionType.expense,
    );
    expect(
      tester
          .state<FormFieldState<ResidenceExpenseCategory>>(
            find.byKey(const Key('finance-expense-category-field')),
          )
          .value,
      ResidenceExpenseCategory.maintenance,
    );
    expect(
      find.byKey(const Key('finance-transaction-name-field')),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('finance-expense-category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مصروف مخصص').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('finance-transaction-name-field')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const Key('finance-transaction-name-field')),
      'تهيئة الحديقة',
    );
    await tester.enterText(
      find.byKey(const Key('finance-transaction-amount-field')),
      '120',
    );
    tester
        .widget<DarJarButton>(
          find.byKey(const Key('save-finance-transaction-button')),
        )
        .onPressed
        ?.call();
    await tester.pumpAndSettle();
    expect(
      financeRepository.transactions.any(
        (transaction) =>
            transaction.name == 'تهيئة الحديقة' &&
            transaction.type == ResidenceTransactionType.expense &&
            transaction.expenseCategory == ResidenceExpenseCategory.custom,
      ),
      isTrue,
    );
  });

  testWidgets('management records an opening balance as an adjustment', (
    tester,
  ) async {
    final financeRepository = _FakeResidenceFinanceRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceFinanceRepository: financeRepository,
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    await tester.ensureVisible(find.byKey(const Key('manage-finances-link')));
    await tester.tap(find.byKey(const Key('manage-finances-link')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('opening-balance-alert')), findsOneWidget);
    await tester.tap(find.byKey(const Key('enter-opening-balance-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('opening-balance-amount-field')),
      '1000٫50',
    );
    await tester.tap(find.byKey(const Key('save-opening-balance-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('opening-balance-alert')), findsNothing);
    expect(
      financeRepository.transactions
          .singleWhere((transaction) => transaction.isOpeningBalance)
          .amount,
      1000.5,
    );
    final finances = await financeRepository.load(
      'test-residence',
      activeTrackedApartmentIds: const {},
    );
    expect(finances.totalIncome, 200);
    expect(finances.currentBalance, 1120.5);

    final deleteOpeningBalanceButton = find.byKey(
      const ValueKey('delete-finance-transaction-opening-balance'),
    );
    await tester.ensureVisible(deleteOpeningBalanceButton);
    await tester.tap(deleteOpeningBalanceButton);
    await tester.pumpAndSettle();
    expect(find.text('حذف الرصيد الافتتاحي'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-delete-opening-balance')));
    await tester.pumpAndSettle();

    expect(
      financeRepository.transactions.any(
        (transaction) => transaction.isOpeningBalance,
      ),
      isFalse,
    );
    expect(find.byKey(const Key('opening-balance-alert')), findsOneWidget);
    expect(find.text('لم يتم إدخال الرصيد الافتتاحي'), findsOneWidget);
    final financesAfterDeletion = await financeRepository.load(
      'test-residence',
      activeTrackedApartmentIds: const {},
    );
    expect(financesAfterDeletion.currentBalance, 120);
  });

  testWidgets(
    'residence settings manage details, structure, and subscription',
    (tester) async {
      final authRepository = _FakeAuthRepository();
      final settingsRepository = _FakeResidenceSettingsRepository();
      await _pumpApp(
        tester,
        size: const Size(390, 844),
        authRepository: authRepository,
        residenceSettingsRepository: settingsRepository,
      );
      await _enterResidence(tester);
      await _openAdministration(tester);
      await tester.ensureVisible(
        find.byKey(const Key('manage-residence-link')),
      );
      await tester.tap(find.byKey(const Key('manage-residence-link')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('residence-settings-page')), findsOneWidget);
      expect(
        find.byKey(const Key('residence-information-section')),
        findsOneWidget,
      );
      final residenceIdValue = find.byKey(const Key('residence-id-field'));
      expect(residenceIdValue, findsOneWidget);
      expect(
        find.descendant(of: residenceIdValue, matching: find.byType(TextField)),
        findsNothing,
      );
      expect(find.text('معرّف الإقامة'), findsOneWidget);
      expect(find.textContaining('للقراءة فقط'), findsNothing);
      expect(find.text('48273165'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('residence-id-value')))
            .textDirection,
        TextDirection.rtl,
      );
      final copyResidenceIdButton = find.byKey(
        const Key('copy-residence-id-button'),
      );
      expect(copyResidenceIdButton, findsOneWidget);
      expect(
        tester.getSize(copyResidenceIdButton).height,
        tester.getSize(residenceIdValue).height,
      );
      String? copiedResidenceId;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedResidenceId =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        },
      );
      await tester.tap(copyResidenceIdButton);
      await tester.pumpAndSettle();
      expect(copiedResidenceId, '48273165');
      expect(find.text('تم نسخ معرّف الإقامة.'), findsOneWidget);
      ScaffoldMessenger.of(
        tester.element(copyResidenceIdButton),
      ).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('settings-residence-city-field')),
        findsOneWidget,
      );
      expect(find.text('الدار البيضاء'), findsOneWidget);
      expect(
        find.byKey(const Key('select-residence-image-button')),
        findsOneWidget,
      );
      expect(
        find.text('يفضّل اختيار صورة مربعة للحصول على أفضل عرض.'),
        findsOneWidget,
      );
      expect(find.text('اختياري، ويمكن تغييره في أي وقت.'), findsNothing);
      expect(
        find.byKey(const Key('residence-structure-section')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('management-information-section')),
        findsOneWidget,
      );
      for (final width in [390.0, 1440.0]) {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        final information = find.byKey(
          const Key('residence-information-section'),
        );
        final structure = find.byKey(const Key('residence-structure-section'));
        final management = find.byKey(
          const Key('management-information-section'),
        );
        expect(
          tester.getTopLeft(structure).dy,
          greaterThan(tester.getBottomLeft(information).dy),
        );
        expect(
          tester.getTopLeft(management).dy,
          greaterThan(tester.getBottomLeft(structure).dy),
        );
      }
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      for (final fieldKey in [
        'management-organization-field',
        'management-phone-field',
      ]) {
        expect(find.byKey(Key(fieldKey)), findsNothing);
      }
      for (final fieldKey in [
        'management-bank-name-field',
        'management-bank-account-field',
      ]) {
        expect(find.byKey(Key(fieldKey)), findsOneWidget);
      }
      final managementSection = find.byKey(
        const Key('management-information-section'),
      );
      expect(
        find.descendant(
          of: managementSection,
          matching: find.text('يوسف العلوي'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: managementSection, matching: find.text('الشقة 12')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: managementSection,
          matching: find.text(
            formatPhoneNumberForDisplay('+212 6 12 34 56 78'),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: managementSection,
          matching: find.byType(DarJarUserAvatar),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: managementSection,
          matching: find.text('أمين المريني'),
        ),
        findsNothing,
      );
      expect(
        find.byKey(const Key('residence-subscription-section')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('default-subscription-amount-field')),
                matching: find.byType(TextField),
              ),
            )
            .controller
            ?.text,
        '150',
      );
      expect(find.byKey(const Key('sticky-save-bar')), findsOneWidget);
      expect(
        find.byKey(const Key('save-residence-settings-button')).hitTestable(),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.descendant(
                of: find.byKey(const Key('save-residence-settings-button')),
                matching: find.byType(FilledButton),
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(
        find.byKey(const Key('establishment-year-field')),
        '20ab25',
      );
      await tester.pump();
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('establishment-year-field')),
                matching: find.byType(TextField),
              ),
            )
            .controller
            ?.text,
        '2025',
      );
      expect(
        tester
            .widget<FilledButton>(
              find.descendant(
                of: find.byKey(const Key('save-residence-settings-button')),
                matching: find.byType(FilledButton),
              ),
            )
            .onPressed,
        isNotNull,
      );

      await tester.ensureVisible(find.byKey(const Key('add-building-button')));
      await tester.tap(find.byKey(const Key('add-building-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('building-editor-dialog')), findsOneWidget);
      final buildingDialog = tester.widget<AlertDialog>(
        find.byKey(const Key('building-editor-dialog')),
      );
      expect(buildingDialog.backgroundColor, AppColors.surface);
      expect(buildingDialog.surfaceTintColor, Colors.transparent);
      expect(find.text('مثال: جناح أ'), findsOneWidget);
      final floorField = find.byKey(const Key('building-floor-count-field'));
      final decreaseFloors = find.ancestor(
        of: find.byTooltip('إنقاص عدد الطوابق'),
        matching: find.byType(IconButton),
      );
      final increaseFloors = find.byTooltip('زيادة عدد الطوابق');
      String floorCountText() =>
          tester.widget<TextField>(floorField).controller!.text;

      expect(Directionality.of(tester.element(floorField)), TextDirection.rtl);
      expect(floorCountText(), '0');
      expect(tester.widget<IconButton>(decreaseFloors).onPressed, isNull);
      await tester.tap(increaseFloors);
      await tester.pumpAndSettle();
      expect(floorCountText(), '1');
      await tester.tap(decreaseFloors);
      await tester.pumpAndSettle();
      expect(floorCountText(), '0');
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.tap(find.byKey(const Key('confirm-building-button')));
      await tester.pumpAndSettle();
      expect(find.text('أدخل اسم المبنى وعدد طوابق صحيحاً.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('building-name-field')),
        'المبنى B',
      );
      await tester.enterText(floorField, '٤ طوابق');
      await tester.pumpAndSettle();
      expect(floorCountText(), '٤');
      await tester.tap(increaseFloors);
      await tester.pumpAndSettle();
      expect(floorCountText(), '5');
      await tester.tap(find.byKey(const Key('confirm-building-button')));
      await tester.pumpAndSettle();
      expect(find.text('المبنى B'), findsOneWidget);
      expect(find.text('عدد الطوابق فوق الأرضي: 5'), findsOneWidget);
      final editBuildingButton = find.byTooltip('تعديل المبنى').last;
      await tester.ensureVisible(editBuildingButton);
      await tester.tap(editBuildingButton);
      await tester.pumpAndSettle();
      expect(floorCountText(), '5');
      await tester.enterText(floorField, '1');
      await tester.pumpAndSettle();
      await tester.tap(decreaseFloors);
      await tester.pumpAndSettle();
      expect(floorCountText(), '0');
      expect(tester.widget<IconButton>(decreaseFloors).onPressed, isNull);
      await tester.tap(find.byKey(const Key('confirm-building-button')));
      await tester.pumpAndSettle();
      expect(find.text('عدد الطوابق فوق الأرضي: 0'), findsOneWidget);
      final deleteBuildingButton = find.byTooltip('حذف المبنى').last;
      await tester.ensureVisible(deleteBuildingButton);
      await tester.tap(deleteBuildingButton);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('delete-building-dialog')), findsOneWidget);
      expect(
        find.text('هل تريد حذف المبنى B من هيكل الإقامة؟'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('confirm-delete-building-button')));
      await tester.pumpAndSettle();
      expect(find.text('المبنى B'), findsNothing);

      expect(find.byKey(const Key('residence-joining-section')), findsNothing);
      expect(find.byKey(const Key('permanent-invitation-link')), findsNothing);

      await tester.enterText(
        find.byKey(const Key('management-bank-account-field')),
        '007 810 0000000000000001 00',
      );
      await tester.tap(
        find.byKey(const Key('save-residence-settings-button')).hitTestable(),
      );
      await tester.pumpAndSettle();
      expect(find.text('تم حفظ إعدادات الإقامة.'), findsOneWidget);
      expect(
        settingsRepository.settings.managementOrganization,
        'أمين المريني',
      );
      expect(settingsRepository.settings.managementPhone, '+212600000001');
      expect(
        settingsRepository.settings.bankAccount,
        '007 810 0000000000000001 00',
      );
      expect(settingsRepository.settings.defaultSubscriptionAmount, 150);
      expect(authRepository.currentUser?.phoneNumber, '+212600000001');
    },
  );

  testWidgets('residence settings warn before leaving with unsaved changes', (
    tester,
  ) async {
    final settingsRepository = _FakeResidenceSettingsRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceSettingsRepository: settingsRepository,
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    await tester.ensureVisible(find.byKey(const Key('manage-residence-link')));
    await tester.tap(find.byKey(const Key('manage-residence-link')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('residence-name-field')),
      'إقامة معدلة',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('unsaved-residence-settings-dialog')),
      findsOneWidget,
    );
    expect(find.text('لم يتم حفظ التعديلات'), findsOneWidget);
    expect(find.byKey(const Key('save-before-leaving-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('save-before-leaving-button')));
    await tester.pumpAndSettle();

    expect(settingsRepository.settings.name, 'إقامة معدلة');
    expect(
      find.byKey(const Key('residence-administration-page')),
      findsOneWidget,
    );
  });

  testWidgets('new apartments start dues in the current or selected month', (
    tester,
  ) async {
    final repository = _FakeResidenceMembersRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceMembersRepository: repository,
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    await tester.ensureVisible(find.byKey(const Key('manage-apartments-link')));
    await tester.tap(find.byKey(const Key('manage-apartments-link')));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final monthField = find.byKey(
      const Key('apartment-first-unpaid-month-field'),
    );
    for (final hasPastDues in [false, true]) {
      final number = hasPastDues ? '42' : '41';
      await tester.tap(find.byKey(const Key('add-apartment-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('new-apartment-number-field')),
        number,
      );
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();

      await tester.tap(find.text('بدء الاحتساب الآن'));
      await tester.pumpAndSettle();
      expect(
        find.text('هل توجد واجبات اشتراك سابقة غير مؤداة؟'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<SegmentedButton<bool>>(
              find.byKey(const Key('apartment-past-unpaid-dues-field')),
            )
            .selected,
        {false},
      );
      expect(monthField, findsNothing);
      expect(
        find.text('سيبدأ احتساب الاستحقاقات من الشهر الحالي.'),
        findsOneWidget,
      );
      if (hasPastDues) {
        await tester.tap(find.text('نعم'));
        await tester.pumpAndSettle();
        await tester.tap(monthField);
        await tester.pumpAndSettle();
        tester
            .widget<DropdownButton<int>>(
              find.byKey(const Key('month-year-picker-year')),
            )
            .onChanged!(now.year - 1);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('month-year-picker-month-12')),
        );
        await tester.tap(find.byKey(const Key('confirm-month-year-picker')));
        await tester.pumpAndSettle();
        expect(
          find.text(DarJarDateFormat.yMMMM(DateTime(now.year - 1, 12), 'ar')),
          findsOneWidget,
        );
      }
      final confirm = find.byKey(const Key('confirm-add-apartment-button'));
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      final apartment = repository.data.buildings.first.floors.first.apartments
          .singleWhere((apartment) => apartment.number == number);
      expect(apartment.duesTrackingStatus, ResidenceDuesTrackingStatus.active);
      expect(
        apartment.duesTrackingStartPeriodKey,
        hasPastDues ? '${now.year - 1}-12' : residenceDuesPeriodKey(now),
      );
      expect(apartment.openingPaidThroughPeriodKey, isEmpty);
    }
  });

  testWidgets('apartment numbers are unique across floors of each building', (
    tester,
  ) async {
    final repository = _FakeResidenceMembersRepository();
    final original = repository.data;
    repository.data = ResidenceMembersData(
      buildings: [
        ...original.buildings,
        const ResidenceBuilding(
          id: 'annex',
          nameAr: 'العمارة الثانية',
          nameEn: 'Annex',
          floors: [
            ResidenceFloor(
              id: 'ground-floor',
              nameAr: 'الطابق الأرضي',
              nameEn: 'Ground floor',
              apartments: [],
            ),
          ],
        ),
      ],
      members: original.members,
    );
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceMembersRepository: repository,
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    await tester.ensureVisible(find.byKey(const Key('manage-apartments-link')));
    await tester.tap(find.byKey(const Key('manage-apartments-link')));
    await tester.pumpAndSettle();

    final add = find.byKey(const Key('add-apartment-button'));
    final number = find.byKey(const Key('new-apartment-number-field'));
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(number, '012');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('توجد شقة بهذا الرقم في المبنى نفسه.'), findsOneWidget);
    expect(find.text('المرحلة 1 من 2'), findsOneWidget);
    expect(repository.data.apartments, hasLength(original.apartments.length));

    await tester.tap(find.byTooltip('إلغاء'));
    await tester.pumpAndSettle();
    final annex = find.byKey(const Key('building-annex'));
    await tester.ensureVisible(annex);
    await tester.pumpAndSettle();
    await tester.tap(annex);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(number, '012');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SegmentedButton<ResidenceDuesTrackingStatus>>(
            find.byKey(const Key('apartment-dues-tracking-field')),
          )
          .selected,
      {ResidenceDuesTrackingStatus.notStarted},
    );
    expect(find.text('احتساب الاشتراك'), findsOneWidget);
    expect(
      tester.getCenter(find.text('بدء الاحتساب لاحقًا')).dx,
      greaterThan(tester.getCenter(find.text('بدء الاحتساب الآن')).dx),
    );
    expect(
      find.text('لن تُنشأ استحقاقات لهذه الشقة حتى يتم تفعيلها يدويا.'),
      findsOneWidget,
    );
    expect(find.text('هل توجد واجبات اشتراك سابقة غير مؤداة؟'), findsNothing);
    await tester.tap(find.byKey(const Key('confirm-add-apartment-button')));
    await tester.pumpAndSettle();
    final apartment =
        repository.data.buildings.last.floors.single.apartments.single;
    expect(apartment.number, '12');
    expect(
      apartment.duesTrackingStatus,
      ResidenceDuesTrackingStatus.notStarted,
    );
    expect(apartment.duesTrackingStartPeriodKey, isEmpty);
  });

  testWidgets('apartments and residents support daily assignments', (
    tester,
  ) async {
    final repository = _FakeResidenceMembersRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceMembersRepository: repository,
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    await tester.ensureVisible(find.byKey(const Key('manage-apartments-link')));
    await tester.tap(find.byKey(const Key('manage-apartments-link')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('apartments-view')), findsOneWidget);
    expect(find.byKey(const ValueKey('floor-ground-floor')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('apartment-apartment-12')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('apartment-apartment-12')),
        matching: find.byIcon(Icons.chevron_right_rounded),
      ),
      findsOneWidget,
    );
    expect(find.text('الاحتساب مفعّل'), findsNothing);
    expect(find.text('عدد السكان'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('apartment-apartment-12')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('apartment-details-apartment-12')),
      findsOneWidget,
    );
    expect(find.text('معلومات الشقة'), findsOneWidget);
    expect(find.text('عدد السكان'), findsOneWidget);
    expect(find.text('احتساب الاشتراك'), findsOneWidget);
    expect(find.text('الاحتساب مفعّل'), findsOneWidget);
    expect(find.text('يوسف العلوي'), findsOneWidget);
    final secondFloorChoice = find.byKey(
      const ValueKey('edit-apartment-floor-second-floor'),
    );
    await tester.ensureVisible(secondFloorChoice);
    await tester.tap(secondFloorChoice);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('save-apartment-floor-apartment-12')),
    );
    await tester.pumpAndSettle();
    expect(find.text('تم تحديث طابق الشقة.'), findsOneWidget);
    expect(
      repository.data.apartments
          .singleWhere((apartment) => apartment.id == 'apartment-12')
          .duesTrackingStatus,
      ResidenceDuesTrackingStatus.active,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('floor-second-floor')),
        matching: find.byKey(const ValueKey('apartment-apartment-12')),
      ),
      findsOneWidget,
    );
    expect(find.text('العمارة الرئيسية'), findsNothing);
    expect(find.text('إعدادات الإقامة'), findsNothing);

    await tester.tap(find.byKey(const Key('add-apartment-button')));
    await tester.pumpAndSettle();
    expect(find.text('رقم الشقة'), findsOneWidget);
    expect(find.text('رقم أو اسم الشقة'), findsNothing);
    expect(find.text('المرحلة 1 من 2'), findsOneWidget);
    expect(
      find.byKey(const Key('apartment-dues-tracking-field')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('apartment-past-unpaid-dues-field')),
      findsNothing,
    );
    await tester.enterText(
      find.byKey(const Key('new-apartment-number-field')),
      '03A',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    final continueAddApartment = find.byKey(
      const Key('continue-add-apartment-button'),
    );
    tester.widget<FilledButton>(continueAddApartment).onPressed!();
    await tester.pumpAndSettle();
    expect(find.text('المرحلة 2 من 2'), findsOneWidget);
    expect(find.byKey(const Key('new-apartment-number-field')), findsNothing);
    expect(
      find.byKey(const Key('apartment-dues-tracking-field')),
      findsOneWidget,
    );
    final firstUnpaidMonth = find.byKey(
      const Key('apartment-first-unpaid-month-field'),
    );
    expect(firstUnpaidMonth, findsNothing);
    await tester.tap(find.text('بدء الاحتساب الآن'));
    await tester.pumpAndSettle();
    expect(
      find.text('سيبدأ احتساب الاستحقاقات من الشهر الحالي.'),
      findsOneWidget,
    );
    await tester.tap(find.text('نعم'));
    await tester.pumpAndSettle();
    expect(firstUnpaidMonth, findsOneWidget);
    final confirmAddApartment = find.byKey(
      const Key('confirm-add-apartment-button'),
    );
    tester.widget<FilledButton>(confirmAddApartment).onPressed!();
    await tester.pumpAndSettle();
    expect(find.text('اختر أول شهر غير مؤدى.'), findsOneWidget);
    await tester.tap(firstUnpaidMonth);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('month-year-picker-dialog')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('month-year-picker-dialog')),
        matching: find.text('منذ أي شهر؟'),
      ),
      findsOneWidget,
    );
    expect(find.byType(CalendarDatePicker), findsNothing);
    expect(find.byKey(const Key('month-year-picker-year')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('month-year-picker-month-1')),
      findsOneWidget,
    );
    await tester.tap(find.text('إلغاء').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('بدء الاحتساب لاحقًا'));
    await tester.pumpAndSettle();
    expect(find.text('هل توجد واجبات اشتراك سابقة غير مؤداة؟'), findsNothing);
    expect(firstUnpaidMonth, findsNothing);
    tester
        .widget<OutlinedButton>(
          find.byKey(const Key('back-add-apartment-button')),
        )
        .onPressed!();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.byKey(const Key('new-apartment-number-field')),
          )
          .controller
          ?.text,
      '03',
    );
    tester.widget<FilledButton>(continueAddApartment).onPressed!();
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('confirm-add-apartment-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-add-apartment-button')));
    await tester.pumpAndSettle();
    final addedApartment = find.byKey(
      const ValueKey('apartment-apartment-ground-floor-3'),
    );
    expect(addedApartment, findsOneWidget);
    expect(
      find.byKey(
        const ValueKey('start-dues-tracking-apartment-ground-floor-3'),
      ),
      findsNothing,
    );
    await tester.tap(addedApartment);
    await tester.pumpAndSettle();
    expect(find.text('الاحتساب لم يبدأ'), findsOneWidget);
    expect(
      find.byKey(
        const ValueKey('start-dues-tracking-apartment-ground-floor-3'),
      ),
      findsOneWidget,
    );
    final startTracking = find.byKey(
      const ValueKey('start-dues-tracking-apartment-ground-floor-3'),
    );
    await tester.ensureVisible(startTracking);
    await tester.pumpAndSettle();
    await tester.tap(startTracking);
    await tester.pumpAndSettle();
    final startFromCurrentMonthHint = find.text(
      'سيبدأ احتساب الاستحقاقات من الشهر الحالي.',
    );
    final pastUnpaidDues = find.byKey(
      const Key('apartment-past-unpaid-dues-field'),
    );
    final firstUnpaidMonthQuestion = find.text('منذ أي شهر؟');
    final confirmTracking = find.byKey(
      const Key('confirm-start-apartment-dues-tracking'),
    );
    expect(find.text('هل توجد واجبات اشتراك سابقة غير مؤداة؟'), findsOneWidget);
    expect(tester.widget<SegmentedButton<bool>>(pastUnpaidDues).selected, {
      false,
    });
    expect(startFromCurrentMonthHint, findsOneWidget);
    expect(firstUnpaidMonthQuestion, findsNothing);
    expect(firstUnpaidMonth, findsNothing);

    await tester.tap(
      find.descendant(of: pastUnpaidDues, matching: find.text('نعم')),
    );
    await tester.pumpAndSettle();
    expect(firstUnpaidMonthQuestion, findsOneWidget);
    expect(firstUnpaidMonth, findsOneWidget);
    expect(
      find.text('تُحتسب الاستحقاقات من الشهر المختار إلى الشهر الحالي.'),
      findsOneWidget,
    );
    tester.widget<FilledButton>(confirmTracking).onPressed!();
    await tester.pumpAndSettle();
    final requiredMonthError = find.text('اختر أول شهر غير مؤدى.');
    expect(requiredMonthError, findsOneWidget);

    await tester.tap(firstUnpaidMonth);
    await tester.pumpAndSettle();
    final picker = find.byKey(const Key('month-year-picker-dialog'));
    expect(
      find.descendant(of: picker, matching: firstUnpaidMonthQuestion),
      findsOneWidget,
    );
    final previousYear = DateTime.now().year - 1;
    tester
        .widget<DropdownButton<int>>(
          find.byKey(const Key('month-year-picker-year')),
        )
        .onChanged!(previousYear);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('month-year-picker-month-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-month-year-picker')));
    await tester.pumpAndSettle();
    final chosenMonthLabel = find.descendant(
      of: firstUnpaidMonth,
      matching: find.text(DarJarDateFormat.yMMMM(DateTime(previousYear), 'ar')),
    );
    expect(chosenMonthLabel, findsOneWidget);
    expect(requiredMonthError, findsNothing);

    await tester.tap(
      find.descendant(of: pastUnpaidDues, matching: find.text('لا')),
    );
    await tester.pumpAndSettle();
    expect(startFromCurrentMonthHint, findsOneWidget);
    expect(firstUnpaidMonth, findsNothing);
    await tester.tap(
      find.descendant(of: pastUnpaidDues, matching: find.text('نعم')),
    );
    await tester.pumpAndSettle();
    expect(chosenMonthLabel, findsOneWidget);

    tester.widget<FilledButton>(confirmTracking).onPressed!();
    await tester.pumpAndSettle();
    final startedApartment = repository.data.apartments.singleWhere(
      (apartment) => apartment.id == 'apartment-ground-floor-3',
    );
    expect(startedApartment.duesTrackingStartPeriodKey, '$previousYear-01');
    expect(startedApartment.openingPaidThroughPeriodKey, isEmpty);
    expect(find.text('الاحتساب مفعّل'), findsNothing);

    await tester.ensureVisible(addedApartment);
    await tester.tap(addedApartment);
    await tester.pumpAndSettle();
    expect(find.text('الاحتساب مفعّل'), findsOneWidget);
    expect(
      find.byKey(
        const ValueKey('start-dues-tracking-apartment-ground-floor-3'),
      ),
      findsNothing,
    );

    final deleteAddedApartment = find.byKey(
      const ValueKey('delete-apartment-apartment-ground-floor-3'),
    );
    await tester.ensureVisible(deleteAddedApartment);
    await tester.pumpAndSettle();
    tester.widget<OutlinedButton>(deleteAddedApartment).onPressed!();
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    expect(addedApartment, findsNothing);

    final residentsTab = find.text('السكان').last;
    await tester.ensureVisible(residentsTab);
    await tester.pumpAndSettle();
    await tester.tap(residentsTab);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('residents-view')), findsOneWidget);
    expect(find.byKey(const Key('residents-search-field')), findsOneWidget);
    expect(find.byType(PopupMenuButton<dynamic>), findsNothing);

    final actions = find.byKey(const ValueKey('resident-actions-member-karim'));
    await tester.ensureVisible(actions);
    await tester.tap(actions);
    await tester.pumpAndSettle();
    expect(find.text('إرسال دعوة'), findsOneWidget);
    await tester.tap(find.byKey(const Key('send-resident-invitation-action')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('invitation-share-dialog')), findsOneWidget);
    expect(
      find.textContaining(
        'مرحباً كريم، لقد تمت إضافتك إلى إقامة الاختبار على تطبيق دارجار',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('close-invitation-share-dialog')));
    await tester.pumpAndSettle();

    await tester.tap(actions);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعيين الشقة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الشقة 22'));
    await tester.pumpAndSettle();

    expect(find.text('تم تحديث تعيين الشقة.'), findsOneWidget);
    await tester.ensureVisible(actions);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('resident-member-karim')),
        matching: find.text('الشقة 22'),
      ),
      findsOneWidget,
    );

    await tester.tap(actions);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تغيير الدور'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('select-role-deputy')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('resident-member-karim')),
        matching: find.text('نائب'),
      ),
      findsOneWidget,
    );

    await tester.tap(actions);
    await tester.pumpAndSettle();
    await tester.tap(find.text('منح صلاحيات الرئيس'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('grant-president-permissions-dialog')),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.textContaining('سيتمكن كريم التازي من إدارة الإقامة'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('resident-member-karim')),
        matching: find.text('صلاحيات الرئيس'),
      ),
      findsNothing,
    );
    await tester.tap(
      find.byKey(const Key('confirm-grant-president-permissions-button')),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('resident-member-karim')),
        matching: find.text('صلاحيات الرئيس'),
      ),
      findsOneWidget,
    );

    await tester.tap(actions);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تغيير الدور'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('select-role-president')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('transfer-presidency-dialog')), findsOneWidget);
    expect(find.textContaining('سيتم نزع صفة الرئيس منك'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('confirm-transfer-presidency-button')),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('resident-member-karim')),
        matching: find.text('رئيس'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('residents data reloads when entering management again', (
    tester,
  ) async {
    final membersRepository = _FakeResidenceMembersRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceMembersRepository: membersRepository,
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    await tester.ensureVisible(find.byKey(const Key('manage-apartments-link')));
    await tester.tap(find.byKey(const Key('manage-apartments-link')));
    await tester.pumpAndSettle();
    final firstLoadCount = membersRepository.loadCount;

    await tester.tap(find.byKey(const Key('subpage-back-button')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('manage-apartments-link')));
    await tester.tap(find.byKey(const Key('manage-apartments-link')));
    await tester.pumpAndSettle();

    expect(membersRepository.loadCount, greaterThan(firstLoadCount));
  });

  testWidgets('group invitation QR keeps dark ink on white in dark mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_theme_mode': 'dark'});
    addTearDown(() {
      SharedPreferences.setMockInitialValues({});
      AppColors.configure(ThemeMode.system);
    });
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      initialLocation: AppRoutes.groupInvitation,
    );

    final qrFinder = find.byType(QrImageView);
    expect(Theme.of(tester.element(qrFinder)).brightness, Brightness.dark);
    final qr = tester.widget<QrImageView>(qrFinder);
    expect(qr.eyeStyle.color, const Color(0xFF17151D));
    expect(qr.dataModuleStyle.color, qr.eyeStyle.color);
    final frame = tester.widget<Container>(
      find.byKey(const Key('group-invitation-qr-code')),
    );
    expect((frame.decoration as BoxDecoration).color, Colors.white);
  });

  testWidgets('residents use international phones and group invitations', (
    tester,
  ) async {
    final membersRepository = _FakeResidenceMembersRepository();
    await _pumpApp(
      tester,
      size: const Size(390, 844),
      residenceMembersRepository: membersRepository,
    );
    await _enterResidence(tester);
    await _openAdministration(tester);
    await tester.ensureVisible(find.byKey(const Key('manage-apartments-link')));
    await tester.tap(find.byKey(const Key('manage-apartments-link')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('group-invitation-button')), findsNothing);
    await tester.tap(find.text('السكان').last);
    await tester.pumpAndSettle();

    expect(find.text('(212)612345678'), findsOneWidget);
    expect(find.textContaining('@example.com'), findsNothing);
    final searchField = find.byKey(const Key('residents-search-field'));
    final addResidentButton = find.byKey(const Key('add-resident-button'));
    final groupInvitationButton = find.byKey(
      const Key('group-invitation-button'),
    );
    expect(
      tester.getBottomLeft(addResidentButton).dy,
      lessThan(tester.getTopLeft(searchField).dy),
    );
    expect(
      tester.getTopLeft(addResidentButton).dy,
      closeTo(tester.getTopLeft(groupInvitationButton).dy, 2),
    );
    await tester.tap(find.byKey(const Key('add-resident-button')));
    await tester.pumpAndSettle();
    expect(find.text('لا يتم إظهار النسب للسكان الآخرين.'), findsOneWidget);

    expect(
      find
          .byKey(const Key('resident-country-code-field'))
          .evaluate()
          .single
          .widget,
      isA<DarJarCountryCodePickerField>(),
    );
    await tester.enterText(
      find.byKey(const Key('resident-first-name-field')),
      'مريم',
    );
    expect(find.text('النسب (اختياري)'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('resident-phone-field')),
      '06 98 76 54 32',
    );
    tester.testTextInput.hide();
    await tester.tap(find.byKey(const Key('resident-apartment-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الشقة 23 · الطابق الثاني').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('confirm-add-resident-button')),
    );
    await tester.tap(find.byKey(const Key('confirm-add-resident-button')));
    await tester.pumpAndSettle();

    expect(membersRepository.createdInvitations, hasLength(1));
    expect(membersRepository.createdInvitations.single.firstName, 'مريم');
    expect(membersRepository.createdInvitations.single.lastName, isEmpty);
    expect(find.text('تم إنشاء دعوة الساكن.'), findsOneWidget);
    expect(find.byKey(const Key('invitation-share-dialog')), findsOneWidget);
    expect(
      find.textContaining(
        'مرحباً مريم، لقد تمت إضافتك إلى إقامة الاختبار على تطبيق دارجار',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('invitation-message-field')), findsOneWidget);
    expect(
      find.byKey(const Key('confirm-share-invitation-button')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('close-invitation-share-dialog')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('pending-invitation-+212698765432')),
      findsOneWidget,
    );
    expect(find.text('الدعوة معلّقة'), findsOneWidget);
    expect(find.text('(212)698765432'), findsOneWidget);

    final pendingInvitationMenu = find.byKey(
      const ValueKey('pending-invitation-menu-+212698765432'),
    );
    await tester.tap(pendingInvitationMenu);
    await tester.pumpAndSettle();
    expect(find.text('إرسال دعوة'), findsWidgets);
    expect(find.text('حذف الدعوة'), findsOneWidget);
    await tester.tap(find.text('إرسال دعوة').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('invitation-share-dialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('close-invitation-share-dialog')));
    await tester.pumpAndSettle();

    await tester.tap(pendingInvitationMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف الدعوة').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('delete-pending-invitation-dialog')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const Key('confirm-delete-pending-invitation')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('pending-invitation-+212698765432')),
      findsNothing,
    );
    expect(find.text('تم حذف الدعوة.'), findsOneWidget);

    await tester.ensureVisible(groupInvitationButton);
    await tester.pumpAndSettle();
    await tester.tap(groupInvitationButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('group-invitation-page')), findsOneWidget);
    expect(find.text('الدعوة الجماعية'), findsOneWidget);
    expect(find.byKey(const Key('public-invitation-link')), findsOneWidget);
    expect(find.byKey(const Key('group-invitation-qr-code')), findsOneWidget);
    expect(find.text('السماح بالانضمام عبر الرابط'), findsOneWidget);
    expect(find.text('نسخ الرابط'), findsNothing);
    expect(
      find.byKey(const Key('share-group-invitation-link-button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('print-group-invitation-qr-button')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('share-group-invitation-link-button')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('invitation-share-dialog')), findsOneWidget);
    expect(
      find.textContaining(
        'أدعوك للانضمام إلى إقامة الاختبار على تطبيق دارجار، لتتبّع ميزانية الإقامة',
      ),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const Key('invitation-message-field')),
      'نص دعوة جماعية معدل',
    );
    expect(find.text('نص دعوة جماعية معدل'), findsOneWidget);
  });
}

const _testServiceCategories = <ServiceCategory>[
  ServiceCategory(
    id: 'home-maintenance',
    shortNameAr: 'الصيانة',
    longNameAr: 'صيانة المنزل',
    shortNameEn: 'Maintenance',
    longNameEn: 'Home maintenance',
    order: 1,
    subcategories: [
      ServiceSubcategory(
        id: 'electrician',
        nameAr: 'كهربائي',
        nameEn: 'Electrician',
      ),
      ServiceSubcategory(id: 'plumber', nameAr: 'سباك', nameEn: 'Plumber'),
    ],
  ),
];

class _TestServiceCategoriesRepository implements ServiceCategoriesRepository {
  const _TestServiceCategoriesRepository();

  @override
  Stream<List<ServiceCategory>> watchCategories() async* {
    yield _testServiceCategories;
  }
}

class _TestProfessionalProfileRepository
    implements ProfessionalProfileRepository {
  _TestProfessionalProfileRepository({
    this.candidates = const [],
    this.onClaim,
    this.onCreate,
    this.onActivate,
    this.onSetPaused,
    this.onDelete,
  });

  final List<ProfessionalCandidate> candidates;
  final void Function(String id)? onClaim;
  final void Function(ProfessionalServiceInput input)? onCreate;
  final VoidCallback? onActivate;
  final void Function(String id, bool paused)? onSetPaused;
  final Future<void> Function(String id)? onDelete;
  int discoveryCount = 0;

  @override
  Future<List<ProfessionalCandidate>> discover(AuthUser user) async {
    discoveryCount++;
    return candidates;
  }

  @override
  Future<void> claim(AuthUser user, String id, PersonalName? name) async =>
      onClaim?.call(id);

  @override
  Future<void> create(
    AuthUser user,
    ProfessionalServiceInput input,
    PersonalName? name,
  ) async => onCreate?.call(input);

  @override
  Future<void> activate(AuthUser user) async => onActivate?.call();

  @override
  Future<void> setPaused(
    AuthUser user,
    String id, {
    required bool paused,
  }) async => onSetPaused?.call(id, paused);

  @override
  Future<void> delete(AuthUser user, String id) async => onDelete?.call(id);
}

class _TestDirectoryRepository implements DirectoryRepository {
  _TestDirectoryRepository({
    this.ownerId = 'test-user',
    this.emitCreateChange = true,
  });

  final String ownerId;
  final bool emitCreateChange;
  final _changes = StreamController<List<DirectoryEntry>>.broadcast();
  late final entries = <DirectoryEntry>[
    DirectoryEntry(
      id: 'mohamed-electrician',
      name: 'محمد الكهربائي',
      categoryId: 'home-maintenance',
      subcategoryIds: ['electrician', 'plumber'],
      profession: 'كهربائي · إصلاح الأعطال والتركيبات',
      phone: '+212612345678',
      score: 0,
      recommendationCount: 0,
      localRecommendationCount: 0,
      workedResidences: ['إقامة الياسمين'],
      reviews: [],
      createdBy: ownerId,
      city: '6141010',
    ),
  ];

  void setPaused(String id, bool paused) {
    final index = entries.indexWhere((entry) => entry.id == id);
    entries[index] = entries[index].copyWith(isPaused: paused);
    _changes.add(List.unmodifiable(entries));
  }

  void removeListing(String id) {
    entries.removeWhere((entry) => entry.id == id);
    _changes.add(List.unmodifiable(entries));
  }

  void claimListing(String id, String owner) {
    final index = entries.indexWhere((entry) => entry.id == id);
    final entry = entries[index];
    entries[index] = DirectoryEntry(
      id: entry.id,
      name: entry.name,
      categoryId: entry.categoryId,
      subcategoryIds: entry.subcategoryIds,
      profession: entry.profession,
      phone: entry.phone,
      score: entry.score,
      recommendationCount: entry.recommendationCount,
      localRecommendationCount: entry.localRecommendationCount,
      workedResidences: entry.workedResidences,
      reviews: entry.reviews,
      createdBy: entry.createdBy,
      city: entry.city,
      ownerUid: owner,
    );
    _changes.add(List.unmodifiable(entries));
  }

  @override
  Stream<DirectoryEntry?> watchEntry(String id) async* {
    DirectoryEntry? find() =>
        entries.where((entry) => entry.id == id).firstOrNull;
    yield find();
    yield* _changes.stream.map((_) => find());
  }

  @override
  Stream<List<DirectoryEntry>> watchEntries({
    required String city,
    required int limit,
  }) async* {
    List<DirectoryEntry> visibleEntries() => entries
        .where((entry) => entry.city == city && !entry.isPaused)
        .take(limit)
        .toList(growable: false);

    yield List.unmodifiable(visibleEntries());
    yield* _changes.stream.map(
      (_) => List<DirectoryEntry>.unmodifiable(visibleEntries()),
    );
  }

  @override
  Future<String> createService({
    required String residenceId,
    required String userId,
    required String name,
    required String categoryId,
    required List<String> subcategoryIds,
    required String profession,
    required String phone,
    required String neighborhood,
  }) async {
    final match = entries
        .where((entry) => normalizeServicePhoneNumber(entry.phone) == phone)
        .firstOrNull;
    if (match != null) {
      throw DirectoryPhoneConflict(entryId: match.id, isPaused: match.isPaused);
    }
    const id = 'created-service';
    entries.insert(
      0,
      DirectoryEntry(
        id: id,
        name: name,
        categoryId: categoryId,
        subcategoryIds: subcategoryIds,
        profession: profession,
        phone: phone,
        score: 0,
        recommendationCount: 0,
        localRecommendationCount: 0,
        workedResidences: const [],
        reviews: const [],
        neighborhood: neighborhood,
        createdBy: userId,
        city: '6141010',
      ),
    );
    if (emitCreateChange) _changes.add(List.unmodifiable(entries));
    return id;
  }

  @override
  Future<void> updateService({
    required String serviceId,
    String? city,
    required String userId,
    required String name,
    required String categoryId,
    required List<String> subcategoryIds,
    required String profession,
    required String phone,
    required String neighborhood,
  }) async {
    final index = entries.indexWhere((entry) => entry.id == serviceId);
    if (index == -1 || !entries[index].canEdit(userId)) {
      throw const DirectoryFailure('not-service-owner');
    }
    final previous = entries[index];
    entries[index] = DirectoryEntry(
      id: previous.id,
      name: name.trim(),
      categoryId: categoryId,
      subcategoryIds: List.unmodifiable(subcategoryIds),
      profession: profession.trim(),
      phone: phone.trim(),
      score: previous.score,
      recommendationCount: previous.recommendationCount,
      localRecommendationCount: previous.localRecommendationCount,
      workedResidences: previous.workedResidences,
      reviews: previous.reviews,
      neighborhood: neighborhood.trim(),
      createdBy: previous.createdBy,
      city: city ?? previous.city,
      ownerUid: previous.ownerUid,
      selfListed: previous.selfListed,
      isPaused: previous.isPaused,
      hasStoredFeedback: previous.hasStoredFeedback,
    );
    _changes.add(List.unmodifiable(entries));
  }

  Future<void> dispose() => _changes.close();
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required Size size,
  String? initialLocation = AppRoutes.onboarding,
  String? platformInitialLocation,
  bool useBootstrap = false,
  DateTime? notificationNow,
  bool localhostAuthSimulation = false,
  bool? developerAccess,
  ActivityLogRepository? activityLogRepository,
  UserResidence? supportResidence,
  bool mockStorageImages = false,
  AuthRepository? authRepository,
  AccountOnboardingRepository? accountRepository,
  ResidenceSetupRepository? residenceSetupRepository,
  WhatsAppSupportRepository? whatsAppSupportRepository,
  ResidenceContextRepository? residenceContextRepository,
  ResidenceMembersRepository? residenceMembersRepository,
  ResidenceDuesRepository? residenceDuesRepository,
  ResidenceFinanceRepository? residenceFinanceRepository,
  ResidenceInvitationRepository? residenceInvitationRepository,
  ResidenceSettingsRepository? residenceSettingsRepository,
  ResidenceDocumentsRepository? residenceDocumentsRepository,
  ResidenceDocumentPicker? residenceDocumentPicker,
  CommunityRepository? communityRepository,
  DirectoryRepository? directoryRepository,
  ProfessionalProfileRepository? professionalProfileRepository,
  ServiceCategoriesRepository? serviceCategoriesRepository,
  ServicePhoneLauncher? servicePhoneLauncher,
  DirectoryRecommendationsRepository? directoryRecommendationsRepository,
  ProfileRepository? profileRepository,
  AccountDeletionRepository? accountDeletionRepository,
  NotificationsRepository? notificationsRepository,
  PaymentReceiptRepository? paymentReceiptRepository,
  ResidenceContext? residenceContext,
  bool canDeleteResidence = false,
  bool loadResidenceContext = false,
  Object? residenceContextError,
  ResidenceSetupProgress? Function()? setupProgress,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repository = authRepository ?? _FakeAuthRepository();
  final onboardingRepository =
      accountRepository ?? _FakeAccountOnboardingRepository();
  final setupRepository =
      residenceSetupRepository ?? _FakeResidenceSetupRepository();
  final contextData = residenceContext ?? _defaultResidenceContext;
  final contextRepository =
      residenceContextRepository ??
      _FakeResidenceContextRepository(context: contextData);
  if (contextRepository is _FakeResidenceContextRepository) {
    contextRepository.context = contextData;
  }
  final membersRepository =
      residenceMembersRepository ?? _FakeResidenceMembersRepository();
  final duesRepository =
      residenceDuesRepository ?? _FakeResidenceDuesRepository();
  final financeRepository =
      residenceFinanceRepository ?? _FakeResidenceFinanceRepository();
  final invitationRepository =
      residenceInvitationRepository ?? _FakeResidenceInvitationRepository();
  final settingsRepository =
      residenceSettingsRepository ?? _FakeResidenceSettingsRepository();
  final documentsRepository =
      residenceDocumentsRepository ?? _FakeResidenceDocumentsRepository();
  final currentCommunityRepository =
      communityRepository ?? MockCommunityRepository();
  final currentDirectoryRepository =
      directoryRepository ?? _TestDirectoryRepository();
  final currentServiceCategoriesRepository =
      serviceCategoriesRepository ?? const _TestServiceCategoriesRepository();
  final currentDirectoryRecommendationsRepository =
      directoryRecommendationsRepository ??
      MockDirectoryRecommendationsRepository();
  final currentProfileRepository =
      profileRepository ?? _FakeProfileRepository();
  final currentNotificationsRepository =
      notificationsRepository ?? MockNotificationsRepository();
  if (repository is _FakeAuthRepository) {
    addTearDown(repository.dispose);
  }
  if (currentCommunityRepository is MockCommunityRepository) {
    addTearDown(currentCommunityRepository.dispose);
  }
  if (currentDirectoryRepository is _TestDirectoryRepository) {
    addTearDown(currentDirectoryRepository.dispose);
  }
  if (currentDirectoryRecommendationsRepository
      is MockDirectoryRecommendationsRepository) {
    addTearDown(currentDirectoryRecommendationsRepository.dispose);
  }
  if (currentNotificationsRepository is MockNotificationsRepository) {
    addTearDown(currentNotificationsRepository.dispose);
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (setupProgress != null)
          residenceSetupProgressProvider.overrideWith(
            (ref, scope) => setupProgress(),
          ),
        if (mockStorageImages)
          storageImageBytesProvider.overrideWith(
            (ref, path) async => throw StateError('image-not-found'),
          ),
        authRepositoryProvider.overrideWithValue(repository),
        if (developerAccess != null)
          developerAccessProvider.overrideWith((ref) async => developerAccess),
        if (activityLogRepository != null)
          activityLogRepositoryProvider.overrideWithValue(
            activityLogRepository,
          ),
        localhostAuthSimulationProvider.overrideWithValue(
          localhostAuthSimulation,
        ),
        if (initialLocation != null)
          appInitialLocationProvider.overrideWithValue(initialLocation),
        if (platformInitialLocation != null)
          platformInitialLocationProvider.overrideWithValue(
            platformInitialLocation,
          ),
        notificationPushEnabledProvider.overrideWithValue(false),
        if (notificationNow != null)
          notificationTimeNowProvider.overrideWithValue(notificationNow),
        notificationsRepositoryProvider.overrideWithValue(
          currentNotificationsRepository,
        ),
        if (paymentReceiptRepository != null)
          paymentReceiptRepositoryProvider.overrideWithValue(
            paymentReceiptRepository,
          ),
        accountOnboardingRepositoryProvider.overrideWithValue(
          onboardingRepository,
        ),
        residenceSetupRepositoryProvider.overrideWithValue(setupRepository),
        if (whatsAppSupportRepository != null)
          whatsAppSupportRepositoryProvider.overrideWithValue(
            whatsAppSupportRepository,
          ),
        residenceContextRepositoryProvider.overrideWithValue(contextRepository),
        canDeleteResidenceProvider.overrideWith(
          (ref, _) => Stream.value(canDeleteResidence),
        ),
        residenceMembersRepositoryProvider.overrideWithValue(membersRepository),
        generalAssembliesProvider.overrideWith(
          (ref, residenceId) => Stream.value([]),
        ),
        residenceDuesRepositoryProvider.overrideWithValue(duesRepository),
        residenceFinanceRepositoryProvider.overrideWithValue(financeRepository),
        residenceInvitationRepositoryProvider.overrideWithValue(
          invitationRepository,
        ),
        residenceSettingsRepositoryProvider.overrideWithValue(
          settingsRepository,
        ),
        residenceDocumentsRepositoryProvider.overrideWithValue(
          documentsRepository,
        ),
        communityRepositoryProvider.overrideWithValue(
          currentCommunityRepository,
        ),
        professionalProfileRepositoryProvider.overrideWithValue(
          professionalProfileRepository ?? _TestProfessionalProfileRepository(),
        ),
        directoryRepositoryProvider.overrideWithValue(
          currentDirectoryRepository,
        ),
        serviceCategoriesRepositoryProvider.overrideWithValue(
          currentServiceCategoriesRepository,
        ),
        if (servicePhoneLauncher != null)
          servicePhoneLauncherProvider.overrideWithValue(servicePhoneLauncher),
        directoryRecommendationsRepositoryProvider.overrideWithValue(
          currentDirectoryRecommendationsRepository,
        ),
        if (residenceDocumentPicker != null)
          residenceDocumentPickerProvider.overrideWithValue(
            residenceDocumentPicker,
          ),
        profileRepositoryProvider.overrideWithValue(currentProfileRepository),
        if (accountDeletionRepository != null)
          accountDeletionRepositoryProvider.overrideWithValue(
            accountDeletionRepository,
          ),
        appPackageInfoProvider.overrideWith(
          (ref) async =>
              const AppPackageInfo(version: '0.0.0', buildNumber: '1'),
        ),
        if (supportResidence != null)
          residenceForSupportProvider.overrideWithValue((id) async {
            expect(id, supportResidence.id);
            return supportResidence;
          }),
        if (supportResidence == null && !loadResidenceContext)
          residenceContextProvider.overrideWith((ref) async {
            if (residenceContextError != null) {
              throw residenceContextError;
            }
            return contextData;
          }),
      ],
      child: useBootstrap
          ? DarJarBootstrap(initialize: () async {}, child: const DarJarApp())
          : const DarJarApp(),
    ),
  );
  await tester.pumpAndSettle();
}

const _defaultResidenceContext = ResidenceContext(
  residences: [
    UserResidence(
      id: 'test-residence',
      name: 'إقامة الاختبار',
      address: 'شارع الاختبار',
      city: '6141010',
      role: 'owner',
      apartmentId: '',
    ),
  ],
  activeResidenceId: 'test-residence',
  invitations: [],
);

Future<void> _enterResidence(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('start-button')));
  await tester.tap(find.byKey(const Key('start-button')));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('residence-setup-page')), findsOneWidget);
  final setupBrand = find.byKey(const Key('setup-brand-title'));
  expect(
    find.descendant(of: setupBrand, matching: find.byType(Image)),
    findsOneWidget,
  );
  final setupBrandText = tester.widget<Text>(
    find.descendant(of: setupBrand, matching: find.text('دارجار')),
  );
  expect(setupBrandText.style?.fontFamily, 'Cairo');
  expect(setupBrandText.style?.fontWeight, FontWeight.w800);

  await tester.tap(find.byKey(const Key('create-new-residence-option')));
  await tester.pumpAndSettle();
  expect(find.byKey(const ValueKey('create-residence-form')), findsOneWidget);
  expect(find.byKey(const Key('residence-name-field')), findsOneWidget);
  expect(find.byKey(const Key('residence-address-field')), findsOneWidget);
  expect(find.byKey(const Key('residence-city-field')), findsOneWidget);
  final cityField = find.byKey(const Key('residence-city-field'));
  final cityInputDecorator = tester.widget<InputDecorator>(
    find.descendant(of: cityField, matching: find.byType(InputDecorator)),
  );
  expect(cityInputDecorator.isEmpty, isFalse);
  final cityLabel = find.descendant(
    of: cityField,
    matching: find.text('المدينة'),
  );
  final cityPlaceholder = find.descendant(
    of: cityField,
    matching: find.text('اختر المدينة'),
  );
  expect(
    tester.getCenter(cityLabel).dy,
    lessThan(tester.getCenter(cityPlaceholder).dy),
  );
  expect(find.text('معلومات الإقامة'), findsOneWidget);
  expect(find.text('معلوماتك'), findsOneWidget);
  expect(find.byKey(const Key('country-code-field')), findsNothing);
  expect(find.byKey(const Key('resident-phone-field')), findsNothing);
  expect(find.byKey(const Key('resident-first-name-field')), findsOneWidget);
  expect(find.byKey(const Key('resident-last-name-field')), findsOneWidget);
  expect(find.text('لا يتم إظهار النسب للسكان الآخرين.'), findsOneWidget);

  await tester.enterText(
    find.byKey(const Key('residence-name-field')),
    'إقامة الاختبار',
  );
  await tester.enterText(
    find.byKey(const Key('residence-address-field')),
    'شارع الاختبار',
  );
  await tester.tap(find.byKey(const Key('residence-city-field')));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('city-picker-sheet')), findsOneWidget);
  final cityEmptyState = tester.widget<Container>(
    find.byKey(const Key('city-search-empty-state')),
  );
  expect((cityEmptyState.decoration as BoxDecoration).color, AppColors.surface);
  final cityPickerSize = tester.getSize(
    find.byKey(const Key('city-picker-sheet')),
  );
  expect(
    find.text('اكتب اسم المدينة للبحث، مثال: الدار البيضاء'),
    findsOneWidget,
  );
  final citySearchTextField = tester.widget<TextField>(
    find.descendant(
      of: find.byKey(const Key('city-search-field')),
      matching: find.byType(TextField),
    ),
  );
  expect(citySearchTextField.decoration?.labelText, isNull);
  expect(
    citySearchTextField.decoration?.hintText,
    'اكتب اسم المدينة للبحث، مثال: الدار البيضاء',
  );
  expect(citySearchTextField.decoration?.hintMaxLines, 1);
  expect(find.byKey(const ValueKey('city-option-6141010')), findsNothing);
  await tester.enterText(
    find.byKey(const Key('city-search-field')),
    'الدار البيضاء',
  );
  await tester.pumpAndSettle();
  expect(
    tester.getSize(find.byKey(const Key('city-picker-sheet'))),
    cityPickerSize,
  );
  await tester.tap(find.text('الدار البيضاء').last);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('resident-first-name-field')),
    'أمين',
  );
  await tester.enterText(
    find.byKey(const Key('resident-last-name-field')),
    'المريني',
  );
  await tester.ensureVisible(find.byKey(const Key('enter-residence-button')));
  await tester.tap(find.byKey(const Key('enter-residence-button')));
  await tester.pumpAndSettle();
}

Future<void> _openAdministration(WidgetTester tester) async {
  await tester.tap(find.text('الإدارة'));
  await tester.pumpAndSettle();
  expect(
    find.byKey(const Key('residence-administration-page')),
    findsOneWidget,
  );
}

class _FakeActivityLogRepository implements ActivityLogRepository {
  _FakeActivityLogRepository({this.type = ActivityType.residentJoined});

  final ActivityType type;

  @override
  Future<bool> hasDeveloperAccess(String uid) async => true;

  @override
  Future<ActivityPage> fetchPage(String uid, {String? cursor}) async =>
      ActivityPage([
        ActivityEvent.fromJson({
          'id': 'activity-123',
          'type': type.name,
          'occurredAt': '2026-11-20T09:00:00Z',
          'userId': 'hidden-account-id',
          'residentName': 'فاطمة العلمي',
          'phoneNumber': '+212612345678',
          'residenceId': 'residence-123',
          'residenceName': 'إقامة النخيل',
        }),
      ], null);
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    bool signedIn = true,
    this.sendFailure,
    this.confirmFailure,
  }) : _currentUser = signedIn
           ? const AuthUser(uid: 'test-user', phoneNumber: '+212600000001')
           : null;

  final StreamController<AuthUser?> _authStateController =
      StreamController<AuthUser?>.broadcast(sync: true);
  AuthUser? _currentUser;
  String? requestedPhoneNumber;
  String? requestedLanguageCode;
  String? confirmedCode;
  int sendVerificationCodeCallCount = 0;
  final AuthFailure? sendFailure;
  final AuthFailure? confirmFailure;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> authStateChanges() => _authStateController.stream;

  @override
  Future<void> sendVerificationCode(
    String phoneNumber, {
    required String languageCode,
  }) async {
    sendVerificationCodeCallCount++;
    requestedPhoneNumber = phoneNumber;
    requestedLanguageCode = languageCode;
    final failure = sendFailure;
    if (failure != null) {
      throw failure;
    }
  }

  @override
  Future<void> confirmVerificationCode(String code) async {
    confirmedCode = code;
    final failure = confirmFailure;
    if (failure != null) {
      throw failure;
    }
    _currentUser = const AuthUser(
      uid: 'test-user',
      phoneNumber: '+212600000001',
    );
    _authStateController.add(_currentUser);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _authStateController.add(null);
  }

  Future<void> dispose() => _authStateController.close();
}

class _FakeAccountOnboardingRepository implements AccountOnboardingRepository {
  _FakeAccountOnboardingRepository({
    this.resolution = const AccountResolution(
      phoneNumber: '+212600000001',
      profile: null,
      invitations: [],
    ),
    this.pendingInvitation,
  });

  final AccountResolution resolution;
  final ResidenceInvitation? pendingInvitation;
  List<ResidenceInvitation> acceptedInvitations = [];
  String? acceptedFirstName;
  String? acceptedLastName;
  String? acceptedApartmentId;

  @override
  Future<AccountResolution> loadResolution(AuthUser user) async => resolution;

  @override
  Future<UserProfile?> loadProfile(AuthUser user) async => resolution.profile;

  @override
  Future<ResidenceInvitation?> loadPendingInvitation({
    required AuthUser user,
    required String residenceId,
    required String residenceName,
    required String residenceAddress,
  }) async {
    return pendingInvitation?.residenceId == residenceId
        ? pendingInvitation
        : null;
  }

  @override
  Future<void> acceptInvitations({
    required AuthUser user,
    required List<ResidenceInvitation> invitations,
    required String firstName,
    required String lastName,
  }) async {
    acceptedInvitations = invitations;
    acceptedFirstName = firstName;
    acceptedLastName = lastName;
  }

  @override
  Future<void> acceptInvitation({
    required AuthUser user,
    required ResidenceInvitation invitation,
    String? firstName,
    String? lastName,
    required String apartmentId,
  }) async {
    acceptedInvitations = [invitation];
    acceptedFirstName = firstName;
    acceptedLastName = lastName;
    acceptedApartmentId = apartmentId;
  }
}

class _FakeAccountDeletionRepository implements AccountDeletionRepository {
  AuthUser? requestedUser;
  List<String> requestedResidenceIds = const [];

  @override
  Future<void> requestDeletion({
    required AuthUser user,
    required List<String> residenceIds,
  }) async {
    requestedUser = user;
    requestedResidenceIds = List.unmodifiable(residenceIds);
  }
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({ResidentProfile? profile})
    : profile =
          profile ??
          const ResidentProfile(
            firstName: 'أمين',
            lastName: 'المريني',
            phoneNumber: '+212 6 12 34 56 78',
            residences: [
              ProfileResidence(
                id: 'test-residence',
                name: 'إقامة الاختبار',
                apartmentNumber: '12',
              ),
            ],
          );

  ResidentProfile profile;

  @override
  Future<ResidentProfile> load({
    required AuthUser user,
    required ResidenceContext residenceContext,
  }) async {
    return profile;
  }

  @override
  Future<void> updateNames({
    required AuthUser user,
    required List<String> residenceIds,
    required String firstName,
    required String lastName,
  }) async {
    profile = ResidentProfile(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: profile.phoneNumber,
      residences: profile.residences,
    );
  }
}

class _FakeWhatsAppSupportRepository implements WhatsAppSupportRepository {
  final _changes = StreamController<bool>.broadcast();
  final answers = <bool>[];
  final writes = <bool>[];
  bool _enabled = false;

  @override
  Stream<bool> watchEnabled(String userId) async* {
    yield _enabled;
    yield* _changes.stream;
  }

  @override
  Future<void> answerPrompt(String userId, bool enabled) async {
    answers.add(enabled);
    _enabled = enabled;
    _changes.add(enabled);
  }

  @override
  Future<void> setEnabled(String userId, bool enabled) async {
    writes.add(enabled);
    _enabled = enabled;
    _changes.add(enabled);
  }

  Future<void> dispose() => _changes.close();
}

class _FakeResidenceSetupRepository implements ResidenceSetupRepository {
  _FakeResidenceSetupRepository({
    this.residence,
    this.offerWhatsAppSupport = false,
    this.onJoin,
  });

  final ResidenceCodeSummary? residence;
  final bool offerWhatsAppSupport;
  final VoidCallback? onJoin;
  CreateResidenceInput? createdInput;
  ResidenceCodeSummary? requestedResidence;
  String? requestedApartmentId;

  @override
  Future<CreatedResidence> createResidence({
    required AuthUser user,
    required CreateResidenceInput input,
  }) async {
    createdInput = input;
    return CreatedResidence(
      residenceId: 'created-residence',
      joinCode: '48273165',
      offerWhatsAppSupport: offerWhatsAppSupport,
    );
  }

  @override
  Future<ResidenceCodeSummary?> findByCode(String code) async {
    if (residence?.code == normalizeResidenceCode(code)) {
      return residence;
    }
    return null;
  }

  @override
  Future<void> requestToJoin({
    required AuthUser user,
    required ResidenceCodeSummary residence,
    String? firstName,
    String? lastName,
    required String apartmentId,
  }) async {
    requestedResidence = residence;
    requestedApartmentId = apartmentId;
    onJoin?.call();
  }
}

class _CreatedInvitation {
  const _CreatedInvitation({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.apartmentId,
  });

  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String apartmentId;
}

class _FakeResidenceMembersRepository implements ResidenceMembersRepository {
  static const initialData = ResidenceMembersData(
    buildings: [
      ResidenceBuilding(
        id: 'main-building',
        nameAr: 'العمارة الرئيسية',
        nameEn: 'Main building',
        floors: [
          ResidenceFloor(
            id: 'ground-floor',
            nameAr: 'الطابق الأرضي',
            nameEn: 'Ground floor',
            apartments: [
              ResidenceApartment(
                id: 'apartment-01',
                number: '01',
                floorId: 'ground-floor',
                buildingId: 'main-building',
              ),
              ResidenceApartment(
                id: 'apartment-02',
                number: '02',
                floorId: 'ground-floor',
                buildingId: 'main-building',
              ),
            ],
          ),
          ResidenceFloor(
            id: 'first-floor',
            nameAr: 'الطابق الأول',
            nameEn: 'First floor',
            apartments: [
              ResidenceApartment(
                id: 'apartment-11',
                number: '11',
                floorId: 'first-floor',
                buildingId: 'main-building',
              ),
              ResidenceApartment(
                id: 'apartment-12',
                number: '12',
                floorId: 'first-floor',
                buildingId: 'main-building',
              ),
            ],
          ),
          ResidenceFloor(
            id: 'second-floor',
            nameAr: 'الطابق الثاني',
            nameEn: 'Second floor',
            apartments: [
              ResidenceApartment(
                id: 'apartment-21',
                number: '21',
                floorId: 'second-floor',
                buildingId: 'main-building',
              ),
              ResidenceApartment(
                id: 'apartment-22',
                number: '22',
                floorId: 'second-floor',
                buildingId: 'main-building',
              ),
              ResidenceApartment(
                id: 'apartment-23',
                number: '23',
                floorId: 'second-floor',
                buildingId: 'main-building',
              ),
            ],
          ),
        ],
      ),
    ],
    members: [
      ResidenceMember(
        id: 'test-user',
        name: 'يوسف العلوي',
        phone: '+212 6 12 34 56 78',
        role: ResidenceMemberRole.president,
        apartmentId: 'apartment-12',
      ),
      ResidenceMember(
        id: 'member-karim',
        name: 'كريم التازي',
        phone: '+212 6 56 78 90 12',
        role: ResidenceMemberRole.resident,
      ),
    ],
  );

  ResidenceMembersData data = initialData;
  final List<_CreatedInvitation> createdInvitations = [];
  ValueChanged<String>? onPresidencyTransferred;
  int presidencyTransferCount = 0;
  int loadCount = 0;
  bool? lastIncludeInvitations;

  @override
  Future<int> countApartments(String residenceId) async =>
      data.apartments.length;

  @override
  Future<ResidenceMembersData> load(
    String residenceId, {
    bool includeInvitations = true,
  }) async {
    loadCount += 1;
    lastIncludeInvitations = includeInvitations;
    return data;
  }

  @override
  Future<void> createInvitation({
    required String residenceId,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String apartmentId,
  }) async {
    createdInvitations.add(
      _CreatedInvitation(
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        apartmentId: apartmentId,
      ),
    );
    final normalizedPhone = normalizePhoneNumber(phoneNumber);
    data = ResidenceMembersData(
      buildings: data.buildings,
      members: data.members,
      pendingInvitations: [
        ...data.pendingInvitations,
        ResidencePendingInvitation(
          id: normalizedPhone,
          name: '$firstName $lastName'.trim(),
          phone: normalizedPhone,
          apartmentId: apartmentId,
        ),
      ],
    );
  }

  @override
  Future<void> deleteInvitation({
    required String residenceId,
    required String invitationId,
  }) async {
    data = ResidenceMembersData(
      buildings: data.buildings,
      members: data.members,
      pendingInvitations: data.pendingInvitations
          .where((invitation) => invitation.id != invitationId)
          .toList(growable: false),
    );
  }

  @override
  Future<void> assignApartment({
    required String residenceId,
    required String memberId,
    required String? apartmentId,
  }) async {
    data = ResidenceMembersData(
      buildings: data.buildings,
      pendingInvitations: data.pendingInvitations,
      members: [
        for (final member in data.members)
          ResidenceMember(
            id: member.id,
            name: member.name,
            phone: member.phone,
            role: member.role,
            hasPresidentPermissions: member.hasPresidentPermissions,
            apartmentId: member.id == memberId
                ? apartmentId
                : member.apartmentId,
          ),
      ],
    );
  }

  @override
  Future<void> addApartment({
    required String residenceId,
    required String buildingId,
    required String floorId,
    required String number,
    required ResidenceDuesTrackingStatus duesTrackingStatus,
    required String? firstUnpaidPeriodKey,
    required String currentPeriodKey,
    required int defaultAmount,
  }) async {
    data = ResidenceMembersData(
      buildings: [
        for (final building in data.buildings)
          ResidenceBuilding(
            id: building.id,
            nameAr: building.nameAr,
            nameEn: building.nameEn,
            floors: [
              for (final floor in building.floors)
                ResidenceFloor(
                  id: floor.id,
                  nameAr: floor.nameAr,
                  nameEn: floor.nameEn,
                  apartments: [
                    ...floor.apartments,
                    if (building.id == buildingId && floor.id == floorId)
                      ResidenceApartment(
                        id: 'apartment-$floorId-$number',
                        number: number,
                        floorId: floorId,
                        buildingId: buildingId,
                        duesTrackingStatus: duesTrackingStatus,
                        duesTrackingStartPeriodKey:
                            duesTrackingStatus ==
                                ResidenceDuesTrackingStatus.active
                            ? firstUnpaidPeriodKey ?? currentPeriodKey
                            : '',
                      ),
                  ],
                ),
            ],
          ),
      ],
      members: data.members,
      pendingInvitations: data.pendingInvitations,
    );
  }

  @override
  Future<void> startApartmentDuesTracking({
    required String residenceId,
    required ResidenceApartment apartment,
    required String? firstUnpaidPeriodKey,
    required String currentPeriodKey,
    required int defaultAmount,
  }) async {
    data = ResidenceMembersData(
      buildings: [
        for (final building in data.buildings)
          ResidenceBuilding(
            id: building.id,
            nameAr: building.nameAr,
            nameEn: building.nameEn,
            floors: [
              for (final floor in building.floors)
                ResidenceFloor(
                  id: floor.id,
                  nameAr: floor.nameAr,
                  nameEn: floor.nameEn,
                  apartments: [
                    for (final item in floor.apartments)
                      item.id == apartment.id
                          ? ResidenceApartment(
                              id: item.id,
                              number: item.number,
                              floorId: item.floorId,
                              buildingId: item.buildingId,
                              createdAt: item.createdAt,
                              duesTrackingStatus:
                                  ResidenceDuesTrackingStatus.active,
                              duesTrackingStartPeriodKey:
                                  firstUnpaidPeriodKey ?? currentPeriodKey,
                            )
                          : item,
                  ],
                ),
            ],
          ),
      ],
      members: data.members,
      pendingInvitations: data.pendingInvitations,
    );
  }

  @override
  Future<void> moveApartmentToFloor({
    required String residenceId,
    required ResidenceApartment apartment,
    required String floorId,
  }) async {
    data = ResidenceMembersData(
      buildings: [
        for (final building in data.buildings)
          ResidenceBuilding(
            id: building.id,
            nameAr: building.nameAr,
            nameEn: building.nameEn,
            floors: [
              for (final floor in building.floors)
                ResidenceFloor(
                  id: floor.id,
                  nameAr: floor.nameAr,
                  nameEn: floor.nameEn,
                  order: floor.order,
                  apartments:
                      [
                        for (final item in floor.apartments)
                          if (item.id != apartment.id) item,
                        if (building.id == apartment.buildingId &&
                            floor.id == floorId)
                          ResidenceApartment(
                            id: apartment.id,
                            number: apartment.number,
                            floorId: floorId,
                            buildingId: apartment.buildingId,
                            createdAt: apartment.createdAt,
                            duesTrackingStatus: apartment.duesTrackingStatus,
                            duesTrackingStartPeriodKey:
                                apartment.duesTrackingStartPeriodKey,
                            openingPaidThroughPeriodKey:
                                apartment.openingPaidThroughPeriodKey,
                          ),
                      ]..sort(
                        (first, second) => compareResidenceApartmentNumbers(
                          first.number,
                          second.number,
                        ),
                      ),
                ),
            ],
          ),
      ],
      members: data.members,
      pendingInvitations: data.pendingInvitations,
    );
  }

  @override
  Future<void> deleteApartment({
    required String residenceId,
    required ResidenceApartment apartment,
  }) async {
    data = ResidenceMembersData(
      buildings: [
        for (final building in data.buildings)
          ResidenceBuilding(
            id: building.id,
            nameAr: building.nameAr,
            nameEn: building.nameEn,
            floors: [
              for (final floor in building.floors)
                ResidenceFloor(
                  id: floor.id,
                  nameAr: floor.nameAr,
                  nameEn: floor.nameEn,
                  apartments: floor.apartments
                      .where((item) => item.id != apartment.id)
                      .toList(),
                ),
            ],
          ),
      ],
      members: data.members,
      pendingInvitations: data.pendingInvitations,
    );
  }

  @override
  Future<void> removeMember({
    required String residenceId,
    required String memberId,
  }) async {
    data = ResidenceMembersData(
      buildings: data.buildings,
      pendingInvitations: data.pendingInvitations,
      members: data.members.where((member) => member.id != memberId).toList(),
    );
  }

  @override
  Future<void> changeRole({
    required String residenceId,
    required String memberId,
    required ResidenceMemberRole role,
  }) async {
    data = ResidenceMembersData(
      buildings: data.buildings,
      pendingInvitations: data.pendingInvitations,
      members: [
        for (final member in data.members)
          ResidenceMember(
            id: member.id,
            name: member.name,
            phone: member.phone,
            role: member.id == memberId ? role : member.role,
            hasPresidentPermissions: member.hasPresidentPermissions,
            apartmentId: member.apartmentId,
          ),
      ],
    );
  }

  @override
  Future<void> setPresidentPermissions({
    required String residenceId,
    required String memberId,
    required bool enabled,
  }) async {
    data = ResidenceMembersData(
      buildings: data.buildings,
      pendingInvitations: data.pendingInvitations,
      members: [
        for (final member in data.members)
          ResidenceMember(
            id: member.id,
            name: member.name,
            phone: member.phone,
            role: member.role,
            hasPresidentPermissions: member.id == memberId
                ? enabled
                : member.hasPresidentPermissions,
            apartmentId: member.apartmentId,
          ),
      ],
    );
  }

  @override
  Future<void> transferPresidency({
    required String residenceId,
    required String actorId,
    required String? currentPresidentId,
    required String newPresidentId,
  }) async {
    presidencyTransferCount++;
    data = ResidenceMembersData(
      buildings: data.buildings,
      pendingInvitations: data.pendingInvitations,
      members: [
        for (final member in data.members)
          ResidenceMember(
            id: member.id,
            name: member.name,
            phone: member.phone,
            role: member.id == currentPresidentId
                ? ResidenceMemberRole.resident
                : member.id == newPresidentId
                ? ResidenceMemberRole.president
                : member.role,
            hasPresidentPermissions:
                member.id == currentPresidentId || member.id == newPresidentId
                ? false
                : member.hasPresidentPermissions,
            apartmentId: member.apartmentId,
          ),
      ],
    );
    onPresidencyTransferred?.call(newPresidentId);
  }
}

class _FakeResidenceFinanceRepository implements ResidenceFinanceRepository {
  _FakeResidenceFinanceRepository() {
    final now = DateTime.now();
    transactions = [
      ResidenceTransaction(
        id: 'dues-july',
        type: ResidenceTransactionType.income,
        amount: 150,
        date: DateTime(now.year, now.month, 5),
        name: '',
        source: ResidenceTransactionSource.dues,
        apartmentNumber: '01',
        periodKey: residenceDuesPeriodKey(now),
        periodEndKey: residenceDuesPeriodKey(DateTime(now.year, now.month + 3)),
        recordedBy: 'test-user',
      ),
      ResidenceTransaction(
        id: 'elevator-service-july',
        type: ResidenceTransactionType.expense,
        amount: 80,
        date: DateTime(now.year, now.month, 4),
        name: 'صيانة المصعد',
        source: ResidenceTransactionSource.manual,
        expenseCategory: ResidenceExpenseCategory.maintenance,
        note: 'تمت صيانة محرك المصعد',
        supportingDocument: 'فاتورة-صيانة.pdf',
        attachmentStoragePath:
            'residences/test-residence/attachments/finance-elevator-service-july/content',
        attachmentContentType: 'application/pdf',
        attachmentSizeBytes: 2048,
        recordedBy: 'test-user',
      ),
      ResidenceTransaction(
        id: 'other-income',
        type: ResidenceTransactionType.income,
        amount: 50,
        date: DateTime(now.year, now.month, 3),
        name: 'كراء السطح',
        source: ResidenceTransactionSource.manual,
        recordedBy: 'test-user',
      ),
    ];
  }

  late List<ResidenceTransaction> transactions;
  Future<void>? addTransactionBarrier;
  Future<void>? loadBarrier;
  var _nextId = 1;

  @override
  Future<ResidenceFinances> load(
    String residenceId, {
    required Set<String> activeTrackedApartmentIds,
  }) async {
    await loadBarrier;
    return ResidenceFinances.fromTransactions(
      transactions: transactions,
      paidResidents: 1,
      totalResidents: 7,
    );
  }

  @override
  Future<void> addManualTransaction({
    required String residenceId,
    required ResidenceFinanceInput input,
    required String recordedBy,
  }) async {
    await addTransactionBarrier;
    transactions = [
      ...transactions,
      _transactionFromInput(
        id: 'manual-${_nextId++}',
        input: input,
        recordedBy: recordedBy,
      ),
    ];
  }

  @override
  Future<void> setOpeningBalance({
    required String residenceId,
    required num amount,
    required DateTime date,
    required String recordedBy,
  }) async {
    transactions = [
      for (final transaction in transactions)
        if (!transaction.isOpeningBalance) transaction,
      ResidenceTransaction(
        id: 'opening-balance',
        type: ResidenceTransactionType.income,
        amount: amount,
        date: date,
        name: 'openingBalance',
        source: ResidenceTransactionSource.openingBalance,
        recordedBy: recordedBy,
      ),
    ];
  }

  @override
  Future<void> deleteOpeningBalance({required String residenceId}) async {
    transactions = [
      for (final transaction in transactions)
        if (!transaction.isOpeningBalance) transaction,
    ];
  }

  @override
  Future<void> updateManualTransaction({
    required String residenceId,
    required String transactionId,
    required ResidenceFinanceInput input,
  }) async {
    transactions = [
      for (final transaction in transactions)
        if (transaction.id == transactionId)
          _transactionFromInput(
            id: transactionId,
            input: input,
            recordedBy: transaction.recordedBy,
          )
        else
          transaction,
    ];
  }

  @override
  Future<void> deleteManualTransaction({
    required String residenceId,
    required String transactionId,
  }) async {
    transactions = [
      for (final transaction in transactions)
        if (transaction.id != transactionId) transaction,
    ];
  }

  ResidenceTransaction _transactionFromInput({
    required String id,
    required ResidenceFinanceInput input,
    required String recordedBy,
  }) {
    return ResidenceTransaction(
      id: id,
      type: input.type,
      amount: input.amount,
      date: input.date,
      name: input.name.trim(),
      source: ResidenceTransactionSource.manual,
      expenseCategory: input.expenseCategory,
      note: input.note.trim(),
      supportingDocument: input.attachmentUpload == null
          ? input.supportingDocument.trim()
          : residenceTransactionAttachmentName(id),
      attachmentStoragePath: input.attachmentUpload == null
          ? ''
          : 'residences/test-residence/attachments/finance-$id/content',
      attachmentContentType: input.attachmentUpload?.contentType ?? '',
      attachmentSizeBytes: input.attachmentUpload?.bytes.lengthInBytes ?? 0,
      recordedBy: recordedBy,
    );
  }
}

class _FakePaymentReceiptRepository implements PaymentReceiptRepository {
  const _FakePaymentReceiptRepository();

  @override
  Future<PaymentReceipt> load(String receiptId) async {
    return PaymentReceipt(
      id: receiptId,
      residenceId: 'test-residence',
      residenceName: 'الاختبار',
      apartmentNumber: '01',
      amount: 300,
      periodKeys: const ['2026-08'],
      paidAt: DateTime(2026, 8, 15),
      note: '',
    );
  }
}

class _NeverCompletingPaymentReceiptRepository
    implements PaymentReceiptRepository {
  const _NeverCompletingPaymentReceiptRepository();

  @override
  Future<PaymentReceipt> load(String receiptId) =>
      Completer<PaymentReceipt>().future;
}

class _FakeResidenceDuesRepository implements ResidenceDuesRepository {
  _FakeResidenceDuesRepository() {
    final periodKey = residenceDuesPeriodKey(DateTime.now());
    overview = ResidenceDuesOverview(
      dues: [
        ResidenceDue(
          id: '${periodKey}_apartment-01',
          apartmentId: 'apartment-01',
          apartmentNumber: '01',
          periodKey: periodKey,
          amountDue: 150,
          amountPaid: 0,
          status: ResidenceDueStatus.unpaid,
        ),
        ResidenceDue(
          id: '${periodKey}_apartment-02',
          apartmentId: 'apartment-02',
          apartmentNumber: '02',
          periodKey: periodKey,
          amountDue: 150,
          amountPaid: 150,
          status: ResidenceDueStatus.paid,
        ),
      ],
      payments: [
        ResidenceDuePayment(
          id: 'payment-apartment-02',
          dueId: '${periodKey}_apartment-02',
          apartmentId: 'apartment-02',
          apartmentNumber: '02',
          amount: 150,
          paidAt: DateTime.now(),
          note: '',
          recordedBy: 'test-user',
        ),
      ],
    );
  }

  @override
  Future<void> exemptApartmentDues({
    required String residenceId,
    required String apartmentId,
    int? monthCount,
  }) async {
    final selected = selectDuesForExemption(
      overview.dues,
      apartmentId: apartmentId,
      monthCount: monthCount,
    ).map((due) => due.id).toSet();
    overview = ResidenceDuesOverview(
      dues: overview.dues
          .map(
            (due) => selected.contains(due.id) ? due.copyWithExemption() : due,
          )
          .toList(),
      payments: overview.payments,
    );
  }

  @override
  Future<void> publishMissingReceipts({
    required String residenceId,
    required String residenceName,
    required String residenceAddress,
    required String residenceCity,
    required List<ResidenceDuePaymentGroup> paymentGroups,
  }) async {}

  late ResidenceDuesOverview overview;
  int ensurePeriodCallCount = 0;

  @override
  Future<void> ensurePeriod({
    required String residenceId,
    required String periodKey,
    required int defaultAmount,
    required List<ResidenceApartment> apartments,
  }) async {
    ensurePeriodCallCount++;
    final existingApartmentIds = {
      for (final due in overview.dues)
        if (due.periodKey == periodKey) due.apartmentId,
    };
    overview = ResidenceDuesOverview(
      dues: [
        ...overview.dues,
        for (final apartment in apartments)
          if (!existingApartmentIds.contains(apartment.id))
            ResidenceDue(
              id: '${periodKey}_${apartment.id}',
              apartmentId: apartment.id,
              apartmentNumber: apartment.number,
              periodKey: periodKey,
              amountDue: defaultAmount,
              amountPaid: 0,
              status: ResidenceDueStatus.unpaid,
            ),
      ],
      payments: overview.payments,
    );
  }

  @override
  Future<ResidenceDuesOverview> load({
    required String residenceId,
    String? apartmentId,
  }) async {
    if (apartmentId == null) return overview;
    return ResidenceDuesOverview(
      dues: overview.dues
          .where((due) => due.apartmentId == apartmentId)
          .toList(),
      payments: overview.payments
          .where((payment) => payment.apartmentId == apartmentId)
          .toList(),
    );
  }

  @override
  Future<PaymentReceipt> recordApartmentPayment({
    required String residenceId,
    required String residenceName,
    required String residenceAddress,
    required String residenceCity,
    required String apartmentId,
    required String apartmentNumber,
    required int amount,
    required int defaultAmount,
    required String currentPeriodKey,
    required DateTime paidAt,
    required String note,
    required String recordedBy,
    String supportingDocument = '',
    ResidenceDocumentUpload? attachmentUpload,
  }) async {
    final apartmentDues =
        overview.dues.where((due) => due.apartmentId == apartmentId).toList()
          ..sort(
            (first, second) => first.periodKey.compareTo(second.periodKey),
          );
    final remaining = apartmentDues.fold(
      0,
      (total, due) => total + due.remainingAmount,
    );
    final advanceAmount = amount > remaining ? amount - remaining : 0;
    if (advanceAmount > 0 &&
        (defaultAmount == 0 || advanceAmount % defaultAmount != 0)) {
      throw const ResidenceDuesFailure('invalid-advance-amount');
    }
    var lastPeriod = currentPeriodKey;
    for (final due in apartmentDues) {
      if (due.periodKey.compareTo(lastPeriod) > 0) lastPeriod = due.periodKey;
    }
    var futurePeriod = _testPeriodDate(lastPeriod);
    final futureDues = <ResidenceDue>[];
    for (
      var index = 0;
      index < (defaultAmount == 0 ? 0 : advanceAmount ~/ defaultAmount);
      index++
    ) {
      futurePeriod = DateTime(futurePeriod.year, futurePeriod.month + 1);
      final periodKey = residenceDuesPeriodKey(futurePeriod);
      futureDues.add(
        ResidenceDue(
          id: '${periodKey}_$apartmentId',
          apartmentId: apartmentId,
          apartmentNumber: apartmentNumber,
          periodKey: periodKey,
          amountDue: defaultAmount,
          amountPaid: 0,
          status: ResidenceDueStatus.unpaid,
        ),
      );
    }
    var unallocated = amount;
    final updatedById = <String, ResidenceDue>{};
    final payments = <ResidenceDuePayment>[];
    final paymentGroupId = 'payment-group-${overview.payments.length + 1}';
    for (final due in [
      ...apartmentDues.where((due) => due.remainingAmount > 0),
      ...futureDues,
    ]) {
      if (unallocated == 0) break;
      final allocated = unallocated < due.remainingAmount
          ? unallocated
          : due.remainingAmount;
      updatedById[due.id] = due.copyWithPayment(allocated);
      payments.add(
        ResidenceDuePayment(
          id: 'payment-${overview.payments.length + payments.length + 1}',
          dueId: due.id,
          apartmentId: apartmentId,
          apartmentNumber: apartmentNumber,
          amount: allocated,
          paidAt: paidAt,
          note: note,
          recordedBy: recordedBy,
          paymentGroupId: paymentGroupId,
          supportingDocument: attachmentUpload == null
              ? supportingDocument
              : residenceTransactionAttachmentName(paymentGroupId),
          attachmentStoragePath: attachmentUpload == null
              ? ''
              : 'residences/$residenceId/attachments/dues-$paymentGroupId/content',
          attachmentContentType: attachmentUpload?.contentType ?? '',
          attachmentSizeBytes: attachmentUpload?.bytes.lengthInBytes ?? 0,
        ),
      );
      unallocated -= allocated;
    }
    if (unallocated != 0) {
      throw const ResidenceDuesFailure('invalid-payment-amount');
    }
    overview = ResidenceDuesOverview(
      dues: [
        for (final item in overview.dues) updatedById[item.id] ?? item,
        for (final due in futureDues) updatedById[due.id]!,
      ],
      payments: [...payments.reversed, ...overview.payments],
    );
    return PaymentReceipt(
      id: paymentGroupId,
      residenceId: residenceId,
      residenceName: residenceName,
      residenceAddress: residenceAddress,
      apartmentNumber: apartmentNumber,
      amount: amount,
      periodKeys: payments
          .map((payment) => payment.dueId.split('_').first)
          .toList(growable: false),
      paidAt: paidAt,
      note: note,
    );
  }

  @override
  Future<void> deletePaymentGroup({
    required String residenceId,
    required String paymentGroupId,
  }) async {
    final payments = overview.payments
        .where((payment) => payment.paymentGroupId == paymentGroupId)
        .toList();
    if (payments.isEmpty) {
      throw const ResidenceDuesFailure('payment-not-found');
    }
    final amountsByDueId = <String, int>{};
    for (final payment in payments) {
      amountsByDueId.update(
        payment.dueId,
        (amount) => amount + payment.amount,
        ifAbsent: () => payment.amount,
      );
    }
    final currentPeriodKey = residenceDuesPeriodKey(DateTime.now());
    final updatedDues = <ResidenceDue>[];
    for (final due in overview.dues) {
      final deletedAmount = amountsByDueId[due.id];
      if (deletedAmount == null) {
        updatedDues.add(due);
        continue;
      }
      final amountPaid = due.amountPaid - deletedAmount;
      if (amountPaid == 0 && due.periodKey.compareTo(currentPeriodKey) > 0) {
        continue;
      }
      updatedDues.add(
        ResidenceDue(
          id: due.id,
          apartmentId: due.apartmentId,
          apartmentNumber: due.apartmentNumber,
          periodKey: due.periodKey,
          amountDue: due.amountDue,
          amountPaid: amountPaid,
          status: amountPaid == 0
              ? ResidenceDueStatus.unpaid
              : amountPaid == due.amountDue
              ? ResidenceDueStatus.paid
              : ResidenceDueStatus.partial,
        ),
      );
    }
    overview = ResidenceDuesOverview(
      dues: updatedDues,
      payments: overview.payments
          .where((payment) => payment.paymentGroupId != paymentGroupId)
          .toList(),
    );
  }
}

DateTime _testPeriodDate(String periodKey) {
  final parts = periodKey.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]));
}

class _FakeResidenceInvitationRepository
    implements ResidenceInvitationRepository {
  ResidenceGroupInvitation invitation = const ResidenceGroupInvitation(
    residenceId: 'test-residence',
    joinCode: '48273165',
    joinRequestsEnabled: true,
  );

  @override
  Future<ResidenceGroupInvitation> load(String residenceId) async => invitation;

  @override
  Future<void> setJoiningEnabled(String residenceId, bool enabled) async {
    invitation = ResidenceGroupInvitation(
      residenceId: residenceId,
      joinCode: invitation.joinCode,
      joinRequestsEnabled: enabled,
    );
  }
}

class _FakeResidenceSettingsRepository implements ResidenceSettingsRepository {
  ResidenceSettings settings = const ResidenceSettings(
    residenceId: 'test-residence',
    joinCode: '48273165',
    name: 'إقامة الاختبار',
    address: 'شارع الاختبار',
    city: '6141010',
    establishmentYear: 2018,
    defaultSubscriptionAmount: 150,
    invitationUrl: 'https://darjar.app/join/48273165',
    joinRequestsEnabled: true,
    hasImage: false,
    buildings: [
      ResidenceBuildingConfiguration(
        id: 'main-building',
        name: 'المبنى الرئيسي',
        floorCount: 3,
      ),
    ],
    managementOrganization: 'أمين المريني',
    managementPhone: '+212600000001',
    bankName: 'البنك المغربي',
    bankAccount: '007 810 0000000000000000 00',
  );

  ResidenceSettingsFailure? loadFailure;

  @override
  Future<ResidenceSettings> load(String residenceId) async {
    if (loadFailure case final ResidenceSettingsFailure failure) throw failure;
    return settings;
  }

  @override
  Future<void> save(ResidenceSettings settings) async {
    this.settings = settings;
  }
}

class _FakeResidenceContextRepository implements ResidenceContextRepository {
  _FakeResidenceContextRepository({
    this.context = _defaultResidenceContext,
    this.setActiveResidenceBarrier,
  });

  ResidenceContext context;
  final Completer<void>? setActiveResidenceBarrier;
  String? selectedResidenceId;

  @override
  Future<ResidenceContext> load(AuthUser user) async => context;

  @override
  Future<bool> hasActiveMembership({
    required AuthUser user,
    required String residenceId,
  }) async {
    return context.residences.any((residence) => residence.id == residenceId);
  }

  @override
  Future<void> setActiveResidence({
    required AuthUser user,
    required String residenceId,
  }) async {
    await setActiveResidenceBarrier?.future;
    selectedResidenceId = residenceId;
    context = ResidenceContext(
      residences: context.residences,
      activeResidenceId: residenceId,
      invitations: context.invitations,
      professionalServiceId: context.professionalServiceId,
    );
  }

  @override
  Future<void> leaveResidence({
    required AuthUser user,
    required String residenceId,
  }) async {
    final remaining = context.residences
        .where((residence) => residence.id != residenceId)
        .toList();
    context = ResidenceContext(
      residences: remaining,
      activeResidenceId: context.activeResidenceId == residenceId
          ? remaining.firstOrNull?.id
          : context.activeResidenceId,
      invitations: context.invitations,
      supportResidence: context.supportResidence,
    );
  }
}

class _FakeResidenceDocumentsRepository
    implements ResidenceDocumentsRepository {
  _FakeResidenceDocumentsRepository({
    List<ResidenceDocument>? initialDocuments,
    this.uploadBarrier,
  }) : documents =
           initialDocuments ??
           [
             ResidenceDocument(
               id: 'rules',
               title: 'القانون الداخلي',
               originalFileName: 'rules.pdf',
               storagePath: 'residences/test-residence/documents/rules/content',
               contentType: 'application/pdf',
               sizeBytes: 2048,
               uploadedBy: 'test-user',
               createdAt: DateTime(2026, 7, 20),
               updatedAt: DateTime(2026, 7, 20),
             ),
             ResidenceDocument(
               id: 'meeting',
               title: 'محضر الاجتماع',
               originalFileName: 'meeting.png',
               storagePath:
                   'residences/test-residence/documents/meeting/content',
               contentType: 'image/png',
               sizeBytes: 4096,
               uploadedBy: 'test-user',
               createdAt: DateTime(2026, 7, 18),
               updatedAt: DateTime(2026, 7, 18),
             ),
           ];

  final List<ResidenceDocument> documents;
  final Completer<void>? uploadBarrier;
  final _changes = StreamController<List<ResidenceDocument>>.broadcast();

  @override
  Stream<List<ResidenceDocument>> watch(
    String residenceId, {
    int? limit,
  }) async* {
    List<ResidenceDocument> visibleDocuments(List<ResidenceDocument> items) =>
        List.unmodifiable(limit == null ? items : items.take(limit));
    yield visibleDocuments(documents);
    yield* _changes.stream.map(visibleDocuments);
  }

  @override
  Future<List<ResidenceTransactionAttachment>> loadAttachments(
    String residenceId,
  ) async {
    final date = DateTime(2026, 7, 19);
    final id = 'elevator-service-july';
    final title = residenceTransactionAttachmentName(id);
    return [
      ResidenceTransactionAttachment(
        id: 'finance-$id',
        isIncome: false,
        date: date,
        document: ResidenceDocument(
          id: 'attachment-$id',
          title: title,
          originalFileName: title,
          storagePath:
              'residences/$residenceId/attachments/finance-$id/content',
          contentType: 'application/pdf',
          sizeBytes: 2048,
          uploadedBy: 'test-user',
          createdAt: date,
          updatedAt: date,
        ),
      ),
    ];
  }

  @override
  Future<void> upload({
    required String residenceId,
    required String uploadedBy,
    required ResidenceDocumentUpload upload,
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(0.5);
    await uploadBarrier?.future;
    documents.insert(
      0,
      ResidenceDocument(
        id: 'uploaded-${documents.length + 1}',
        title: upload.title,
        originalFileName: upload.originalFileName,
        storagePath:
            'residences/$residenceId/documents/uploaded-${documents.length + 1}/content',
        contentType: upload.contentType,
        sizeBytes: upload.bytes.lengthInBytes,
        uploadedBy: uploadedBy,
        createdAt: DateTime(2026, 7, 29),
        updatedAt: DateTime(2026, 7, 29),
      ),
    );
    onProgress?.call(1);
    _emit();
  }

  @override
  Future<void> updateTitle({
    required String residenceId,
    required String documentId,
    required String title,
  }) async {
    final index = documents.indexWhere((document) => document.id == documentId);
    final document = documents[index];
    documents[index] = ResidenceDocument(
      id: document.id,
      title: title,
      originalFileName: document.originalFileName,
      storagePath: document.storagePath,
      contentType: document.contentType,
      sizeBytes: document.sizeBytes,
      uploadedBy: document.uploadedBy,
      createdAt: document.createdAt,
      updatedAt: DateTime(2026, 7, 29),
    );
    _emit();
  }

  @override
  Future<void> delete({
    required String residenceId,
    required ResidenceDocument document,
  }) async {
    documents.removeWhere((item) => item.id == document.id);
    _emit();
  }

  @override
  Future<Uint8List> download(ResidenceDocument document) async =>
      Uint8List.fromList([1, 2, 3]);

  void _emit() => _changes.add(List.unmodifiable(documents));
}

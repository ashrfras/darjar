import 'dart:async';

import 'package:darjar/app/localization/generated/app_localizations.dart';
import 'package:darjar/app/routing/app_router.dart';
import 'package:darjar/core/widgets/darjar_button.dart';
import 'package:darjar/core/widgets/darjar_page_header.dart';
import 'package:darjar/features/assemblies/data/general_assembly_repository.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/presentation/general_assemblies_page.dart';
import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';
import 'package:darjar/features/community/data/community_repository.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:darjar/features/residence/data/residence_members_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _residence = UserResidence(
  id: 'residence',
  name: 'دار الياسمين',
  address: 'شارع محمد الخامس',
  city: '4421010',
  role: 'deputy',
  hasPresidentPermissions: true,
  apartmentId: '',
  presidentId: 'president',
);

final _assembly = GeneralAssembly(
  id: 'assembly',
  kind: GeneralAssemblyKind.ordinary,
  firstMeeting: DateTime.utc(2026, 12, 18, 18),
  secondMeeting: DateTime.utc(2026, 12, 25, 19, 30),
  venue: 'قاعة الاجتماعات',
  agenda: ['مراجعة الميزانية', 'صيانة المصعد'],
);

final _extraordinaryAssembly = GeneralAssembly(
  id: 'extraordinary',
  kind: GeneralAssemblyKind.extraordinary,
  firstMeeting: DateTime.utc(2026, 12, 27, 19),
  venue: 'قاعة الاجتماعات',
  agenda: ['صيانة المصعد'],
);

void main() {
  testWidgets('the announcement remains editable until explicit publishing', (
    tester,
  ) async {
    final published = <String?>[];
    await _pumpAssemblies(
      tester,
      initialView: GeneralAssemblyView.details,
      published: published,
    );
    expect(find.text('الجمع العام العادي'), findsOneWidget);
    expect(find.textContaining('نادية العلوي'), findsOneWidget);
    final announce = find.text('إشعار السكان');
    await tester.ensureVisible(announce);
    await tester.tap(announce);
    await tester.pumpAndSettle();
    expect(published, isEmpty);

    final title = find.byKey(const Key('event-title-field'));
    final content = find.byKey(const Key('post-content-field'));
    final date = find.byKey(const Key('event-date-field'));
    final venue = find.byKey(const Key('event-location-field'));
    String? fieldText(Finder field) =>
        tester.widget<TextField>(field).controller?.text;
    expect(fieldText(title), 'الجمع العام العادي');
    expect(fieldText(content), contains('صيانة المصعد'));
    expect(fieldText(date), contains('18:00'));
    expect(fieldText(venue), 'قاعة الاجتماعات');
    await tester.enterText(title, 'دعوة للملاك');
    await tester.enterText(content, 'النص الذي راجعه المسيّر');
    await tester.enterText(date, 'الجمعة 18:30');
    await tester.enterText(venue, 'القاعة الرئيسية');

    final publish = find.byKey(const Key('publish-post-button'));
    await tester.ensureVisible(publish);
    await tester.tap(publish);
    await tester.pumpAndSettle();
    expect(published, [
      'دعوة للملاك\n\nالنص الذي راجعه المسيّر',
      'event',
      'residence',
      'assembly',
      'الجمعة 18:30',
      'القاعة الرئيسية',
    ]);
    expect(find.text('community feed'), findsOneWidget);
  });

  testWidgets('create follows the documents header layout on mobile and web', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await _pumpAssemblies(tester, initialView: GeneralAssemblyView.list);
    final create = find.byKey(const Key('create-general-assembly-button'));
    final header = find.byType(DarJarSubpageHeader);
    final headerAction = find.descendant(of: header, matching: create);
    expect(find.text('إدارة الجموع العامة'), findsOneWidget);
    expect(find.text('الجمع العام العادي'), findsOneWidget);
    expect(find.text('جمع عام استثنائي'), findsOneWidget);
    expect(find.text('جمع عادي'), findsNothing);
    expect(find.text('جمع استثنائي'), findsNothing);
    expect(tester.widget<DarJarButton>(create).expanded, isTrue);
    expect(
      tester.getTopLeft(create).dy,
      greaterThan(tester.getBottomLeft(header).dy),
    );
    expect(headerAction, findsNothing);

    tester.view.physicalSize = const Size(1100, 730);
    await tester.pumpAndSettle();
    expect(tester.widget<DarJarButton>(create).expanded, isFalse);
    expect(headerAction, findsOneWidget);
  });

  testWidgets('each attendance preview requests only the apartment count', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 560);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    _mockPdfPreview(tester);
    var directoryReads = 0;
    final countedResidences = <String>[];
    await _pumpAssemblies(
      tester,
      initialView: GeneralAssemblyView.details,
      onDirectoryRead: () => directoryReads++,
      countApartments: (residenceId) async {
        countedResidences.add(residenceId);
        return 14 * countedResidences.length;
      },
    );

    final invitation = find.ancestor(
      of: find.text('استدعاء الجمع العام'),
      matching: find.byType(ListTile),
    );
    expect(invitation, findsOneWidget);
    expect(tester.widget<ListTile>(invitation).subtitle, isA<Text>());
    expect(find.text('وثائق الجمع العام'), findsNothing);
    expect(find.text('التحضير للجمع العام'), findsOneWidget);
    expect(find.text('إشعار السكان'), findsOneWidget);
    expect(find.text('إعداد المحضر'), findsOneWidget);
    final attendance = find.text('ورقة الحضور');
    expect(attendance, findsOneWidget);
    final initialDirectoryReads = directoryReads;
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(attendance);
      // Asset loading runs outside the widget test's simulated clock.
      await tester.runAsync(() async {
        await tester.tap(attendance);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byType(DropdownButtonFormField<AssemblyMeeting>),
        findsNothing,
      );
      expect(find.text('حفظ في وثائق الإقامة'), findsOneWidget);
      expect(find.byIcon(Icons.ios_share_rounded), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.byType(CloseButton));
        await tester.pump(const Duration(milliseconds: 300));
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pumpAndSettle();
    }
    expect(directoryReads, initialDirectoryReads);
    expect(countedResidences, ['residence', 'residence']);

    final edit = find.text('تعديل تفاصيل الجمع العام');
    expect(find.text('إجراءات إضافية'), findsOneWidget);
    expect(find.text('حذف الجمع العام'), findsNothing);
    expect(find.byKey(const Key('edit-general-assembly-button')), findsNothing);
    await tester.ensureVisible(edit);
    expect(
      tester.getCenter(edit).dy,
      greaterThan(tester.getCenter(find.text('محضر الجمع العام')).dy),
    );
    await tester.tap(edit);
    await tester.pumpAndSettle();

    final save = find.byKey(const Key('save-general-assembly-button'));
    expect(save.hitTestable(), findsOneWidget);
    final before = tester.getCenter(save);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    expect(save.hitTestable(), findsOneWidget);
    expect(tester.getCenter(save), before);
  });

  testWidgets('the president confirms deletion and returns to the list', (
    tester,
  ) async {
    final acknowledgement = Completer<void>();
    final repository = _MockAssemblyRepository(
      deleteAcknowledgement: acknowledgement,
    );
    addTearDown(repository.dispose);
    await _pumpAssemblies(
      tester,
      initialView: GeneralAssemblyView.details,
      residence: const UserResidence(
        id: 'residence',
        name: 'دار الياسمين',
        address: '',
        city: '4421010',
        role: 'president',
        apartmentId: '',
        presidentId: 'president',
      ),
      repository: repository,
    );

    Future<void> openConfirmation() async {
      final delete = find.text('حذف الجمع العام');
      await tester.ensureVisible(delete);
      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
    }

    await openConfirmation();
    expect(repository.deleted, isFalse);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(repository.deleted, isFalse);

    await openConfirmation();
    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(repository.deleted, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    acknowledgement.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('general-assemblies-page')), findsOneWidget);
    expect(find.text('الجمع العام العادي'), findsNothing);
    expect(find.text('جمع عام استثنائي'), findsOneWidget);
  });

  testWidgets('minutes drafts resume and completed minutes can be edited', (
    tester,
  ) async {
    _mockPdfPreview(tester);
    final repository = _MockAssemblyRepository(
      initial: GeneralAssembly(
        id: _assembly.id,
        kind: _assembly.kind,
        firstMeeting: DateTime.utc(2025, 12, 1, 17),
        venue: _assembly.venue,
        agenda: ['صيانة المصعد'],
      ),
    );
    addTearDown(repository.dispose);
    await _pumpAssemblies(
      tester,
      initialView: GeneralAssemblyView.details,
      repository: repository,
    );

    Future<void> tapText(String label) async {
      final finder = find.text(label).first;
      await tester.ensureVisible(finder);
      await tester.pump();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.widgetWithText(TextFormField, label);

    Future<void> enter(String label, String value) async {
      final finder = field(label);
      await tester.ensureVisible(finder);
      await tester.enterText(finder, value);
      await tester.pumpAndSettle();
    }

    await tapText('إعداد المحضر');
    expect(find.text('الاجتماع المنعقد'), findsNothing);
    expect(field('إجمالي الملاك الحاضرين والممثلين'), findsOneWidget);
    expect(find.text('عدد الموافقين'), findsNothing);
    await enter('ملخص المداولات والقرار المتخذ', 'اتفق الملاك على الإصلاح.');
    await tapText('حفظ المسودة');
    expect(repository.current.minutes?.status, AssemblyMinutesStatus.draft);
    expect(repository.current.minutes?.quorum, isNull);
    expect(repository.current.minutes?.deliberations.single.outcome, isNull);
    final messenger = tester.state<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    );
    messenger.removeCurrentSnackBar();
    await tester.pumpAndSettle();

    final router = GoRouter.of(
      tester.element(find.byType(DarJarSubpageHeader)),
    );
    router.pop();
    await tester.pumpAndSettle();
    await tapText('استكمال المحضر');
    expect(find.text('اتفق الملاك على الإصلاح.'), findsOneWidget);
    await tapText('حفظ ومعاينة المحضر');
    expect(repository.current.minutes?.status, AssemblyMinutesStatus.draft);

    await enter('إجمالي الملاك المشتركين', '٣٠');
    await enter('إجمالي الملاك الحاضرين والممثلين', '20');
    await tapText('أؤكد انعقاد الاجتماع');
    await tapText('النصاب القانوني');
    await tapText('مكتمل');
    final residentPicker = find.byTooltip('اختر من سكان الإقامة').first;
    await tester.ensureVisible(residentPicker);
    await tester.tap(residentPicker);
    await tester.pumpAndSettle();
    await tapText('نادية العلوي');
    await enter('كاتب المحضر', 'أمين فرح');
    await tapText('طريقة التصويت');
    await tapText('تصويت مفصّل');
    await enter('عدد الموافقين', '19');
    await enter('عدد المعارضين', '2');
    await enter('عدد الممتنعين', '0');
    await tapText('نتيجة البند');
    await tapText('مصادق عليه');
    await tapText('اختر الساعة');
    await tester.tap(find.text('حسنًا'));
    await tester.pumpAndSettle();
    await tapText('حفظ ومعاينة المحضر');
    expect(
      find.text('مجموع الأصوات يتجاوز عدد الحاضرين والممثلين.'),
      findsOneWidget,
    );
    expect(repository.current.minutes?.status, AssemblyMinutesStatus.draft);
    await enter('عدد الموافقين', '17');

    Future<void> saveAndClosePreview() async {
      final save = find.text('حفظ ومعاينة المحضر');
      await tester.ensureVisible(save);
      // Asset loading runs outside the widget test's simulated clock.
      await tester.runAsync(() async {
        await tester.tap(save);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('حفظ في وثائق الإقامة'), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.byType(CloseButton));
        await tester.pump(const Duration(milliseconds: 300));
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pumpAndSettle();
    }

    await saveAndClosePreview();
    expect(repository.current.minutes?.status, AssemblyMinutesStatus.completed);
    expect(repository.current.minutes?.totalOwners, 30);
    expect(repository.current.minutes?.chair, 'نادية العلوي');
    expect(repository.current.minutes?.secretary, 'أمين فرح');
    expect(repository.current.minutes?.deliberations.single.forVotes, 17);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('معاينة المحضر'), findsOneWidget);
    await tapText('تعديل المحضر');
    expect(find.text('أمين فرح'), findsOneWidget);
    await enter('كاتب المحضر', 'خالد فرح');
    await saveAndClosePreview();
    expect(repository.current.minutes?.status, AssemblyMinutesStatus.completed);
    expect(repository.current.minutes?.secretary, 'خالد فرح');
    expect(repository.current.minutes?.revision, 3);
  });
}

void _mockPdfPreview(WidgetTester tester) {
  const printing = MethodChannel('net.nfet.printing');
  final messages = tester.binding.defaultBinaryMessenger;
  messages.setMockMethodCallHandler(printing, (call) async {
    return call.method == 'printingInfo' ? {'canRaster': false} : null;
  });
  addTearDown(() => messages.setMockMethodCallHandler(printing, null));
}

Future<void> _pumpAssemblies(
  WidgetTester tester, {
  required GeneralAssemblyView initialView,
  UserResidence residence = _residence,
  List<String?>? published,
  _MockAssemblyRepository? repository,
  VoidCallback? onDirectoryRead,
  Future<int> Function(String)? countApartments,
}) async {
  final mock = repository ?? _MockAssemblyRepository();
  if (repository == null) addTearDown(mock.dispose);
  final details = AppRoutes.generalAssembly(_assembly.id);
  final router = GoRouter(
    initialLocation: initialView == GeneralAssemblyView.list
        ? AppRoutes.generalAssemblies
        : details,
    routes: [
      GoRoute(
        path: AppRoutes.generalAssemblies,
        builder: (_, _) => const GeneralAssembliesPage(),
      ),
      GoRoute(
        path: details,
        builder: (_, _) => GeneralAssembliesPage(
          assemblyId: _assembly.id,
          view: GeneralAssemblyView.details,
        ),
      ),
      GoRoute(
        path: '$details/edit',
        builder: (_, _) => GeneralAssembliesPage(
          assemblyId: _assembly.id,
          view: GeneralAssemblyView.edit,
        ),
      ),
      GoRoute(
        path: '$details/announce',
        builder: (_, _) => GeneralAssembliesPage(
          assemblyId: _assembly.id,
          view: GeneralAssemblyView.announce,
        ),
      ),
      GoRoute(
        path: '$details/minutes',
        builder: (_, _) => GeneralAssembliesPage(
          assemblyId: _assembly.id,
          view: GeneralAssemblyView.minutes,
        ),
      ),
      GoRoute(
        path: AppRoutes.community,
        builder: (_, _) => const Text('community feed'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        residenceContextProvider.overrideWith(
          (ref) async => ResidenceContext(
            residences: [residence],
            activeResidenceId: 'residence',
          ),
        ),
        generalAssemblyRepositoryProvider.overrideWithValue(mock),
        if (countApartments != null)
          residenceMembersRepositoryProvider.overrideWithValue(
            _ApartmentCountRepository(countApartments),
          ),
        residenceDirectoryProvider.overrideWith((ref) async {
          onDirectoryRead?.call();
          return const ResidenceMembersData(
            buildings: [],
            members: [
              ResidenceMember(
                id: 'president',
                name: 'نادية العلوي',
                phone: '',
                role: ResidenceMemberRole.president,
              ),
            ],
          );
        }),
        if (published != null)
          communityActionsProvider.overrideWith(
            (ref) => _RecordingCommunityActions(ref, published),
          ),
      ],
      child: MaterialApp.router(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (_, child) => Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _ApartmentCountRepository implements ResidenceMembersRepository {
  const _ApartmentCountRepository(this.count);

  final Future<int> Function(String) count;

  @override
  Future<int> countApartments(String residenceId) => count(residenceId);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockAssemblyRepository implements GeneralAssemblyRepository {
  _MockAssemblyRepository({
    GeneralAssembly? initial,
    this.deleteAcknowledgement,
  }) : current = initial ?? _assembly;

  GeneralAssembly current;
  final Completer<void>? deleteAcknowledgement;
  bool deleted = false;
  final _changes = StreamController<GeneralAssembly?>.broadcast();

  @override
  Stream<GeneralAssembly?> watchOne(String residenceId, String id) async* {
    yield deleted ? null : current;
    yield* _changes.stream;
  }

  @override
  Stream<List<GeneralAssembly>> watchAll(String residenceId) =>
      Stream.value([if (!deleted) current, _extraordinaryAssembly]);

  @override
  Future<String> save(String residenceId, GeneralAssembly assembly) =>
      throw UnimplementedError();

  @override
  Future<void> delete(String residenceId, String id) async {
    expect(residenceId, 'residence');
    expect(id, current.id);
    deleted = true;
    _changes.add(null);
    await deleteAcknowledgement?.future;
  }

  @override
  Future<void> saveMinutes(
    String residenceId,
    GeneralAssembly assembly,
    GeneralAssemblyMinutes minutes,
  ) async {
    current = GeneralAssembly(
      id: assembly.id,
      kind: assembly.kind,
      firstMeeting: assembly.firstMeeting,
      secondMeeting: assembly.secondMeeting,
      venue: assembly.venue,
      agenda: assembly.agenda,
      notes: assembly.notes,
      minutes: minutes,
    );
    _changes.add(current);
  }

  Future<void> dispose() => _changes.close();
}

class _RecordingCommunityActions extends CommunityActions {
  _RecordingCommunityActions(super.ref, this.published);

  final List<String?> published;

  @override
  Future<String> createPost({
    required String content,
    CommunityPostKind kind = CommunityPostKind.general,
    List<String> pollOptions = const [],
    List<CommunityPostImageUpload> images = const [],
    String? eventDate,
    String? eventLocation,
    String? generalAssemblyId,
    String? expectedResidenceId,
  }) async {
    published.addAll([
      content,
      kind.name,
      expectedResidenceId,
      generalAssemblyId,
      eventDate,
      eventLocation,
    ]);
    return 'post';
  }
}

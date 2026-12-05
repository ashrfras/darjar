import 'package:darjar/app/localization/generated/app_localizations.dart';
import 'package:darjar/app/routing/app_router.dart';
import 'package:darjar/core/widgets/darjar_button.dart';
import 'package:darjar/core/widgets/darjar_page_header.dart';
import 'package:darjar/features/assemblies/data/general_assembly_repository.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/presentation/general_assemblies_page.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_copy.dart';
import 'package:darjar/features/community/data/community_repository.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:darjar/features/residence/data/residence_members_repository.dart';
import 'package:flutter/material.dart';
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
    final announce = find.text('الإعلان عن الجمع العام');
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
    expect(find.text('جمع عادي'), findsOneWidget);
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

  testWidgets(
    'detail actions are paired and only attendance offers meeting selection',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 560);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await _pumpAssemblies(tester, initialView: GeneralAssemblyView.details);

      final invitation = find.ancestor(
        of: find.text('استدعاء الجمع العام'),
        matching: find.byType(ListTile),
      );
      expect(invitation, findsOneWidget);
      expect(tester.widget<ListTile>(invitation).subtitle, isNull);
      final attendance = find.text('ورقة الحضور');
      await tester.ensureVisible(attendance);
      await tester.tap(attendance);
      await tester.pumpAndSettle();
      final meeting = find.byType(DropdownButtonFormField<AssemblyMeeting>);
      expect(meeting, findsOneWidget);
      await tester.tap(meeting);
      await tester.pumpAndSettle();
      expect(find.text('الاجتماع الثاني').hitTestable(), findsOneWidget);
      await tester.tap(find.text('الاجتماع الثاني').hitTestable());
      await tester.pumpAndSettle();
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();

      final edit = find.byKey(const Key('edit-general-assembly-button'));
      final announce = find.text('الإعلان عن الجمع العام');
      await tester.ensureVisible(edit);
      expect(
        tester.getCenter(edit).dx,
        lessThan(tester.getCenter(announce).dx),
      );
      expect(tester.getCenter(edit).dy, tester.getCenter(announce).dy);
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
    },
  );
}

Future<void> _pumpAssemblies(
  WidgetTester tester, {
  required GeneralAssemblyView initialView,
  List<String?>? published,
}) async {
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
          (ref) async => const ResidenceContext(
            residences: [_residence],
            activeResidenceId: 'residence',
          ),
        ),
        generalAssemblyRepositoryProvider.overrideWithValue(
          _MockAssemblyRepository(),
        ),
        residenceDirectoryProvider.overrideWith(
          (ref) async => const ResidenceMembersData(
            buildings: [],
            members: [
              ResidenceMember(
                id: 'president',
                name: 'نادية العلوي',
                phone: '',
                role: ResidenceMemberRole.president,
              ),
            ],
          ),
        ),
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
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _MockAssemblyRepository implements GeneralAssemblyRepository {
  @override
  Stream<GeneralAssembly?> watchOne(String residenceId, String id) =>
      Stream.value(_assembly);

  @override
  Stream<List<GeneralAssembly>> watchAll(String residenceId) =>
      Stream.value([_assembly]);

  @override
  Future<String> save(String residenceId, GeneralAssembly assembly) =>
      throw UnimplementedError();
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

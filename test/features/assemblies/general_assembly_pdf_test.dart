import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_copy.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_pdf.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

const _residence = UserResidence(
  id: 'residence',
  name: 'ديار الحسنى',
  address: 'شارع محمد الخامس',
  city: '4421010',
  role: 'president',
  apartmentId: '',
);

GeneralAssembly _assembly(List<String> agenda) => GeneralAssembly(
  kind: GeneralAssemblyKind.ordinary,
  firstMeeting: DateTime.utc(2026, 12, 18, 18),
  secondMeeting: DateTime.utc(2026, 12, 25, 19, 30),
  venue: 'قاعة الاجتماعات بالطابق الأرضي',
  agenda: agenda,
  notes: 'يرجى إحضار بطاقة التعريف والوكالة عند الاقتضاء.',
);

Future<Uint8List> _build(
  GeneralAssembly assembly,
  AssemblyDocumentKind kind, {
  AssemblyCopy copy = const AssemblyCopy('ar'),
  GeneralAssemblyMinutes? minutes,
  UserResidence residence = _residence,
}) => buildGeneralAssemblyPdf(
  assembly: assembly,
  residence: residence,
  copy: copy,
  kind: kind,
  presidentName: 'نادية العلوي',
  minutes: minutes,
);

GeneralAssemblyMinutes _minutes(
  GeneralAssembly assembly, {
  AssemblyMinutesStatus status = AssemblyMinutesStatus.completed,
  String? longSummary,
  bool partial = false,
}) => GeneralAssemblyMinutes(
  revision: 1,
  status: status,
  kind: assembly.kind,
  meeting: AssemblyMeeting.second,
  scheduledMeeting: assembly.secondMeeting!,
  venue: assembly.venue,
  confirmedHeld: !partial,
  openingMinute: 19 * 60 + 45,
  totalOwners: 36,
  attendance: partial ? null : 28,
  quorum: partial ? null : AssemblyQuorum.met,
  chair: partial ? '' : 'نادية العلوي',
  secretary: 'أمين فرح',
  deliberations: [
    for (var i = 0; i < assembly.agenda.length; i++)
      if (partial)
        AssemblyDeliberation(
          title: assembly.agenda[i],
          method: i == 0 ? null : AssemblyVotingMethod.detailed,
          againstVotes: i == 0 ? null : 0,
        )
      else
        AssemblyDeliberation(
          title: assembly.agenda[i],
          summary:
              longSummary ??
              'عُرضت الوثائق وأجاب مكتب الجمع العام عن أسئلة الملاك.',
          method: AssemblyVotingMethod.values[i % 3],
          outcome: i % 3 == 2
              ? AssemblyOutcome.deferred
              : AssemblyOutcome.approved,
          forVotes: i % 3 == 1 ? 24 : null,
          againstVotes: i % 3 == 1 ? 2 : null,
          abstentions: i % 3 == 1 ? 1 : null,
        ),
  ],
  closingMinute: partial ? null : 21 * 60,
  writtenAt: 'الرباط',
  writtenOn: DateTime.utc(2026, 12, 25),
  remarks: '',
);

int _pageCount(Uint8List bytes) {
  final content = latin1.decode(bytes);
  expect(content, startsWith('%PDF'));
  return RegExp(r'/Type\s*/Page\b').allMatches(content).length;
}

bool _hasStamp(Uint8List bytes) {
  final content = latin1.decode(bytes);
  final streams = RegExp(r'\bstream\r?\n(.*?)\r?\nendstream', dotAll: true);
  for (final stream in streams.allMatches(content)) {
    try {
      final decoded = latin1.decode(zlib.decode(latin1.encode(stream[1]!)));
      if (decoded.contains('0.04 0.25 0.68 RG')) return true;
    } on FormatException {
      continue;
    }
  }
  return false;
}

Future<void> _saveSample(String name, Uint8List bytes) async {
  final directory = Platform.environment['DARJAR_PDF_SAMPLES'];
  if (directory != null) {
    await File('$directory/$name.pdf').writeAsBytes(bytes);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('ar'));

  test('completed minutes with a short agenda fit without a stamp', () async {
    final assembly = _assembly(['عرض التقرير المالي']);
    final bytes = await _build(
      assembly,
      AssemblyDocumentKind.minutes,
      minutes: _minutes(assembly),
    );
    await _saveSample('minutes', bytes);
    expect(_pageCount(bytes), 1);
    expect(_hasStamp(bytes), isFalse);
  });

  test('minutes work in Tamazight for a legacy residence', () async {
    final assembly = _assembly(['صيانة المصعد']);
    final bytes = await _build(
      assembly,
      AssemblyDocumentKind.minutes,
      minutes: _minutes(assembly),
      copy: const AssemblyCopy('zgh'),
      residence: const UserResidence(
        id: 'legacy',
        name: '',
        address: '',
        city: '',
        role: 'president',
        apartmentId: '',
      ),
    );
    expect(_pageCount(bytes), 1);
    expect(_hasStamp(bytes), isFalse);
  });

  test('long deliberations flow across pages for a full agenda', () async {
    final assembly = _assembly([
      for (var i = 0; i < GeneralAssembly.maxAgendaItems; i++)
        'مراجعة وضع المرافق المشتركة ${i + 1}',
    ]);
    final pdf = await _build(
      assembly,
      AssemblyDocumentKind.minutes,
      minutes: _minutes(
        assembly,
        longSummary: List.filled(
          125,
          'ناقش الملاك عروض الإصلاح ومدة تنفيذها.',
        ).join('\n'),
      ),
    );
    expect(_pageCount(pdf), greaterThan(20));
    await _saveSample('minutes-full', pdf);
  });

  test('the PDF generator rejects missing minutes', () async {
    final assembly = _assembly(['صيانة المصعد']);
    await expectLater(
      _build(assembly, AssemblyDocumentKind.minutes),
      throwsArgumentError,
    );
  });

  test('preview accepts missing attendance, quorum, and votes', () async {
    final assembly = _assembly(['صيانة المصعد', 'التقرير المالي']);
    final pdf = await _build(
      assembly,
      AssemblyDocumentKind.minutes,
      minutes: _minutes(
        assembly,
        status: AssemblyMinutesStatus.draft,
        partial: true,
      ),
    );
    expect(_pageCount(pdf), 1);
  });

  test('save status follows the current contents and meeting time', () {
    final assembly = _assembly(['صيانة المصعد', 'التقرير المالي', 'الصيانة']);
    final filled = _minutes(assembly, status: AssemblyMinutesStatus.draft);
    final partial = _minutes(assembly, partial: true);
    final afterClosing = DateTime.utc(2026, 12, 25, 22);
    expect(filled.statusForSave(afterClosing), AssemblyMinutesStatus.completed);
    expect(partial.statusForSave(afterClosing), AssemblyMinutesStatus.draft);
    expect(
      filled.statusForSave(DateTime.utc(2026, 12, 25, 20)),
      AssemblyMinutesStatus.draft,
    );
  });

  test('invitation with two meetings fits on one page', () async {
    final assembly = _assembly(['عرض التقرير المالي', 'صيانة المصعد']);
    final invitation = await _build(assembly, AssemblyDocumentKind.invitation);
    expect(_pageCount(invitation), 1);
    expect(_hasStamp(invitation), isTrue);
    await _saveSample('invitation', invitation);
  });

  test(
    'a blank attendance sheet fits on one page without an assembly',
    () async {
      for (final locale in ['ar', 'en', 'zgh']) {
        final bytes = await buildGeneralAssemblyPdf(
          residence: _residence,
          copy: AssemblyCopy(locale),
          kind: AssemblyDocumentKind.attendance,
          apartmentCount: 10,
        );
        await _saveSample('attendance-$locale', bytes);
        expect(_pageCount(bytes), 1, reason: locale);
      }
    },
  );

  test('attendance sheets paginate according to the apartment count', () async {
    for (final (apartments, pages) in [
      (0, 1),
      (13, 1),
      (14, 2),
      (28, 2),
      (30, 3),
    ]) {
      final bytes = await buildGeneralAssemblyPdf(
        residence: _residence,
        copy: const AssemblyCopy('ar'),
        kind: AssemblyDocumentKind.attendance,
        apartmentCount: apartments,
      );
      await _saveSample('attendance-$apartments', bytes);
      expect(_pageCount(bytes), pages, reason: '$apartments apartments');
    }
  });

  test(
    'a single meeting keeps a long venue and agenda on one invitation page',
    () async {
      final assembly = GeneralAssembly(
        kind: GeneralAssemblyKind.extraordinary,
        firstMeeting: DateTime.utc(2026, 12, 18, 18),
        venue:
            'Ground-floor meeting room next to the main entrance of the east building, with access from Mohammed V Avenue',
        agenda: [
          'Review the quotations for the lift refurbishment and agree on the date for the contractor to begin work.',
          'Update the emergency contact list and approve access arrangements.',
        ],
      );
      final invitation = await _build(
        assembly,
        AssemblyDocumentKind.invitation,
        copy: const AssemblyCopy('en'),
      );
      expect(_pageCount(invitation), 1);
      await _saveSample('invitation-single', invitation);
    },
  );
}

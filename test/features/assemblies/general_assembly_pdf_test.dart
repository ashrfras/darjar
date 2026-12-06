import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_copy.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_pdf.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:darjar/features/residence/data/residence_members_repository.dart';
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

final _directory = ResidenceMembersData(
  members: const [],
  buildings: [
    for (var building = 1; building <= 2; building++)
      ResidenceBuilding(
        id: 'building-$building',
        nameAr: 'العمارة $building',
        nameEn: 'Building $building',
        floors: [
          ResidenceFloor(
            id: 'floor',
            nameAr: 'الطابق الأرضي',
            nameEn: 'Ground floor',
            apartments: [
              for (var i = 1; i <= 14; i++)
                ResidenceApartment(
                  id: 'unit-$building-$i',
                  number: '$i',
                  floorId: 'floor',
                ),
            ],
          ),
        ],
      ),
  ],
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
  AssemblyMeeting attendanceMeeting = AssemblyMeeting.first,
  AssemblyCopy copy = const AssemblyCopy('ar'),
  GeneralAssemblyMinutes? minutes,
  UserResidence residence = _residence,
}) => buildGeneralAssemblyPdf(
  assembly: assembly,
  residence: residence,
  directory: _directory,
  copy: copy,
  kind: kind,
  attendanceMeeting: attendanceMeeting,
  presidentName: 'نادية العلوي',
  minutes: minutes,
);

GeneralAssemblyMinutes _minutes(
  GeneralAssembly assembly, {
  AssemblyMinutesStatus status = AssemblyMinutesStatus.completed,
  String? longSummary,
}) => GeneralAssemblyMinutes(
  revision: 1,
  status: status,
  kind: assembly.kind,
  meeting: AssemblyMeeting.second,
  scheduledMeeting: assembly.secondMeeting!,
  venue: assembly.venue,
  confirmedHeld: true,
  openingMinute: 19 * 60 + 45,
  totalOwners: 36,
  attendance: 28,
  quorum: AssemblyQuorum.met,
  chair: 'نادية العلوي',
  secretary: 'أمين فرح',
  deliberations: [
    for (var i = 0; i < assembly.agenda.length; i++)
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
  closingMinute: 21 * 60,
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

  test('completed minutes fit a short agenda on one page', () async {
    final assembly = _assembly(['عرض التقرير المالي']);
    final bytes = await _build(
      assembly,
      AssemblyDocumentKind.minutes,
      minutes: _minutes(assembly),
    );
    await _saveSample('minutes', bytes);
    expect(_pageCount(bytes), 1);
    expect(_hasStamp(bytes), isTrue);
  });

  test('minutes work without a stamp and in Tamazight', () async {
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

  test('the PDF generator rejects draft and missing minutes', () async {
    final assembly = _assembly(['صيانة المصعد']);
    await expectLater(
      _build(assembly, AssemblyDocumentKind.minutes),
      throwsArgumentError,
    );
    await expectLater(
      _build(
        assembly,
        AssemblyDocumentKind.minutes,
        minutes: _minutes(assembly, status: AssemblyMinutesStatus.draft),
      ),
      throwsArgumentError,
    );
  });

  test('one invitation and attendance for either meeting generate', () async {
    final assembly = _assembly(['عرض التقرير المالي', 'صيانة المصعد']);
    final invitation = await _build(assembly, AssemblyDocumentKind.invitation);
    final first = await _build(assembly, AssemblyDocumentKind.attendance);
    final second = await _build(
      assembly,
      AssemblyDocumentKind.attendance,
      attendanceMeeting: AssemblyMeeting.second,
    );
    expect(_pageCount(invitation), 1);
    expect(_pageCount(first), 2);
    expect(_pageCount(second), _pageCount(first));
    await _saveSample('invitation', invitation);
    await _saveSample('attendance-first', first);
    await _saveSample('attendance-second', second);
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

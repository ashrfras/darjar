import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:darjar/features/assemblies/domain/general_assembly.dart';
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
}) => buildGeneralAssemblyPdf(
  assembly: assembly,
  residence: _residence,
  directory: _directory,
  copy: copy,
  kind: kind,
  attendanceMeeting: attendanceMeeting,
  presidentName: 'نادية العلوي',
);

int _pageCount(Uint8List bytes) {
  final content = latin1.decode(bytes);
  expect(content, startsWith('%PDF'));
  return RegExp(r'/Type\s*/Page\b').allMatches(content).length;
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

  test('minutes flow across pages without configured page breaks', () async {
    final assembly = _assembly(['عرض التقرير المالي', 'صيانة المصعد']);
    final minutes = await _build(assembly, AssemblyDocumentKind.minutes);
    expect(_pageCount(minutes), inInclusiveRange(2, 3));
    await _saveSample('minutes', minutes);
  });

  test('minutes generate for a full agenda', () async {
    final assembly = _assembly([
      for (var i = 0; i < GeneralAssembly.maxAgendaItems; i++)
        List.filled(35, 'نعم ').join().trim(),
    ]);
    final pdf = await _build(assembly, AssemblyDocumentKind.minutes);
    expect(_pageCount(pdf), greaterThan(2));
    await _saveSample('minutes-full', pdf);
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

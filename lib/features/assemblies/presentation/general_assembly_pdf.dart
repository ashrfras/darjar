import 'dart:math' as math;
import 'dart:typed_data';

import 'package:darjar/core/utils/darjar_date_format.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_copy.dart';
import 'package:darjar/features/reports/presentation/financial_report_copy.dart';
import 'package:darjar/features/reports/presentation/residence_report_template.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:darjar/features/residence/data/residence_members_repository.dart';
import 'package:darjar/features/residence/data/residence_setup_repository.dart';
import 'package:darjar/features/residence/presentation/residence_official_stamp.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const _wash = PdfColor.fromInt(0xFFF0F6F5);
const _stripe = PdfColor.fromInt(0xFFF6F8F8);
const _rule = PdfColor.fromInt(0xFFCAD6D5);
const _writingRule = PdfColor.fromInt(0xFF9AAEAC);
const _inkTeal = PdfColor.fromInt(0xFF10534E);

Future<Uint8List> buildGeneralAssemblyPdf({
  required GeneralAssembly assembly,
  required UserResidence residence,
  required ResidenceMembersData directory,
  required AssemblyCopy copy,
  required AssemblyDocumentKind kind,
  AssemblyMeeting attendanceMeeting = AssemblyMeeting.first,
  String? presidentName,
  GeneralAssemblyMinutes? minutes,
}) async {
  final recorded = minutes ?? assembly.minutes;
  if (kind == AssemblyDocumentKind.minutes &&
      (recorded == null || !recorded.isCompleted || !recorded.isValid())) {
    throw ArgumentError('Completed assembly minutes are required');
  }
  final date = kind == AssemblyDocumentKind.minutes
      ? recorded!.scheduledMeeting
      : kind == AssemblyDocumentKind.attendance &&
            attendanceMeeting == AssemblyMeeting.second
      ? assembly.secondMeeting ??
            (throw ArgumentError('Missing second meeting'))
      : assembly.firstMeeting;
  final template = await ResidenceReportTemplate.load(
    copy: FinancialReportCopy(copy.arabic),
    residenceName: residence.name,
    residenceAddress: residence.address,
    residenceCity: residence.city,
    documentTitle: copy.document(kind),
    useTifinagh: copy.locale == 'zgh',
  );
  final document = _AssemblyPdf(
    copy: copy,
    template: template,
    residenceName: residence.name,
    assembly: assembly,
    kind: kind,
    date: date,
    assemblyKind: kind == AssemblyDocumentKind.minutes
        ? recorded!.kind
        : assembly.kind,
    attendanceMeeting: attendanceMeeting,
  );
  template.doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(42, 38, 42, 32),
      textDirection: copy.arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      maxPages: kind == AssemblyDocumentKind.minutes
          // MultiPage limits retries of an individual spanning widget. A
          // deliberation may have thousands of very short lines.
          ? AssemblyDeliberation.maxSummaryLength ~/ 20
          : GeneralAssembly.maxAgendaItems +
                math.max(10, directory.apartments.length),
      header: document.runningHeader,
      footer: document.footer,
      build: (_) => [
        document.header(),
        ...switch (kind) {
          AssemblyDocumentKind.invitation => document.invitation(presidentName),
          AssemblyDocumentKind.minutes => document.minutes(recorded!),
          AssemblyDocumentKind.attendance => document.attendance(directory),
        },
      ],
    ),
  );
  return template.doc.save();
}

class _AssemblyPdf {
  const _AssemblyPdf({
    required this.copy,
    required this.template,
    required this.residenceName,
    required this.assembly,
    required this.kind,
    required this.date,
    required this.assemblyKind,
    required this.attendanceMeeting,
  });

  final AssemblyCopy copy;
  final ResidenceReportTemplate template;
  final String residenceName;
  final GeneralAssembly assembly;
  final AssemblyDocumentKind kind;
  final DateTime date;
  final GeneralAssemblyKind assemblyKind;
  final AssemblyMeeting attendanceMeeting;

  static final _whitespace = RegExp(r'\s+');
  static final _extraBlankLines = RegExp(r'\n(?:[ \t\r]*\n){2,}');

  String get _title => copy.document(kind);
  String get _identity => copy.t(
    'اتحاد ملاك ${template.displayName}',
    'Co-owners Association',
    'ⵜⴰⵎⵓⵏⵜ ⵏ ⵉⵎⴰⵙⵙⵏ',
  );
  bool get _isAttendance => kind == AssemblyDocumentKind.attendance;

  String _date(DateTime value) => DarJarDateFormat.yMMMd(value, copy.locale);

  String _time(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  pw.Widget header() => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Row(
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _text(_identity, size: 17, bold: true),
                if (!copy.arabic) ...[
                  pw.SizedBox(height: 3),
                  _text(residenceName, size: 11, bold: true),
                ],
                if (template.addressLine.isNotEmpty) ...[
                  pw.SizedBox(height: 3),
                  _caption(template.addressLine),
                ],
              ],
            ),
          ),
          pw.SizedBox(width: 18),
          pw.Image(template.logo, width: 43, height: 43),
        ],
      ),
      pw.SizedBox(height: 12),
      pw.Row(
        children: [
          pw.Container(width: 45, height: 2, color: reportTeal),
          pw.Expanded(child: pw.Container(height: 0.7, color: _rule)),
        ],
      ),
      pw.SizedBox(height: 15),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _text(_title, size: 30, bold: true),
                pw.SizedBox(height: 6),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: pw.BoxDecoration(
                    color: _wash,
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: _text(
                    copy.title(assemblyKind),
                    size: 10,
                    bold: true,
                    color: _inkTeal,
                  ),
                ),
              ],
            ),
          ),
          if (kind == AssemblyDocumentKind.invitation) ...[
            pw.SizedBox(width: 12),
            _labeledValue(
              copy.t('تاريخ التحرير', 'Date of issue'),
              _date(template.generatedAt),
            ),
          ],
        ],
      ),
      pw.SizedBox(height: 17),
    ],
  );

  pw.Widget runningHeader(pw.Context context) => context.pageNumber == 1
      ? pw.SizedBox()
      : pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Row(
              children: [
                _text(_title, size: 9, bold: true, color: _inkTeal),
                pw.SizedBox(width: 8),
                pw.Container(width: 0.65, height: 9, color: _rule),
                pw.SizedBox(width: 8),
                pw.Expanded(child: _caption(residenceName)),
                pw.SizedBox(width: 12),
                _caption(
                  _isAttendance
                      ? '${copy.meeting(attendanceMeeting)}  |  ${_date(date)}'
                      : _date(date),
                ),
              ],
            ),
            pw.SizedBox(height: 6),
            pw.Container(height: 0.65, color: _rule),
            pw.SizedBox(height: 12),
          ],
        );

  pw.Widget footer(pw.Context context) => pw.Column(
    mainAxisSize: pw.MainAxisSize.min,
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.SizedBox(height: 12),
      pw.Container(height: 0.65, color: _rule),
      pw.SizedBox(height: 7),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _caption(
            copy.t(
              'أُنشئ بواسطة دارجار',
              'Created with DarJar',
              'ⵉⵜⵜⵓⵙⴽⴰ ⵙ ⴷⴰⵔⵊⴰⵔ',
            ),
          ),
          _text(
            '${context.pageNumber} / ${context.pagesCount}',
            size: 9,
            bold: true,
            color: _inkTeal,
          ),
        ],
      ),
    ],
  );

  pw.Widget _schedule() {
    final second = _isAttendance ? null : assembly.secondMeeting;
    final firstLabel = _isAttendance
        ? copy.meeting(attendanceMeeting)
        : second == null
        ? copy.t('موعد الاجتماع', 'Meeting date')
        : copy.meeting(AssemblyMeeting.first);
    final secondMeeting = copy.meeting(AssemblyMeeting.second);
    final secondLabel = kind == AssemblyDocumentKind.invitation
        ? '$secondMeeting ${copy.t('(في حال عدم اكتمال النصاب)', '(if quorum is not met)')}'
        : secondMeeting;
    final venue = _labeledValue(copy.venue, assembly.venue);
    return _panel(
      color: _wash,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: _meetingSlot(firstLabel, date)),
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(horizontal: 12),
              child: pw.Container(width: 0.65, height: 32, color: _rule),
            ),
            pw.Expanded(
              child: second == null ? venue : _meetingSlot(secondLabel, second),
            ),
          ],
        ),
        if (second != null) ...[
          pw.SizedBox(height: 9),
          pw.Container(height: 0.6, color: _rule),
          pw.SizedBox(height: 8),
          venue,
          if (kind == AssemblyDocumentKind.invitation) ...[
            pw.SizedBox(height: 6),
            _caption(
              copy.t(
                'يُعقد الاجتماع الثاني في المكان نفسه إذا لم يكتمل النصاب في الاجتماع الأول.',
                'The second meeting takes place at the same venue if quorum is not met at the first meeting.',
              ),
            ),
          ],
        ],
      ],
    );
  }

  pw.Widget _meetingSlot(String label, DateTime value) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _caption(label),
      pw.SizedBox(height: 3),
      pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Flexible(child: _text(_date(value), size: 14, bold: true)),
          pw.SizedBox(width: 7),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(3),
              border: pw.Border.all(color: _rule, width: 0.6),
            ),
            child: _text(_time(value), size: 11, bold: true, color: _inkTeal),
          ),
        ],
      ),
    ],
  );

  List<pw.Widget> invitation(String? presidentName) => [
    _paragraph(
      copy.t(
        'يدعو رئيس اتحاد ملاك ${template.displayName} جميع الملاك المشتركين إلى حضور ${copy.title(assembly.kind)} وفق المعطيات التالية.',
        'The president of the co-owners association invites all co-owners to attend the ${copy.title(assembly.kind).toLowerCase()} as scheduled below.',
      ),
    ),
    _schedule(),
    ..._agenda(),
    ..._notes(),
    pw.Inseparable(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.SizedBox(height: 14),
          _paragraph(
            copy.t(
              'يرجى الحرص على الحضور أو تفويض من يمثلكم، وتفضلوا بقبول فائق الاحترام والتقدير.',
              'Please attend in person or designate a proxy to represent you.',
            ),
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              residenceOfficialStamp(
                residenceName: normalizeResidenceName(residenceName),
                residenceAddress: template.addressLine,
              ),
              pw.SizedBox(
                width: 225,
                child: _signatureCard(copy.president, name: presidentName),
              ),
            ],
          ),
        ],
      ),
    ),
  ];

  List<pw.Widget> minutes(GeneralAssemblyMinutes minutes) {
    final residence = normalizeResidenceName(residenceName);
    final closed = minutes.closedOn!;
    return [
      _group(copy.meetingAttendance, [
        _panel(
          color: _wash,
          children: [
            _factRow([
              (copy.meeting(minutes.meeting), _date(minutes.scheduledMeeting)),
              (copy.openingTime, _time(minutes.openedOn)),
              (copy.venue, minutes.venue),
            ]),
          ],
        ),
        pw.SizedBox(height: 8),
        _factRow([
          (copy.ownersTotal, '${minutes.totalOwners}'),
          (copy.attendanceTotal, '${minutes.attendance}'),
          (copy.quorum, copy.quorumValue(minutes.quorum!)),
        ]),
      ]),
      _group(copy.officers, [
        _factRow([
          (copy.chair, minutes.chair),
          (copy.secretary, minutes.secretary),
        ]),
      ]),
      for (var index = 0; index < minutes.deliberations.length; index++)
        ..._recordedDeliberation(minutes.deliberations[index], index),
      _group(copy.closing, [
        _factRow([
          (
            copy.closingTime,
            assemblyDate(closed) == assemblyDate(minutes.openedOn)
                ? _time(closed)
                : '${_date(closed)} • ${_time(closed)}',
          ),
          (copy.writtenOn, _date(minutes.writtenOn)),
          (copy.writtenAt, minutes.writtenAt),
        ]),
        if (minutes.remarks.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          _caption(copy.remarks),
        ],
      ]),
      if (minutes.remarks.isNotEmpty) _flowingText(minutes.remarks),
      pw.Inseparable(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.SizedBox(height: 12),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Expanded(
                  child: _signaturePair(
                    chair: minutes.chair,
                    secretary: minutes.secretary,
                  ),
                ),
                if (residence.isNotEmpty) ...[
                  pw.SizedBox(width: 14),
                  residenceOfficialStamp(
                    residenceName: residence,
                    residenceAddress: template.addressLine,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ];
  }

  List<pw.Widget> _recordedDeliberation(AssemblyDeliberation item, int index) =>
      [
        pw.Inseparable(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              if (index == 0)
                _heading(copy.deliberations)
              else
                pw.SizedBox(height: 10),
              _panel(
                color: _wash,
                padding: 8,
                children: [
                  _text('${index + 1}. ${item.title}', bold: true),
                  pw.SizedBox(height: 3),
                  _factRow([
                    (copy.votingMethod, copy.method(item.method!)),
                    (copy.outcome, copy.outcomeValue(item.outcome!)),
                  ]),
                  if (item.method == AssemblyVotingMethod.detailed) ...[
                    pw.SizedBox(height: 5),
                    _factRow([
                      (copy.forVotes, '${item.forVotes}'),
                      (copy.againstVotes, '${item.againstVotes}'),
                      (copy.abstentions, '${item.abstentions}'),
                    ]),
                  ],
                ],
              ),
              pw.SizedBox(height: 4),
            ],
          ),
        ),
        _flowingText(item.summary),
      ];

  pw.Widget _flowingText(String value) => _text(
    value.replaceAll(_extraBlankLines, '\n\n'),
    overflow: pw.TextOverflow.span,
  );

  pw.Widget _factRow(List<(String, String)> facts) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (var index = 0; index < facts.length; index++) ...[
        if (index > 0) pw.SizedBox(width: 10),
        pw.Expanded(child: _labeledValue(facts[index].$1, facts[index].$2)),
      ],
    ],
  );

  List<pw.Widget> _agenda() => [
    for (var i = 0; i < assembly.agenda.length; i++)
      pw.Inseparable(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            if (i == 0) _heading(copy.agenda),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 5),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: _rule, width: 0.45),
                ),
              ),
              child: _agendaItem(i),
            ),
          ],
        ),
      ),
  ];

  pw.Widget _agendaItem(int index, {bool bold = false}) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Container(
        width: 21,
        height: 20,
        alignment: pw.Alignment.center,
        decoration: pw.BoxDecoration(
          color: _wash,
          borderRadius: pw.BorderRadius.circular(3),
        ),
        child: _text('${index + 1}', size: 10, bold: true, color: _inkTeal),
      ),
      pw.SizedBox(width: 8),
      pw.Expanded(
        child: pw.Padding(
          padding: const pw.EdgeInsets.only(top: 2),
          child: _text(
            assembly.agenda[index].replaceAll(_whitespace, ' ').trim(),
            size: 11,
            bold: bold,
          ),
        ),
      ),
    ],
  );

  List<pw.Widget> _notes() {
    final lines = assembly.notes
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    return [
      for (var i = 0; i < lines.length; i++)
        pw.Inseparable(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              if (i == 0) _heading(copy.notes),
              _paragraph(lines[i], bottom: 5),
            ],
          ),
        ),
    ];
  }

  List<pw.Widget> attendance(ResidenceMembersData directory) => [
    _schedule(),
    pw.SizedBox(height: 15),
    _attendanceTable(directory),
    _group(copy.t('حصيلة الحضور', 'Attendance summary'), _attendanceCounts()),
    pw.Inseparable(
      child: pw.Padding(
        padding: const pw.EdgeInsets.only(top: 10),
        child: _signaturePair(),
      ),
    ),
  ];

  pw.Widget _attendanceTable(ResidenceMembersData directory) {
    final headers = [
      copy.t('الشقة', 'Apartment'),
      copy.t('اسم المالك', 'Owner name'),
      copy.t('الحصص', 'Shares'),
      copy.t('الممثل بالوكالة', 'Proxy representative'),
      copy.t('التوقيع', 'Signature'),
    ];
    final units = [
      for (final building in directory.buildings)
        for (final floor in building.floors)
          for (final apartment in floor.apartments)
            (
              number: apartment.number,
              building: directory.buildings.length > 1
                  ? copy.t(building.nameAr, building.nameEn)
                  : '',
            ),
    ];
    final rowCount = units.isEmpty ? 5 : units.length;
    const widths = [0.86, 1.26, 0.50, 1.30, 1.08];
    final orderedWidths = _tableOrder(widths);
    return pw.Table(
      border: pw.TableBorder.all(color: _rule, width: 0.6),
      columnWidths: {
        for (var i = 0; i < orderedWidths.length; i++)
          i: pw.FlexColumnWidth(orderedWidths[i]),
      },
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: _inkTeal),
          children: _tableOrder([
            for (final label in headers)
              _tableCell(
                minHeight: 30,
                child: _text(
                  label,
                  size: 10,
                  bold: true,
                  color: PdfColors.white,
                  center: true,
                ),
              ),
          ]),
        ),
        for (var i = 0; i < rowCount; i++)
          pw.TableRow(
            decoration: i.isOdd ? const pw.BoxDecoration(color: _stripe) : null,
            children: _tableOrder([
              _tableCell(
                child: units.isEmpty
                    ? null
                    : pw.Column(
                        mainAxisSize: pw.MainAxisSize.min,
                        children: [
                          _text(
                            units[i].number,
                            size: 11,
                            bold: true,
                            center: true,
                            tight: true,
                          ),
                          if (units[i].building.isNotEmpty) ...[
                            pw.SizedBox(height: 4),
                            _text(
                              units[i].building,
                              size: 8.5,
                              color: reportMuted,
                              center: true,
                              tight: true,
                            ),
                          ],
                        ],
                      ),
              ),
              // Membership tracks occupancy. Owner names are filled in by hand.
              for (var column = 1; column < headers.length; column++)
                _tableCell(),
            ]),
          ),
      ],
    );
  }

  List<T> _tableOrder<T>(List<T> cells) =>
      copy.arabic ? cells.reversed.toList() : cells;

  pw.Widget _tableCell({pw.Widget? child, double minHeight = 32}) =>
      pw.Container(
        alignment: pw.Alignment.center,
        constraints: pw.BoxConstraints(minHeight: minHeight),
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: child,
      );

  List<pw.Widget> _attendanceCounts() => [
    _fields([
      copy.t('إجمالي الملاك المشتركين', 'Total co-owners'),
      copy.t('الحاضرون شخصيًا', 'Present in person'),
      copy.t('الممثلون بالوكالة', 'Represented by proxy'),
    ]),
    pw.SizedBox(height: 7),
    _fields([
      copy.t(
        'إجمالي الملاك الحاضرين والممثلين',
        'Total present and represented',
      ),
      copy.t('مجموع الحصص الممثلة', 'Total shares represented'),
    ]),
  ];

  pw.Widget _signaturePair({String? chair, String? secretary}) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(child: _signatureCard(copy.chair, name: chair)),
      pw.SizedBox(width: 10),
      pw.Expanded(child: _signatureCard(copy.secretary, name: secretary)),
    ],
  );

  pw.Widget _signatureCard(String title, {String? name}) => _panel(
    padding: 10,
    children: [
      _text(title, size: 11, bold: true, color: _inkTeal),
      if (name != null) ...[
        pw.SizedBox(height: 3),
        _text(name, size: 12, bold: true),
      ] else ...[
        pw.SizedBox(height: 5),
        _caption(copy.t('الاسم الكامل', 'Full name')),
        _writingLine(height: 13),
      ],
      pw.SizedBox(height: 7),
      _caption(copy.signature),
      _writingLine(height: 23),
    ],
  );

  pw.Widget _group(String title, List<pw.Widget> children) => pw.Inseparable(
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [_heading(title), ...children],
    ),
  );

  pw.Widget _panel({
    required List<pw.Widget> children,
    PdfColor color = PdfColors.white,
    double padding = 11,
  }) => pw.Container(
    padding: pw.EdgeInsets.all(padding),
    decoration: pw.BoxDecoration(
      color: color,
      borderRadius: pw.BorderRadius.circular(5),
      border: pw.Border.all(color: _rule, width: 0.7),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  pw.Widget _fields(List<String> labels) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.end,
    children: [
      for (var i = 0; i < labels.length; i++) ...[
        if (i > 0) pw.SizedBox(width: 13),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [_caption(labels[i]), _writingLine(height: 14)],
          ),
        ),
      ],
    ],
  );

  pw.Widget _heading(String title) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 12, bottom: 7),
    child: pw.Row(
      children: [
        pw.Container(width: 3, height: 13, color: reportTeal),
        pw.SizedBox(width: 7),
        _text(title, size: 14, bold: true, color: _inkTeal),
        pw.SizedBox(width: 10),
        pw.Expanded(child: pw.Container(height: 0.55, color: _rule)),
      ],
    ),
  );

  pw.Widget _labeledValue(String label, String value) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _caption(label),
      pw.SizedBox(height: 3),
      _text(value, size: 11, bold: true),
    ],
  );

  pw.Widget _paragraph(String value, {double bottom = 10}) => pw.Padding(
    padding: pw.EdgeInsets.only(bottom: bottom),
    child: _text(value),
  );

  pw.Widget _writingLine({double height = 17}) => pw.Container(
    height: height,
    decoration: const pw.BoxDecoration(
      border: pw.Border(
        bottom: pw.BorderSide(color: _writingRule, width: 0.55),
      ),
    ),
  );

  pw.Widget _caption(String value) => _text(value, size: 9, color: reportMuted);

  pw.Widget _text(
    String value, {
    double size = 11,
    bool bold = false,
    bool center = false,
    bool tight = false,
    pw.TextOverflow? overflow,
    PdfColor color = reportInk,
  }) => pw.Text(
    value,
    tightBounds: tight,
    overflow: overflow,
    textDirection: Bidi.startsWithRtl(value)
        ? pw.TextDirection.rtl
        : pw.TextDirection.ltr,
    textAlign: center
        ? pw.TextAlign.center
        : copy.arabic
        ? pw.TextAlign.right
        : pw.TextAlign.left,
    style: pw.TextStyle(
      fontSize: size,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      lineSpacing: 2.5,
      color: color,
    ),
  );
}

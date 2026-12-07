import 'dart:typed_data';

import 'package:darjar/core/utils/darjar_date_format.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_copy.dart';
import 'package:darjar/features/reports/presentation/financial_report_copy.dart';
import 'package:darjar/features/reports/presentation/residence_report_template.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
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
  required UserResidence residence,
  required AssemblyCopy copy,
  required AssemblyDocumentKind kind,
  GeneralAssembly? assembly,
  String? presidentName,
  GeneralAssemblyMinutes? minutes,
  int? apartmentCount,
}) async {
  final recorded = minutes ?? assembly?.minutes;
  if (kind == AssemblyDocumentKind.minutes &&
      (recorded == null || !recorded.isValid())) {
    throw ArgumentError('Valid assembly minutes are required');
  }
  if (kind == AssemblyDocumentKind.invitation && assembly == null) {
    throw ArgumentError('An assembly is required for the invitation');
  }
  if (kind == AssemblyDocumentKind.attendance &&
      (apartmentCount == null || apartmentCount < 0)) {
    throw ArgumentError('A nonnegative apartment count is required');
  }
  final (date, assemblyKind) = switch (kind) {
    AssemblyDocumentKind.invitation => (assembly!.firstMeeting, assembly.kind),
    AssemblyDocumentKind.minutes => (recorded!.scheduledMeeting, recorded.kind),
    AssemblyDocumentKind.attendance => (null, null),
  };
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
    date: date,
    assemblyKind: assemblyKind,
    kind: kind,
  );
  template.doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(42, 38, 42, 32),
      textDirection: copy.arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      // MultiPage limits retries of an individual spanning widget.
      maxPages: switch (kind) {
        AssemblyDocumentKind.minutes =>
          AssemblyDeliberation.maxSummaryLength ~/ 20,
        AssemblyDocumentKind.invitation => GeneralAssembly.maxAgendaItems + 10,
        AssemblyDocumentKind.attendance => apartmentCount! + 2,
      },
      header: document.runningHeader,
      footer: document.footer,
      build: (_) => [
        document.header(),
        ...switch (kind) {
          AssemblyDocumentKind.invitation => document.invitation(
            assembly!,
            presidentName,
          ),
          AssemblyDocumentKind.minutes => document.minutes(recorded!),
          AssemblyDocumentKind.attendance => document.attendance(
            apartmentCount!,
          ),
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
    required this.kind,
    required this.date,
    required this.assemblyKind,
  });

  final AssemblyCopy copy;
  final ResidenceReportTemplate template;
  final String residenceName;
  final AssemblyDocumentKind kind;
  final DateTime? date;
  final GeneralAssemblyKind? assemblyKind;

  static final _whitespace = RegExp(r'\s+');
  static final _extraBlankLines = RegExp(r'\n(?:[ \t\r]*\n){2,}');

  String get _title => copy.document(kind);
  String get _identity => copy.t(
    'اتحاد ملاك ${template.displayName}',
    'Co-owners Association',
    'ⵜⴰⵎⵓⵏⵜ ⵏ ⵉⵎⴰⵙⵙⵏ',
  );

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
                  _text(template.displayName, size: 11, bold: true),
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
                if (assemblyKind case final type?) ...[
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
                      copy.title(type),
                      size: 10,
                      bold: true,
                      color: _inkTeal,
                    ),
                  ),
                ],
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
                pw.Expanded(child: _caption(template.displayName)),
                if (date case final meetingDate?) ...[
                  pw.SizedBox(width: 12),
                  _caption(_date(meetingDate)),
                ],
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

  pw.Widget _schedule(GeneralAssembly assembly) {
    final second = assembly.secondMeeting;
    final firstLabel = second == null
        ? copy.t('موعد الاجتماع', 'Meeting date')
        : copy.meeting(AssemblyMeeting.first);
    final secondMeeting = copy.meeting(AssemblyMeeting.second);
    final secondLabel =
        '$secondMeeting ${copy.t('(في حال عدم اكتمال النصاب)', '(if quorum is not met)')}';
    final venue = _labeledValue(copy.venue, assembly.venue);
    return _panel(
      color: _wash,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: _meetingSlot(firstLabel, assembly.firstMeeting)),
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
          pw.SizedBox(height: 6),
          _caption(
            copy.t(
              'يُعقد الاجتماع الثاني في المكان نفسه إذا لم يكتمل النصاب في الاجتماع الأول.',
              'The second meeting takes place at the same venue if quorum is not met at the first meeting.',
            ),
          ),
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

  List<pw.Widget> invitation(
    GeneralAssembly assembly,
    String? presidentName,
  ) => [
    _paragraph(
      copy.t(
        'يدعو رئيس اتحاد ملاك ${template.displayName} جميع الملاك المشتركين إلى حضور ${copy.title(assembly.kind)} وفق المعطيات التالية.',
        'The president of the co-owners association invites all co-owners to attend the ${copy.title(assembly.kind).toLowerCase()} as scheduled below.',
      ),
    ),
    _schedule(assembly),
    ..._agenda(assembly.agenda),
    ..._notes(assembly.notes),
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
    final closed = minutes.closedOn;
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
          (copy.ownersTotal, minutes.totalOwners?.toString() ?? ''),
          (copy.attendanceTotal, minutes.attendance?.toString() ?? ''),
          (
            copy.quorum,
            switch (minutes.quorum) {
              final quorum? => copy.quorumValue(quorum),
              null => '',
            },
          ),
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
            closed == null
                ? ''
                : assemblyDate(closed) == assemblyDate(minutes.openedOn)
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
        child: pw.Padding(
          padding: const pw.EdgeInsets.only(top: 12),
          child: _signaturePair(
            chair: minutes.chair.isEmpty ? null : minutes.chair,
            secretary: minutes.secretary.isEmpty ? null : minutes.secretary,
          ),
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
                    (
                      copy.votingMethod,
                      switch (item.method) {
                        final method? => copy.method(method),
                        null => '',
                      },
                    ),
                    (
                      copy.outcome,
                      switch (item.outcome) {
                        final outcome? => copy.outcomeValue(outcome),
                        null => '',
                      },
                    ),
                  ]),
                  if (item.method == AssemblyVotingMethod.detailed) ...[
                    pw.SizedBox(height: 5),
                    _factRow([
                      (copy.forVotes, item.forVotes?.toString() ?? ''),
                      (copy.againstVotes, item.againstVotes?.toString() ?? ''),
                      (copy.abstentions, item.abstentions?.toString() ?? ''),
                    ]),
                  ],
                ],
              ),
              pw.SizedBox(height: 4),
            ],
          ),
        ),
        if (item.summary.isNotEmpty) _flowingText(item.summary),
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

  List<pw.Widget> _agenda(List<String> agenda) => [
    for (var i = 0; i < agenda.length; i++)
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
              child: _agendaItem(i, agenda[i]),
            ),
          ],
        ),
      ),
  ];

  pw.Widget _agendaItem(int index, String title) => pw.Row(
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
          child: _text(title.replaceAll(_whitespace, ' ').trim()),
        ),
      ),
    ],
  );

  List<pw.Widget> _notes(String notes) {
    final lines = notes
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

  List<pw.Widget> attendance(int apartmentCount) => [
    pw.Row(
      children: [
        _text(copy.t('التاريخ', 'Date', 'ⴰⵣⵎⵣ'), bold: true),
        pw.SizedBox(width: 8),
        pw.SizedBox(width: 140, child: _writingLine()),
      ],
    ),
    pw.SizedBox(height: 15),
    _attendanceTable(apartmentCount),
  ];

  pw.Widget _attendanceTable(int rowCount) {
    final headers = [
      copy.t('رقم الشقة', 'Apartment number'),
      copy.t('اسم المالك أو ممثله', 'Owner or representative name'),
      copy.t('الحصص ونسبها', 'Shares and percentages'),
      copy.signature,
    ];
    final orderedWidths = _tableOrder([0.80, 2.05, 1.0, 1.40]);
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
            children: [for (final _ in headers) _tableCell()],
          ),
      ],
    );
  }

  List<T> _tableOrder<T>(List<T> cells) =>
      copy.arabic ? cells.reversed.toList() : cells;

  pw.Widget _tableCell({pw.Widget? child, double minHeight = 40}) =>
      pw.Container(
        alignment: pw.Alignment.center,
        constraints: pw.BoxConstraints(minHeight: minHeight),
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: child,
      );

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
    pw.TextOverflow? overflow,
    PdfColor color = reportInk,
  }) => pw.Text(
    value,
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

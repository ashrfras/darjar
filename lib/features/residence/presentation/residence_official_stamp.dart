import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const _stampBlue = PdfColor(0.04, 0.25, 0.68, 0.76);

pw.Widget residenceOfficialStamp({
  required String residenceName,
  required String residenceAddress,
}) => pw.Transform.rotate(
  angle: -0.035,
  child: pw.SizedBox(
    width: 215,
    height: 114,
    child: pw.Stack(
      children: [
        pw.Positioned.fill(
          child: pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _stampBlue, width: 2.3),
              borderRadius: pw.BorderRadius.circular(5),
            ),
          ),
        ),
        pw.Positioned(
          left: 4,
          top: 4,
          right: 4,
          bottom: 4,
          child: pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(
                color: const PdfColor(0.04, 0.25, 0.68, 0.43),
              ),
              borderRadius: pw.BorderRadius.circular(3),
            ),
          ),
        ),
        pw.Positioned(
          left: 8,
          top: 7,
          right: 8,
          bottom: 7,
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _stampText('اتحاد الملاك المشتركين', bold: true, size: 10.5),
              pw.SizedBox(height: 3),
              pw.Container(
                height: 0.8,
                color: const PdfColor(0.04, 0.25, 0.68, 0.50),
              ),
              pw.SizedBox(height: 4),
              _stampText('إقامة $residenceName', bold: true, size: 9.5),
              if (residenceAddress.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                _stampText(residenceAddress, size: 7.5),
              ],
              pw.SizedBox(height: 4),
              _stampText('السيد وكيل الاتحاد', bold: true, size: 8.5),
            ],
          ),
        ),
        for (final mark in const [
          (12.0, 16.0, 11.0),
          (179.0, 22.0, 15.0),
          (28.0, 102.0, 8.0),
          (151.0, 107.0, 13.0),
          (94.0, 6.0, 6.0),
        ])
          pw.Positioned(
            left: mark.$1,
            top: mark.$2,
            child: pw.Container(
              width: mark.$3,
              height: 0.7,
              color: const PdfColor(0.04, 0.25, 0.68, 0.25),
            ),
          ),
      ],
    ),
  ),
);

pw.Widget _stampText(String value, {bool bold = false, double size = 9}) =>
    pw.Text(
      value,
      textAlign: pw.TextAlign.center,
      maxLines: 2,
      style: pw.TextStyle(
        color: _stampBlue,
        fontSize: size,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        lineSpacing: 1,
      ),
    );

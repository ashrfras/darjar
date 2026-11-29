import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:darjar/app/localization/generated/app_localizations.dart';
import 'package:darjar/app/theme/app_typography.dart';
import 'package:darjar/features/directory/presentation/service_category_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

abstract final class ProfessionalShareCard {
  static const width = 1080;
  static const minHeight = 1350;

  static const _frameInset = 56.0;
  static const _inset = 108.0;
  static const _contentWidth = width - 2 * _inset;
  static const _ink = Color(0xFFF1F7F5);
  static const _muted = Color(0xFFB4C5C2);
  static const _accent = Color(0xFF55D4BC);
  static const _outline = Color(0xFF314743);

  static Future<Uint8List> render({
    required String name,
    required String specialty,
    required String city,
    required String categoryId,
    required List<String> services,
    required int recommendationCount,
    required Uri url,
    required Locale locale,
    required TextDirection direction,
  }) async {
    final l10n = lookupAppLocalizations(locale);
    final logoData = await rootBundle.load(
      'assets/images/branding/darjar-logo.png',
    );
    final codec = await ui.instantiateImageCodec(
      Uint8List.sublistView(logoData),
      targetWidth: 112,
    );
    late final ui.Image logo;
    try {
      logo = (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final rtl = direction == TextDirection.rtl;
    final painters = <TextPainter>[];
    ui.Picture? picture;
    ui.Image? output;

    double xAt(double start, double boxWidth) =>
        rtl ? width - start - boxWidth : start;

    TextPainter layoutText(
      String value,
      TextStyle style, {
      double maxWidth = _contentWidth,
      double minWidth = 0,
      TextDirection? textDirection,
      TextAlign textAlign = TextAlign.start,
    }) {
      final painter = TextPainter(
        text: TextSpan(text: value, style: style),
        textDirection: textDirection ?? direction,
        textAlign: textAlign,
        locale: locale,
      );
      painters.add(painter);
      painter.layout(minWidth: minWidth, maxWidth: maxWidth);
      return painter;
    }

    TextStyle textStyle(
      double size, {
      Color color = _ink,
      FontWeight weight = FontWeight.w400,
    }) => TextStyle(
      fontFamily: AppTypography.fontFamily,
      fontFamilyFallback: AppTypography.fontFamilyFallback,
      fontSize: size,
      fontWeight: weight,
      height: 1.25,
      color: color,
    );

    double drawText(
      String value,
      double top,
      TextStyle style, {
      double start = _inset,
      double boxWidth = _contentWidth,
      TextAlign textAlign = TextAlign.start,
    }) {
      final text = layoutText(
        value,
        style,
        minWidth: boxWidth,
        maxWidth: boxWidth,
        textAlign: textAlign,
      );
      text.paint(canvas, Offset(xAt(start, boxWidth), top));
      return text.height;
    }

    void drawIcon(IconData icon, Rect rect, Color color) {
      final glyph = layoutText(
        String.fromCharCode(icon.codePoint),
        TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: rect.width,
          height: 1,
          color: color,
        ),
        textDirection: TextDirection.ltr,
      );
      glyph.paint(
        canvas,
        rect.center - Offset(glyph.width / 2, glyph.height / 2),
      );
    }

    void divider(double top) => canvas.drawRect(
      Rect.fromLTWH(_inset, top, _contentWidth, 2),
      Paint()..color = _outline,
    );

    double drawServices(double top) {
      const chipPadding = 24.0;
      const gap = 14.0;
      final labels = [
        for (final service in services)
          layoutText(
            service,
            textStyle(34, weight: FontWeight.w500),
            maxWidth: _contentWidth - 2 * chipPadding,
            textAlign: TextAlign.center,
          ),
      ];
      final row = <TextPainter>[];
      var rowWidth = 0.0;

      void drawRow() {
        final rowHeight =
            row.map((label) => label.height).reduce(math.max) + 24;
        var start = (width - rowWidth) / 2;
        for (final label in row) {
          final chipWidth = label.width + 2 * chipPadding;
          final chip = RRect.fromRectAndRadius(
            Rect.fromLTWH(xAt(start, chipWidth), top, chipWidth, rowHeight),
            const Radius.circular(26),
          );
          canvas.drawRRect(chip, Paint()..color = const Color(0xFF1C302D));
          canvas.drawRRect(
            chip,
            Paint()
              ..color = _outline
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
          label.paint(
            canvas,
            Offset(chip.left + chipPadding, chip.center.dy - label.height / 2),
          );
          start += chipWidth + gap;
        }
        top += rowHeight + gap;
      }

      for (final label in labels) {
        final chipWidth = label.width + 2 * chipPadding;
        if (row.isNotEmpty && rowWidth + gap + chipWidth > _contentWidth) {
          drawRow();
          row.clear();
          rowWidth = 0;
        }
        if (row.isNotEmpty) rowWidth += gap;
        row.add(label);
        rowWidth += chipWidth;
      }
      drawRow();
      return top - gap;
    }

    try {
      const logoSize = 76.0;
      paintImage(
        canvas: canvas,
        rect: const Rect.fromLTWH(_inset, 108, logoSize, logoSize),
        image: logo,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        colorFilter: const ColorFilter.mode(_ink, BlendMode.srcIn),
      );
      final brand = layoutText(
        l10n.appName,
        AppTypography.brandArabic.copyWith(fontSize: 44, color: _ink),
        textAlign: TextAlign.left,
      );
      brand.paint(
        canvas,
        Offset(_inset + logoSize + 20, 146 - brand.height / 2),
      );

      const heroTop = 255.0;
      const iconSize = 154.0;
      final tile = Rect.fromLTWH(
        xAt(_inset, iconSize),
        heroTop,
        iconSize,
        iconSize,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(tile, const Radius.circular(40)),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF234B44), Color(0xFF18352F)],
          ).createShader(tile),
      );
      drawIcon(
        serviceCategoryIcon(categoryId),
        Rect.fromCenter(center: tile.center, width: 80, height: 80),
        _accent,
      );

      const detailsStart = _inset + iconSize + 36;
      const detailsWidth = _contentWidth - iconSize - 36;
      var y = heroTop;
      y += drawText(
        name,
        y,
        textStyle(68, weight: FontWeight.w700),
        start: detailsStart,
        boxWidth: detailsWidth,
      );
      if (specialty.isNotEmpty) {
        y += 10;
        y += drawText(
          specialty,
          y,
          textStyle(42, color: _muted, weight: FontWeight.w500),
          start: detailsStart,
          boxWidth: detailsWidth,
        );
      }
      if (city.isNotEmpty) {
        y += 18;
        const pinSize = 34.0;
        final cityLabel = layoutText(
          city,
          textStyle(35, color: _muted),
          maxWidth: detailsWidth - pinSize - 12,
        );
        drawIcon(
          Icons.location_on_outlined,
          Rect.fromLTWH(
            xAt(detailsStart, pinSize),
            y + (cityLabel.height - pinSize) / 2,
            pinSize,
            pinSize,
          ),
          _accent,
        );
        cityLabel.paint(
          canvas,
          Offset(xAt(detailsStart + pinSize + 12, cityLabel.width), y),
        );
        y += cityLabel.height;
      }
      y = math.max(y, tile.bottom);

      if (services.isNotEmpty || recommendationCount > 0) {
        y += 42;
        divider(y);
        y += 36;
      }
      if (services.isNotEmpty) {
        y += drawText(
          l10n.professionalCardServices,
          y,
          textStyle(30, color: _muted, weight: FontWeight.w500),
          textAlign: TextAlign.center,
        );
        y = drawServices(y + 14);
      }
      if (recommendationCount > 0) {
        const starSize = 42.0;
        const starGap = 14.0;
        if (services.isNotEmpty) y += 35;
        final count = layoutText(
          l10n.professionalCardRecommendationCount(recommendationCount),
          textStyle(40, color: _accent, weight: FontWeight.w700),
          maxWidth: _contentWidth - starSize - starGap,
        );
        final countStart = (width - starSize - starGap - count.width) / 2;
        drawIcon(
          Icons.star_rounded,
          Rect.fromLTWH(
            xAt(countStart, starSize),
            y + (count.height - starSize) / 2,
            starSize,
            starSize,
          ),
          _accent,
        );
        count.paint(
          canvas,
          Offset(xAt(countStart + starSize + starGap, count.width), y),
        );
        y += count.height;
      }

      const qrSize = 220.0;
      const quietZone = 34.0;
      const qrBoxSize = qrSize + 2 * quietZone;
      final footerTop = math.max(y + 86, minHeight - _inset - qrBoxSize);
      final qrLeft = xAt(width - _inset - qrBoxSize, qrBoxSize);
      divider(footerTop - 38);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(qrLeft, footerTop, qrBoxSize, qrBoxSize),
          const Radius.circular(24),
        ),
        Paint()..color = Colors.white,
      );
      canvas.save();
      canvas.translate(qrLeft + quietZone, footerTop + quietZone);
      QrPainter(
        data: url.toString(),
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
        gapless: true,
      ).paint(canvas, const Size.square(qrSize));
      canvas.restore();

      const copyWidth = _contentWidth - qrBoxSize - 48;
      const captionGap = 12.0;
      final caption = layoutText(
        l10n.professionalCardFindMe,
        textStyle(38, weight: FontWeight.w700),
        minWidth: copyWidth,
        maxWidth: copyWidth,
      );
      final directoryCaption = layoutText(
        l10n.professionalCardDirectoryCaption,
        textStyle(31, color: _muted),
        minWidth: copyWidth,
        maxWidth: copyWidth,
      );
      final copyLeft = xAt(_inset, copyWidth);
      final copyTop =
          footerTop +
          (qrBoxSize - caption.height - captionGap - directoryCaption.height) /
              2;
      caption.paint(canvas, Offset(copyLeft, copyTop));
      directoryCaption.paint(
        canvas,
        Offset(copyLeft, copyTop + caption.height + captionGap),
      );

      final height = (footerTop + qrBoxSize + _inset).ceil();
      final bounds = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
      final frame = RRect.fromRectAndRadius(
        bounds.deflate(_frameInset),
        const Radius.circular(52),
      );
      // The contents determine the height. Paint the frame and backdrop behind them.
      canvas.drawRRect(
        frame,
        Paint()
          ..blendMode = BlendMode.dstOver
          ..color = _outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawRRect(
        frame,
        Paint()
          ..blendMode = BlendMode.dstOver
          ..shader = const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF162825), Color(0xFF101B1C)],
          ).createShader(frame.outerRect),
      );
      canvas.drawRect(
        bounds,
        Paint()
          ..blendMode = BlendMode.dstOver
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF111918), Color(0xFF090F10)],
          ).createShader(bounds),
      );

      picture = recorder.endRecording();
      output = await picture.toImage(width, height);
      final png = await output.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) throw StateError('PNG encoding failed');
      return Uint8List.sublistView(png);
    } finally {
      if (recorder.isRecording) recorder.endRecording().dispose();
      output?.dispose();
      picture?.dispose();
      logo.dispose();
      for (final painter in painters) {
        painter.dispose();
      }
    }
  }
}

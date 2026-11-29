import 'package:darjar/app/routing/app_router.dart';
import 'package:darjar/features/directory/presentation/professional_share_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'exports a shareable portrait with a different QR for each profile',
    () async {
      // Browser unit tests need an asset-channel fixture for the logo.
      final logo = img.Image(width: 8, height: 8)
        ..clear(img.ColorRgb8(15, 118, 110));
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMessageHandler(
        'flutter/assets',
        (_) async => ByteData.sublistView(img.encodePng(logo)),
      );
      addTearDown(
        () => messenger.setMockMessageHandler('flutter/assets', null),
      );

      Future<img.Image> render(
        String id, {
        List<String> services = const ['الكهرباء', 'السباكة', 'إصلاح الأجهزة'],
      }) async {
        final png = await ProfessionalShareCard.render(
          name: 'محمد العلوي',
          specialty: 'صيانة المنزل',
          city: 'الدار البيضاء',
          categoryId: 'home-maintenance',
          services: services,
          recommendationCount: 12,
          url: AppRoutes.directoryProfileUrl(id),
          locale: const Locale('ar'),
          direction: TextDirection.rtl,
        );
        return img.decodePng(png)!;
      }

      final card = await render('professional-first');
      final other = await render('professional-other');
      expect(card.width, 1080);
      expect(card.height, greaterThanOrEqualTo(1350));
      expect(other.height, card.height);
      expect(card.getPixel(20, 20).r, lessThan(40));
      expect(card.getPixel(124, card.height - 340).r, 255);

      // The QR in the lower-left corner must contain the profile ID.
      var changedPixels = 0;
      for (var y = card.height - 375; y < card.height - 130; y++) {
        for (var x = 130; x < 380; x++) {
          if (card.getPixel(x, y).r != other.getPixel(x, y).r) changedPixels++;
        }
      }
      expect(changedPixels, greaterThan(1000));

      final withManyServices = await render(
        'professional-first',
        services: List.filled(8, 'أعمال صيانة الكهرباء والسباكة والأجهزة'),
      );
      expect(withManyServices.height, greaterThan(card.height));
    },
  );
}

import 'package:darjar/core/utils/darjar_date_format.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';

enum AssemblyDocumentKind { invitation, minutes, attendance }

enum AssemblyMeeting { first, second }

class AssemblyCopy {
  const AssemblyCopy(this.locale);

  final String locale;
  bool get arabic => locale == 'ar';
  String t(String ar, String en) => arabic ? ar : en;

  String get assemblies =>
      t('إدارة الجموع العامة', 'Manage general assemblies');
  String get description => t(
    'حضّر الجموع العامة واستخرج وثائقها وأعلن عنها.',
    'Prepare general assemblies, generate documents, and announce meetings.',
  );
  String get create => t('إنشاء جمع عام', 'Create general assembly');
  String get edit => t('تعديل الجمع العام', 'Edit general assembly');
  String get agenda => t('جدول الأعمال', 'Agenda');
  String get venue => t('مكان الانعقاد', 'Venue');
  String get notes => t('معلومات إضافية', 'Additional information');
  String get president =>
      t('رئيس اتحاد الملاك', 'Co-owners association president');
  String get announce =>
      t('الإعلان عن الجمع العام', 'Announce the general assembly');
  String get error => t(
    'تعذّر إتمام العملية. حاول مجددًا.',
    'Could not complete the action. Try again.',
  );
  String get unavailable =>
      t('هذا الجمع العام غير متاح.', 'This general assembly is unavailable.');

  String kind(GeneralAssemblyKind kind) => switch (kind) {
    GeneralAssemblyKind.ordinary => t('عادي', 'Ordinary'),
    GeneralAssemblyKind.extraordinary => t('استثنائي', 'Extraordinary'),
  };

  String title(GeneralAssemblyKind kind) => t(
    'الجمع العام ال${this.kind(kind)}',
    '${this.kind(kind)} general assembly',
  );

  String cardTitle(GeneralAssemblyKind kind) =>
      arabic ? 'جمع ${this.kind(kind)}' : title(kind);

  String meeting(AssemblyMeeting meeting) => switch (meeting) {
    AssemblyMeeting.first => t('الاجتماع الأول', 'First meeting'),
    AssemblyMeeting.second => t('الاجتماع الثاني', 'Second meeting'),
  };

  String document(AssemblyDocumentKind kind) => switch (kind) {
    AssemblyDocumentKind.invitation => t(
      'استدعاء الجمع العام',
      'General assembly invitation',
    ),
    AssemblyDocumentKind.minutes => t(
      'محضر الجمع العام',
      'General assembly minutes',
    ),
    AssemblyDocumentKind.attendance => t('ورقة الحضور', 'Attendance sheet'),
  };

  String dateTime(DateTime value) {
    final date = DarJarDateFormat.yMMMd(value, locale);
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$date • $hour:$minute';
  }
}

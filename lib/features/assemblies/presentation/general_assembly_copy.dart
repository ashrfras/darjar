import 'package:darjar/core/utils/darjar_date_format.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';

enum AssemblyDocumentKind { invitation, minutes, attendance }

class AssemblyCopy {
  const AssemblyCopy(this.locale);

  final String locale;
  bool get arabic => locale == 'ar';
  String t(String ar, String en, [String? zgh]) => switch (locale) {
    'ar' => ar,
    'zgh' => zgh ?? en,
    _ => en,
  };

  String get assemblies => t(
    'إدارة الجموع العامة',
    'Manage general assemblies',
    'ⵜⴰⴷⴱⵍⵜ ⵏ ⵉⴳⵔⴰⵡⵏ ⵉⵎⴰⵜⴰⵢⵏ',
  );
  String get description => t(
    'حضّر الجموع العامة واستخرج وثائقها وأعلن عنها.',
    'Prepare general assemblies, generate documents, and announce meetings.',
    'ⵙⵡⵊⴷ ⵉⴳⵔⴰⵡⵏ, ⵙⵙⵓⴼⵖ ⵉⵙⵎⴰⵏ, ⵙⵙⵉⵡⴹ ⵉ ⵉⵎⵣⴷⴰⵖ.',
  );
  String get create =>
      t('إنشاء جمع عام', 'Create general assembly', 'ⵙⵏⵓⵍⴼⵓ ⴰⴳⵔⴰⵡ ⴰⵎⴰⵜⴰⵢ');
  String get edit =>
      t('تعديل الجمع العام', 'Edit general assembly', 'ⵙⵏⴼⵍ ⴰⴳⵔⴰⵡ ⴰⵎⴰⵜⴰⵢ');
  String get agenda => t('جدول الأعمال', 'Agenda', 'ⴰⵖⴰⵡⴰⵙ ⵏ ⵜⵎⵙⴰⵍ');
  String get venue => t('مكان الانعقاد', 'Venue', 'ⴰⴷⵖⴰⵔ ⵏ ⵓⴳⵔⴰⵡ');
  String get notes =>
      t('معلومات إضافية', 'Additional information', 'ⵉⵙⴰⵍⵏ ⵉⵎⵔⵏⵓⵜⵏ');
  String get president => t(
    'رئيس اتحاد الملاك',
    'Co-owners association president',
    'ⴰⵙⵍⵡⴰⵢ ⵏ ⵜⵎⵓⵏⵜ ⵏ ⵉⵎⴰⵙⵙⵏ',
  );
  String get error => t(
    'تعذّر إتمام العملية. حاول مجددًا.',
    'Could not complete the action. Try again.',
    'ⵓⵔ ⵜⴽⵎⵉⵍ ⵜⵉⴳⴰⵡⵜ. ⴰⵔⵎ ⴷⴰⵖ.',
  );
  String get unavailable => t(
    'هذا الجمع العام غير متاح.',
    'This general assembly is unavailable.',
    'ⵓⵔ ⵉⵊⴷⵉⵍ ⵓⴳⵔⴰⵡ ⴰⴷ.',
  );

  String kind(GeneralAssemblyKind kind) => switch (kind) {
    GeneralAssemblyKind.ordinary => t('عادي', 'Ordinary', 'ⴰⵎⴰⴳⵏⵓ'),
    GeneralAssemblyKind.extraordinary => t(
      'استثنائي',
      'Extraordinary',
      'ⵓⵙⵍⵉⴳ',
    ),
  };

  String title(GeneralAssemblyKind kind) => t(
    'الجمع العام ال${this.kind(kind)}',
    '${this.kind(kind)} general assembly',
    'ⴰⴳⵔⴰⵡ ⴰⵎⴰⵜⴰⵢ ${this.kind(kind)}',
  );

  String cardTitle(GeneralAssemblyKind kind) =>
      arabic && kind == GeneralAssemblyKind.extraordinary
      ? 'جمع عام استثنائي'
      : title(kind);

  String get additionalActions =>
      t('إجراءات إضافية', 'Additional actions', 'ⵜⵉⴳⴰⵡⵉⵏ ⵜⵉⵎⵔⵏⵓⵜⵉⵏ');
  String get editDetails => t(
    'تعديل تفاصيل الجمع العام',
    'Edit assembly details',
    'ⵙⵏⴼⵍ ⵉⴼⵔⴷⵉⵙⵏ ⵏ ⵓⴳⵔⴰⵡ',
  );
  String get deleteAssembly =>
      t('حذف الجمع العام', 'Delete general assembly', 'ⴽⴽⵙ ⴰⴳⵔⴰⵡ ⴰⵎⴰⵜⴰⵢ');
  String get confirmDeleteAssembly => t(
    'سيُحذف الجمع العام ومحضره إن وُجد. هل تريد المتابعة؟',
    'The assembly and its minutes, if any, will be deleted. Continue?',
    'ⴰⴷ ⵉⵜⵜⵓⴽⴽⵙ ⵓⴳⵔⴰⵡ ⴷ ⵓⵏⵇⵇⵉⵙ ⵏⵏⵙ ⵎⵛ ⵉⵍⵍⴰ. ⴰⴷ ⵜⵙⵎⴷⴷ؟',
  );

  String meeting(AssemblyMeeting meeting) => switch (meeting) {
    AssemblyMeeting.first => t(
      'الاجتماع الأول',
      'First meeting',
      'ⴰⴳⵔⴰⵡ ⴰⵎⵣⵡⴰⵔⵓ',
    ),
    AssemblyMeeting.second => t(
      'الاجتماع الثاني',
      'Second meeting',
      'ⴰⴳⵔⴰⵡ ⵡⵉⵙ ⵙⵉⵏ',
    ),
  };

  String document(AssemblyDocumentKind kind) => switch (kind) {
    AssemblyDocumentKind.invitation => t(
      'استدعاء الجمع العام',
      'General assembly invitation',
      'ⵜⵉⵖⵔⵉⵜ ⵏ ⵓⴳⵔⴰⵡ ⴰⵎⴰⵜⴰⵢ',
    ),
    AssemblyDocumentKind.minutes => t(
      'محضر الجمع العام',
      'General assembly minutes',
      'ⴰⵏⵇⵇⵉⵙ ⵏ ⵓⴳⵔⴰⵡ ⴰⵎⴰⵜⴰⵢ',
    ),
    AssemblyDocumentKind.attendance => t(
      'ورقة حضور الجمع العام',
      'General assembly attendance sheet',
      'ⵜⴰⴼⵔⵓⴽⵜ ⵏ ⵢⵉⵍⵍⴰⵏ',
    ),
  };

  String dateTime(DateTime value) {
    final date = DarJarDateFormat.yMMMd(value, locale);
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$date • $hour:$minute';
  }
}

extension AssemblyMinutesCopy on AssemblyCopy {
  String get preparation =>
      t('التحضير للجمع العام', 'Prepare for the assembly', 'ⴰⵙⵡⵊⴷ ⵉ ⵓⴳⵔⴰⵡ');
  String get invitationHint => t(
    'استخراج الاستدعاء الرسمي.',
    'Generate the official invitation.',
    'ⵙⵙⵓⴼⵖ ⵜⵉⵖⵔⵉⵜ ⵜⵓⵏⵚⵉⴱⵜ.',
  );
  String get attendanceAction =>
      t('ورقة الحضور', 'Attendance sheet', 'ⵜⴰⴼⵔⵓⴽⵜ ⵏ ⵢⵉⵍⵍⴰⵏ');
  String get attendanceHint => t(
    'استخراج ورقة حضور الملاك.',
    'Generate the co-owners’ attendance sheet.',
    'ⵙⵙⵓⴼⵖ ⵜⴰⴼⵔⵓⴽⵜ ⵏ ⵢⵉⵍⵍⴰⵏ ⵏ ⵉⵎⴰⵙⵙⵏ.',
  );
  String get notify => t('إشعار السكان', 'Notify residents', 'ⴰⵙⵙⵉⵡⴹ ⵉ ⵉⵎⵣⴷⴰⵖ');
  String get notifyHint => t(
    'نشر مناسبة الجمع العام.',
    'Publish the general assembly event.',
    'ⵣⵔⵓ ⵜⴰⵏⵜⴰⵍⴰ ⵏ ⵓⴳⵔⴰⵡ.',
  );
  String get prepareMinutes =>
      t('إعداد المحضر', 'Prepare minutes', 'ⴰⵙⵡⵊⴷ ⵏ ⵓⵏⵇⵇⵉⵙ');
  String get prepareHint => t(
    'تسجيل الحضور والمداولات والقرارات.',
    'Record attendance, deliberations, and decisions.',
    'ⵙⵎⵎⵉⵎⵉ ⵢⵉⵍⵍⴰⵏ, ⵉⵎⵛⴰⵡⴰⵔⵏ ⴷ ⵉⵖⵜⴰⵙⵏ.',
  );
  String get resumeMinutes =>
      t('استكمال المحضر', 'Continue minutes', 'ⴰⵙⵎⴷ ⵏ ⵓⵏⵇⵇⵉⵙ');
  String get draftSaved =>
      t('تم حفظ المسودة.', 'Draft saved.', 'ⵜⵜⵓⵃⵔⴰ ⵜⵎⵙⵉⵔⵉⵏⵜ.');
  String get previewMinutes =>
      t('معاينة المحضر', 'Preview minutes', 'ⴰⵙⵏⵉⵎⵍ ⵏ ⵓⵏⵇⵇⵉⵙ');
  String get minutesReady => t(
    'المحضر جاهز للطباعة والتوقيع.',
    'The minutes are ready to print and sign.',
    'ⵉⵡⵊⴷ ⵓⵏⵇⵇⵉⵙ ⵉ ⵓⵙⵉⴳⴳⵣ ⴷ ⵓⵣⵎⵎⴻⵎ.',
  );
  String get editMinutes => t('تعديل المحضر', 'Edit minutes', 'ⴰⵙⵏⴼⵍ ⵏ ⵓⵏⵇⵇⵉⵙ');
  String get meetingAttendance =>
      t('الانعقاد والحضور', 'Meeting and attendance', 'ⴰⴳⵔⴰⵡ ⴷ ⵢⵉⵍⵍⴰⵏ');
  String get heldMeeting => t('الاجتماع المنعقد', 'Meeting held', 'ⴰⴳⵔⴰⵡ ⵉⴳⴰⵏ');
  String get confirmHeld => t(
    'أؤكد انعقاد الاجتماع',
    'I confirm the meeting took place',
    'ⵙⵙⵉⴷⴷⵉⵖ ⵉⵙ ⵉⴳⴰ ⵓⴳⵔⴰⵡ',
  );
  String get openingTime =>
      t('ساعة الافتتاح', 'Opening time', 'ⵜⵉⵣⵉ ⵏ ⵓⵏⵏⵓⵔⵣⵎ');
  String get ownersTotal =>
      t('إجمالي الملاك المشتركين', 'Total co-owners', 'ⴰⵎⵓⵜⵜⵉ ⵏ ⵉⵎⴰⵙⵙⵏ');
  String get attendanceTotal => t(
    'إجمالي الملاك الحاضرين والممثلين',
    'Total owners present or represented',
    'ⴰⵎⵓⵜⵜⵉ ⵏ ⵉⵎⴰⵙⵙⵏ ⵉⵍⵍⴰⵏ ⵏⵉⵖ ⵉⵜⵜⵓⵎⵙⴰⵙⴰⵏ',
  );
  String get quorum => t('النصاب القانوني', 'Quorum', 'ⴰⵎⴹⴰⵏ ⴰⵣⵔⴼⴰⵏ');
  String quorumValue(AssemblyQuorum value) => switch (value) {
    AssemblyQuorum.met => t('مكتمل', 'Met', 'ⵉⴽⵎⵍ'),
    AssemblyQuorum.notMet => t('غير مكتمل', 'Not met', 'ⵓⵔ ⵉⴽⵎⵉⵍ'),
  };
  String get officers =>
      t('مكتب الجمع العام', 'Meeting officers', 'ⵜⴰⵏⴱⴰⴹⵜ ⵏ ⵓⴳⵔⴰⵡ');
  String get chair => t('رئيس الجلسة', 'Chair', 'ⴰⵙⵍⵡⴰⵢ ⵏ ⵓⴳⵔⴰⵡ');
  String get secretary => t('كاتب المحضر', 'Secretary', 'ⴰⵎⴰⵔⴰ ⵏ ⵓⵏⵇⵇⵉⵙ');
  String get chooseResident =>
      t('اختر من سكان الإقامة', 'Choose a resident', 'ⴼⵔⵏ ⴰⵎⵣⴷⴰⵖ');
  String get deliberations => t(
    'المداولات والقرارات',
    'Deliberations and decisions',
    'ⵉⵎⵛⴰⵡⴰⵔⵏ ⴷ ⵉⵖⵜⴰⵙⵏ',
  );
  String get summary => t(
    'ملخص المداولات والقرار المتخذ',
    'Deliberations and decision summary',
    'ⴰⴳⵣⵓⵍ ⵏ ⵉⵎⵛⴰⵡⴰⵔⵏ ⴷ ⵓⵖⵜⴰⵙ',
  );
  String get votingMethod =>
      t('طريقة التصويت', 'Voting method', 'ⵜⴰⵔⴰⵢⵜ ⵏ ⵓⵙⵜⴰⵢ');
  String method(AssemblyVotingMethod value) => switch (value) {
    AssemblyVotingMethod.unanimous => t(
      'بالإجماع',
      'Unanimous',
      'ⵙ ⵓⵎⵙⴰⵙⴰ ⵏ ⴽⵓⵍⵍⵓ',
    ),
    AssemblyVotingMethod.detailed => t(
      'تصويت مفصّل',
      'Recorded vote',
      'ⴰⵙⵜⴰⵢ ⵙ ⵜⴼⵔⴽⵜ',
    ),
    AssemblyVotingMethod.none => t(
      'لم يُجرَ تصويت',
      'No vote held',
      'ⵓⵔ ⵉⵍⵍⵉ ⵓⵙⵜⴰⵢ',
    ),
  };
  String get forVotes => t('عدد الموافقين', 'Votes for', 'ⴰⵎⴹⴰⵏ ⵏ ⵡⵉⵏⵏⴰ ⵉⵇⴱⵍⵏ');
  String get againstVotes =>
      t('عدد المعارضين', 'Votes against', 'ⴰⵎⴹⴰⵏ ⵏ ⵡⵉⵏⵏⴰ ⵓⵔ ⵉⵇⴱⵉⵍⵏ');
  String get abstentions =>
      t('عدد الممتنعين', 'Abstentions', 'ⴰⵎⴹⴰⵏ ⵏ ⵡⵉⵏⵏⴰ ⵓⵔ ⵙⵜⵉⵏ');
  String get outcome => t('نتيجة البند', 'Item outcome', 'ⵜⴰⵢⴰⴼⵓⵜ ⵏ ⵜⵎⵙⴰⵍⵜ');
  String outcomeValue(AssemblyOutcome value) => switch (value) {
    AssemblyOutcome.approved => t('مصادق عليه', 'Approved', 'ⵉⵜⵜⵓⵇⴱⵍ'),
    AssemblyOutcome.rejected => t('غير مصادق عليه', 'Rejected', 'ⵓⵔ ⵉⵜⵜⵓⵇⴱⵉⵍ'),
    AssemblyOutcome.deferred => t('مؤجل', 'Deferred', 'ⵉⵜⵜⵓⵙⵙⵓⵔⵢ'),
    AssemblyOutcome.discussed => t(
      'تمت مناقشته دون اتخاذ قرار',
      'Discussed without a decision',
      'ⵉⵜⵜⵓⵎⵛⴰⵡⴰⵔ ⵙ ⵓⵔ ⵉⵍⵍⵉ ⵓⵖⵜⴰⵙ',
    ),
  };
  String get closing =>
      t('اختتام الجمع العام', 'Closing the assembly', 'ⴰⵙⵎⴷ ⵏ ⵓⴳⵔⴰⵡ');
  String get closingTime =>
      t('ساعة اختتام الجلسة', 'Closing time', 'ⵜⵉⵣⵉ ⵏ ⵓⵙⵎⴷ');
  String get nextDay => t('اليوم التالي', 'Next day', 'ⴰⵙⵙ ⵉⴷⴷⴰⵏ');
  String get writtenAt =>
      t('مكان تحرير المحضر', 'Place of issue', 'ⴰⴷⵖⴰⵔ ⵏ ⵜⵉⵔⵔⴰ');
  String get writtenOn =>
      t('تاريخ تحرير المحضر', 'Date of issue', 'ⴰⵣⵎⵣ ⵏ ⵜⵉⵔⵔⴰ');
  String get remarks =>
      t('ملاحظات ختامية', 'Closing remarks', 'ⵜⵉⵣⵎⵎⵉⵎⵉⵏ ⵜⵉⵏⴳⴳⵓⵔⴰ');
  String get saveDraft => t('حفظ المسودة', 'Save draft', 'ⵃⵔⵓ ⵜⴰⵎⵙⵉⵔⵉⵏⵜ');
  String get saveAndPreview =>
      t('حفظ ومعاينة المحضر', 'Save and preview minutes', 'ⵃⵔⵓ ⴷ ⵙⵙⴽⵏ ⴰⵏⵇⵇⵉⵙ');
  String get requiredField =>
      t('هذا الحقل مطلوب.', 'This field is required.', 'ⵉⵇⵇⴰⵏ ⵓⵔⵜⵉ ⴰⴷ.');
  String get chooseTime => t('اختر الساعة', 'Choose a time', 'ⴼⵔⵏ ⵜⵉⵣⵉ');
  String get invalidNumber => t(
    'أدخل عددًا صحيحًا صالحًا.',
    'Enter a valid whole number.',
    'ⵙⴽⵛⵎ ⴰⵎⴹⴰⵏ ⵉⵖⵓⴷⴰⵏ.',
  );
  String get attendanceExceeded => t(
    'عدد الحاضرين والممثلين يتجاوز إجمالي الملاك.',
    'Attendance exceeds the total number of owners.',
    'ⵉⴳⴳⴰⵔ ⵓⵎⴹⴰⵏ ⵏ ⵢⵉⵍⵍⴰⵏ ⵡⵉⵏ ⵉⵎⴰⵙⵙⵏ.',
  );
  String get votesExceeded => t(
    'مجموع الأصوات يتجاوز عدد الحاضرين والممثلين.',
    'The vote total exceeds attendance.',
    'ⵉⴳⴳⴰⵔ ⵓⵎⴹⴰⵏ ⵏ ⵢⵉⵙⵜⴰⵢⵏ ⵡⵉⵏ ⵢⵉⵍⵍⴰⵏ.',
  );
  String get meetingInFuture => t(
    'يمكن إكمال المحضر بعد اختتام الاجتماع.',
    'Complete the minutes after the meeting ends.',
    'ⵙⵎⴷ ⴰⵏⵇⵇⵉⵙ ⴹⴼⴼⵉⵔ ⵓⵙⵎⴷ ⵏ ⵓⴳⵔⴰⵡ.',
  );
  String get invalidIssueDate => t(
    'اختر تاريخًا من يوم اختتام الاجتماع إلى اليوم.',
    'Choose a date between the meeting’s closing day and today.',
    'ⴼⵔⵏ ⴰⵣⵎⵣ ⵣⴳ ⵡⴰⵙⵙ ⵏ ⵓⵙⵎⴷ ⴰⵔ ⵡⴰⵙⵙ ⴰⴷ.',
  );
  String get minutesChanged => t(
    'تغيّر الجمع العام أو المحضر أثناء التعديل. أعد فتح الصفحة قبل الحفظ.',
    'The assembly or minutes changed during editing. Reopen the page before saving.',
    'ⵉⵏⴼⵍ ⵓⴳⵔⴰⵡ ⵏⵉⵖ ⵓⵏⵇⵇⵉⵙ. ⴰⵔⵣⵎ ⵜⴰⵙⵏⴰ ⴷⴰⵖ.',
  );
  String get signature => t('التوقيع', 'Signature', 'ⴰⵣⵎⵎⴻⵎ');
  String get saveInDocuments => t(
    'حفظ في وثائق الإقامة',
    'Save to residence documents',
    'ⵃⵔⵓ ⴳ ⵉⵙⵎⴰⵏ ⵏ ⵜⵣⴷⵓⵖⵜ',
  );
  String get share => t('مشاركة', 'Share', 'ⴱⴹⵓ');
}

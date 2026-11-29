import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_zgh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('zgh'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'دارجار'**
  String get appName;

  /// No description provided for @siteTitle.
  ///
  /// In ar, this message translates to:
  /// **'دارجار - كل ما يهمّ إقامتك في مكان واحد'**
  String get siteTitle;

  /// No description provided for @dataLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل البيانات…'**
  String get dataLoading;

  /// No description provided for @brandLatin.
  ///
  /// In ar, this message translates to:
  /// **'DarJar'**
  String get brandLatin;

  /// No description provided for @community.
  ///
  /// In ar, this message translates to:
  /// **'الموجز'**
  String get community;

  /// No description provided for @directory.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get directory;

  /// No description provided for @demoResidence.
  ///
  /// In ar, this message translates to:
  /// **'إقامة الياسمين'**
  String get demoResidence;

  /// No description provided for @selectResidence.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الإقامة'**
  String get selectResidence;

  /// No description provided for @residenceSwitcherDescription.
  ///
  /// In ar, this message translates to:
  /// **'اختر الإقامة التي تريد تصفحها وإدارتها الآن.'**
  String get residenceSwitcherDescription;

  /// No description provided for @newResidence.
  ///
  /// In ar, this message translates to:
  /// **'إقامة جديدة'**
  String get newResidence;

  /// No description provided for @newResidenceDescription.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء أو الانضمام إلى إقامة جديدة'**
  String get newResidenceDescription;

  /// No description provided for @switchingResidence.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تغيير الإقامة…'**
  String get switchingResidence;

  /// No description provided for @currentResidence.
  ///
  /// In ar, this message translates to:
  /// **'الحالية'**
  String get currentResidence;

  /// No description provided for @acceptInvitation.
  ///
  /// In ar, this message translates to:
  /// **'انضمام'**
  String get acceptInvitation;

  /// No description provided for @residenceInvitations.
  ///
  /// In ar, this message translates to:
  /// **'دعوات الإقامة الجديدة'**
  String get residenceInvitations;

  /// No description provided for @residenceContextLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل إقامات الحساب.'**
  String get residenceContextLoadError;

  /// No description provided for @residenceDisplayName.
  ///
  /// In ar, this message translates to:
  /// **'إقامة {name}'**
  String residenceDisplayName(String name);

  /// No description provided for @communityDescription.
  ///
  /// In ar, this message translates to:
  /// **'موجز نشاط الإقامة ومنشورات السكان والإعلانات.'**
  String get communityDescription;

  /// No description provided for @shellPreviewDescription.
  ///
  /// In ar, this message translates to:
  /// **'معاينة هيكل التنقل المتجاوب. ستُضاف وظائف المنتج في المرحلة الثانية.'**
  String get shellPreviewDescription;

  /// No description provided for @milestoneTwo.
  ///
  /// In ar, this message translates to:
  /// **'قريباً في المرحلة الثانية'**
  String get milestoneTwo;

  /// No description provided for @buttons.
  ///
  /// In ar, this message translates to:
  /// **'الأزرار'**
  String get buttons;

  /// No description provided for @primaryAction.
  ///
  /// In ar, this message translates to:
  /// **'إجراء أساسي'**
  String get primaryAction;

  /// No description provided for @secondaryAction.
  ///
  /// In ar, this message translates to:
  /// **'إجراء ثانوي'**
  String get secondaryAction;

  /// No description provided for @disabledAction.
  ///
  /// In ar, this message translates to:
  /// **'غير متاح'**
  String get disabledAction;

  /// No description provided for @fields.
  ///
  /// In ar, this message translates to:
  /// **'الحقول'**
  String get fields;

  /// No description provided for @residenceName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الإقامة'**
  String get residenceName;

  /// No description provided for @residenceNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: النخيل'**
  String get residenceNameHint;

  /// No description provided for @chipsAndBadges.
  ///
  /// In ar, this message translates to:
  /// **'الشرائح والشارات'**
  String get chipsAndBadges;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @announcements.
  ///
  /// In ar, this message translates to:
  /// **'الإعلانات'**
  String get announcements;

  /// No description provided for @newLabel.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get newLabel;

  /// No description provided for @completedLabel.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get completedLabel;

  /// No description provided for @processingLabel.
  ///
  /// In ar, this message translates to:
  /// **'قيد المعالجة'**
  String get processingLabel;

  /// No description provided for @cards.
  ///
  /// In ar, this message translates to:
  /// **'البطاقات'**
  String get cards;

  /// No description provided for @sampleCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعلان من الإقامة'**
  String get sampleCardTitle;

  /// No description provided for @sampleCardDescription.
  ///
  /// In ar, this message translates to:
  /// **'نموذج لبطاقة محتوى بسيطة وواضحة داخل دارجار.'**
  String get sampleCardDescription;

  /// No description provided for @onboardingHeadline.
  ///
  /// In ar, this message translates to:
  /// **'كل ما يخص إقامتك، في مكان واحد.'**
  String get onboardingHeadline;

  /// No description provided for @onboardingDescription.
  ///
  /// In ar, this message translates to:
  /// **'تابع أخبار إقامتك، واكتشف الخدمات المحلية، واطّلع على الشؤون المالية بكل وضوح وشفافية.'**
  String get onboardingDescription;

  /// No description provided for @onboardingCreateResidence.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ إقامتك'**
  String get onboardingCreateResidence;

  /// No description provided for @onboardingJoinResidence.
  ///
  /// In ar, this message translates to:
  /// **'انضمّ لإقامتك'**
  String get onboardingJoinResidence;

  /// No description provided for @onboardingOfferServices.
  ///
  /// In ar, this message translates to:
  /// **'اعرض خدماتك'**
  String get onboardingOfferServices;

  /// No description provided for @landingDarjarTitle.
  ///
  /// In ar, this message translates to:
  /// **'دارجار'**
  String get landingDarjarTitle;

  /// No description provided for @landingDarjarDescription.
  ///
  /// In ar, this message translates to:
  /// **'مكان واحد يجمع أخبار الإقامة ومعلوماتها وشؤونها اليومية، ليبقى كل ساكن على اطّلاع.'**
  String get landingDarjarDescription;

  /// No description provided for @landingFinanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'مالية الإقامة'**
  String get landingFinanceTitle;

  /// No description provided for @landingFinanceDescription.
  ///
  /// In ar, this message translates to:
  /// **'صورة واضحة عن المداخيل والمصاريف والرصيد الحالي، مع سجل المعاملات والوثائق الداعمة عند توفرها.'**
  String get landingFinanceDescription;

  /// No description provided for @landingCommunityTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموجز'**
  String get landingCommunityTitle;

  /// No description provided for @landingCommunityDescription.
  ///
  /// In ar, this message translates to:
  /// **'نشاط الإقامة ومنشورات السكان وتواصل منظّم حول ما يهم الحياة المشتركة.'**
  String get landingCommunityDescription;

  /// No description provided for @landingServicesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get landingServicesTitle;

  /// No description provided for @landingServicesDescription.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف خدمات محلية مفيدة وتجارب يشاركها مجتمع دارجار لتسهيل احتياجات الإقامة اليومية.'**
  String get landingServicesDescription;

  /// No description provided for @landingManagementTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الإقامة'**
  String get landingManagementTitle;

  /// No description provided for @landingManagementDescription.
  ///
  /// In ar, this message translates to:
  /// **'أدوات بسيطة لتنظيم الشقق والسكان والاشتراكات وبيانات الإقامة، حسب صلاحيات كل مستخدم.'**
  String get landingManagementDescription;

  /// No description provided for @landingCtaTitle.
  ///
  /// In ar, this message translates to:
  /// **'إقامتك أقرب إليك مع دارجار'**
  String get landingCtaTitle;

  /// No description provided for @landingCtaDescription.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن وأنشئ إقامتك أو انضم إلى جيرانك.'**
  String get landingCtaDescription;

  /// No description provided for @landingSupport.
  ///
  /// In ar, this message translates to:
  /// **'الدعم والتواصل'**
  String get landingSupport;

  /// No description provided for @landingDeleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get landingDeleteAccount;

  /// No description provided for @landingSupportDescription.
  ///
  /// In ar, this message translates to:
  /// **'يسعدنا مساعدتك والإجابة عن استفساراتك عبر البريد الإلكتروني.'**
  String get landingSupportDescription;

  /// No description provided for @landingSupportEmailAction.
  ///
  /// In ar, this message translates to:
  /// **'إرسال بريد إلكتروني'**
  String get landingSupportEmailAction;

  /// No description provided for @landingLearnMore.
  ///
  /// In ar, this message translates to:
  /// **'تعرّف أكثر'**
  String get landingLearnMore;

  /// No description provided for @getStarted.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get getStarted;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @residenceSetupTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف تريد أن تبدأ؟'**
  String get residenceSetupTitle;

  /// No description provided for @residenceSetupDescription.
  ///
  /// In ar, this message translates to:
  /// **'انضم إلى إقامتك، أو أنشئ إقامة لجيرانك، أو أضف خدماتك إلى دليل المدينة.'**
  String get residenceSetupDescription;

  /// No description provided for @residenceSetupSignedInAs.
  ///
  /// In ar, this message translates to:
  /// **'أنت مسجّل الدخول بالرقم'**
  String get residenceSetupSignedInAs;

  /// No description provided for @joinMyResidence.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام إلى إقامتي'**
  String get joinMyResidence;

  /// No description provided for @joinMyResidenceDescription.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن إقامتك باستعمال الرمز الذي حصلت عليه.'**
  String get joinMyResidenceDescription;

  /// No description provided for @createNewResidence.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء إقامة جديدة'**
  String get createNewResidence;

  /// No description provided for @createNewResidenceDescription.
  ///
  /// In ar, this message translates to:
  /// **'أضف إقامتك وابدأ دعوة جيرانك إليها.'**
  String get createNewResidenceDescription;

  /// No description provided for @createResidenceFormDescription.
  ///
  /// In ar, this message translates to:
  /// **'أدخل معلومات الإقامة ومعلوماتك الأساسية للمتابعة.'**
  String get createResidenceFormDescription;

  /// No description provided for @yourInformation.
  ///
  /// In ar, this message translates to:
  /// **'معلوماتك'**
  String get yourInformation;

  /// No description provided for @setupChecklistTitle.
  ///
  /// In ar, this message translates to:
  /// **'لنبدأ بإعداد إقامتك!'**
  String get setupChecklistTitle;

  /// No description provided for @setupChecklistDescription.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إعداد إقامتك تدريجيًا، ودعوة جيرانك للانضمام إليها.'**
  String get setupChecklistDescription;

  /// No description provided for @setupChecklistCreateResidence.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الإقامة'**
  String get setupChecklistCreateResidence;

  /// No description provided for @setupChecklistSetFloorCount.
  ///
  /// In ar, this message translates to:
  /// **'تحديد عدد الطوابق'**
  String get setupChecklistSetFloorCount;

  /// No description provided for @setupChecklistAddApartments.
  ///
  /// In ar, this message translates to:
  /// **'إضافة الشقق'**
  String get setupChecklistAddApartments;

  /// No description provided for @setupChecklistInviteNeighbors.
  ///
  /// In ar, this message translates to:
  /// **'دعوة الجيران'**
  String get setupChecklistInviteNeighbors;

  /// No description provided for @setupChecklistHide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء هذه البطاقة'**
  String get setupChecklistHide;

  /// No description provided for @setupChecklistHiddenNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إخفاء بطاقة الإعداد'**
  String get setupChecklistHiddenNotificationTitle;

  /// No description provided for @setupChecklistHiddenNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'انقر هنا لإظهارها مجددًا في الموجز.'**
  String get setupChecklistHiddenNotificationBody;

  /// No description provided for @setupChecklistProgress.
  ///
  /// In ar, this message translates to:
  /// **'{completed} من {total} خطوات'**
  String setupChecklistProgress(int completed, int total);

  /// No description provided for @createResidence.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء إقامة'**
  String get createResidence;

  /// No description provided for @joinResidence.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام إلى إقامة'**
  String get joinResidence;

  /// No description provided for @city.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get city;

  /// No description provided for @cityHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الدار البيضاء'**
  String get cityHint;

  /// No description provided for @citySelectHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر المدينة'**
  String get citySelectHint;

  /// No description provided for @cityPickerTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختيار المدينة'**
  String get cityPickerTitle;

  /// No description provided for @citySearchLabel.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن مدينة'**
  String get citySearchLabel;

  /// No description provided for @citySearchHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم المدينة للبحث، مثال: الدار البيضاء'**
  String get citySearchHint;

  /// No description provided for @citySearchPrompt.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بكتابة اسم المدينة لتظهر النتائج.'**
  String get citySearchPrompt;

  /// No description provided for @citySearchNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لم نعثر على مدينة بهذا الاسم. جرّب كتابة اسم آخر.'**
  String get citySearchNoResults;

  /// No description provided for @cityCasablanca.
  ///
  /// In ar, this message translates to:
  /// **'الدار البيضاء'**
  String get cityCasablanca;

  /// No description provided for @cityRabat.
  ///
  /// In ar, this message translates to:
  /// **'الرباط'**
  String get cityRabat;

  /// No description provided for @cityMarrakesh.
  ///
  /// In ar, this message translates to:
  /// **'مراكش'**
  String get cityMarrakesh;

  /// No description provided for @cityTangier.
  ///
  /// In ar, this message translates to:
  /// **'طنجة'**
  String get cityTangier;

  /// No description provided for @cityAgadir.
  ///
  /// In ar, this message translates to:
  /// **'أكادير'**
  String get cityAgadir;

  /// No description provided for @cityFes.
  ///
  /// In ar, this message translates to:
  /// **'فاس'**
  String get cityFes;

  /// No description provided for @unit.
  ///
  /// In ar, this message translates to:
  /// **'السكن'**
  String get unit;

  /// No description provided for @unitHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: العمارة B، الشقة 12'**
  String get unitHint;

  /// No description provided for @invitationCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدعوة'**
  String get invitationCode;

  /// No description provided for @invitationCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 48273165'**
  String get invitationCodeHint;

  /// No description provided for @createAndContinue.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الإقامة والمتابعة'**
  String get createAndContinue;

  /// No description provided for @joinAndContinue.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام والمتابعة'**
  String get joinAndContinue;

  /// No description provided for @residenceAddressHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 12 شارع الياسمين، حي المعاريف'**
  String get residenceAddressHint;

  /// No description provided for @countryCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدولة'**
  String get countryCode;

  /// No description provided for @countryCodePickerTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختيار رمز الدولة'**
  String get countryCodePickerTitle;

  /// No description provided for @countryGroupArab.
  ///
  /// In ar, this message translates to:
  /// **'الدول العربية'**
  String get countryGroupArab;

  /// No description provided for @countryGroupEurope.
  ///
  /// In ar, this message translates to:
  /// **'أوروبا'**
  String get countryGroupEurope;

  /// No description provided for @countryGroupNorthAmerica.
  ///
  /// In ar, this message translates to:
  /// **'أمريكا الشمالية'**
  String get countryGroupNorthAmerica;

  /// No description provided for @countryMorocco.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get countryMorocco;

  /// No description provided for @countryAlgeria.
  ///
  /// In ar, this message translates to:
  /// **'الجزائر'**
  String get countryAlgeria;

  /// No description provided for @countryTunisia.
  ///
  /// In ar, this message translates to:
  /// **'تونس'**
  String get countryTunisia;

  /// No description provided for @countryFrance.
  ///
  /// In ar, this message translates to:
  /// **'فرنسا'**
  String get countryFrance;

  /// No description provided for @countrySpain.
  ///
  /// In ar, this message translates to:
  /// **'إسبانيا'**
  String get countrySpain;

  /// No description provided for @countryUnitedStatesCanada.
  ///
  /// In ar, this message translates to:
  /// **'الولايات المتحدة وكندا'**
  String get countryUnitedStatesCanada;

  /// No description provided for @phoneNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneNumber;

  /// No description provided for @phoneNumberHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 06 12 34 56 78'**
  String get phoneNumberHint;

  /// No description provided for @localPhoneNumberHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 6 12 34 56 78'**
  String get localPhoneNumberHint;

  /// No description provided for @firstName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get firstName;

  /// No description provided for @firstNameHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسمك'**
  String get firstNameHint;

  /// No description provided for @lastName.
  ///
  /// In ar, this message translates to:
  /// **'النسب'**
  String get lastName;

  /// No description provided for @lastNameHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل نسبك'**
  String get lastNameHint;

  /// No description provided for @lastNamePrivacyHint.
  ///
  /// In ar, this message translates to:
  /// **'لا يتم إظهار النسب للسكان الآخرين.'**
  String get lastNamePrivacyHint;

  /// No description provided for @joinPhoneDescription.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتفك للتحقق مما إذا كان مرتبطاً بإقامة.'**
  String get joinPhoneDescription;

  /// No description provided for @verificationCodeNotice.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إرسال رمز تحقق إلى رقم هاتفك.'**
  String get verificationCodeNotice;

  /// No description provided for @verificationCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق'**
  String get verificationCode;

  /// No description provided for @verificationCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل أي رمز للاختبار حالياً'**
  String get verificationCodeHint;

  /// No description provided for @verify.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق'**
  String get verify;

  /// No description provided for @phoneNotRegisteredTitle.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرقم غير مسجل في أي إقامة'**
  String get phoneNotRegisteredTitle;

  /// No description provided for @phoneNotRegisteredDescription.
  ///
  /// In ar, this message translates to:
  /// **'إذا كنت قد حصلت على رابط دعوة، فيرجى الضغط عليه للانضمام إلى الإقامة.'**
  String get phoneNotRegisteredDescription;

  /// No description provided for @joinCodeDescription.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز الإقامة، أو أعد النقر على رابط الدعوة لملئه تلقائياً.'**
  String get joinCodeDescription;

  /// No description provided for @searchResidence.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن الإقامة'**
  String get searchResidence;

  /// No description provided for @searchingResidence.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ البحث…'**
  String get searchingResidence;

  /// No description provided for @joinApartmentNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الشقة'**
  String get joinApartmentNumber;

  /// No description provided for @joinApartmentHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر شقتك'**
  String get joinApartmentHint;

  /// No description provided for @joinApartmentOption.
  ///
  /// In ar, this message translates to:
  /// **'الشقة {number} · {building} · {floor}'**
  String joinApartmentOption(String number, String building, String floor);

  /// No description provided for @joinNoApartments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شقق متاحة للاختيار في هذه الإقامة. تواصل مع المسؤول عنها.'**
  String get joinNoApartments;

  /// No description provided for @residenceCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز الإقامة المكوّن من 8 أرقام.'**
  String get residenceCodeInvalid;

  /// No description provided for @residenceCodeNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم نعثر على إقامة بهذا الرمز'**
  String get residenceCodeNotFound;

  /// No description provided for @residenceCodeNotFoundDescription.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق من الرمز مع الشخص الذي أرسله إليك ثم حاول مجدداً.'**
  String get residenceCodeNotFoundDescription;

  /// No description provided for @joinRequestsClosed.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الانضمام متوقفة حالياً في هذه الإقامة.'**
  String get joinRequestsClosed;

  /// No description provided for @sendingJoinRequest.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الانضمام…'**
  String get sendingJoinRequest;

  /// No description provided for @joinRequestSent.
  ///
  /// In ar, this message translates to:
  /// **'تم الانضمام إلى الإقامة'**
  String get joinRequestSent;

  /// No description provided for @joinRequestSentDescription.
  ///
  /// In ar, this message translates to:
  /// **'أصبحت عضويتك فعّالة ويمكنك الآن الدخول إلى محتوى الإقامة.'**
  String get joinRequestSentDescription;

  /// No description provided for @creatingResidence.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ إنشاء الإقامة…'**
  String get creatingResidence;

  /// No description provided for @setupFieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب.'**
  String get setupFieldRequired;

  /// No description provided for @setupCompleteRequiredFields.
  ///
  /// In ar, this message translates to:
  /// **'أكمل جميع معلومات الإقامة والاسم والنسب.'**
  String get setupCompleteRequiredFields;

  /// No description provided for @setupCompleteJoinFields.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم والنسب واختر رقم الشقة.'**
  String get setupCompleteJoinFields;

  /// No description provided for @setupUnexpectedError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال العملية الآن. حاول مجدداً.'**
  String get setupUnexpectedError;

  /// No description provided for @communityFilterSaved.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظة'**
  String get communityFilterSaved;

  /// No description provided for @communityFilterUpdates.
  ///
  /// In ar, this message translates to:
  /// **'التحديثات'**
  String get communityFilterUpdates;

  /// No description provided for @communityFilterEvents.
  ///
  /// In ar, this message translates to:
  /// **'المناسبات'**
  String get communityFilterEvents;

  /// No description provided for @communityFilterPosts.
  ///
  /// In ar, this message translates to:
  /// **'المنشورات'**
  String get communityFilterPosts;

  /// No description provided for @communityFilterFinance.
  ///
  /// In ar, this message translates to:
  /// **'المالية'**
  String get communityFilterFinance;

  /// No description provided for @communityFilterPolls.
  ///
  /// In ar, this message translates to:
  /// **'الاستطلاعات'**
  String get communityFilterPolls;

  /// No description provided for @communityComposerPrompt.
  ///
  /// In ar, this message translates to:
  /// **'بماذا تريد مشاركة السكان؟'**
  String get communityComposerPrompt;

  /// No description provided for @communityActionFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تنفيذ الإجراء.'**
  String get communityActionFailed;

  /// No description provided for @communityLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الموجز.'**
  String get communityLoadFailed;

  /// No description provided for @communityPulse.
  ///
  /// In ar, this message translates to:
  /// **'نبض الإقامة'**
  String get communityPulse;

  /// No description provided for @communityResidentsStat.
  ///
  /// In ar, this message translates to:
  /// **'ساكناً'**
  String get communityResidentsStat;

  /// No description provided for @communityInteractionsThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'تفاعلاً هذا الأسبوع'**
  String get communityInteractionsThisWeek;

  /// No description provided for @communityUpcomingEvents.
  ///
  /// In ar, this message translates to:
  /// **'موعدين قادمين'**
  String get communityUpcomingEvents;

  /// No description provided for @communityPrivateTitle.
  ///
  /// In ar, this message translates to:
  /// **'مساحة خاصة بسكان الإقامة'**
  String get communityPrivateTitle;

  /// No description provided for @communityPrivateDescription.
  ///
  /// In ar, this message translates to:
  /// **'كن ودوداً، واضحاً، واحترم خصوصية جيرانك.'**
  String get communityPrivateDescription;

  /// No description provided for @communityEmptyCategory.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عناصر في هذه الفئة'**
  String get communityEmptyCategory;

  /// No description provided for @communityShowAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get communityShowAll;

  /// No description provided for @communityLike.
  ///
  /// In ar, this message translates to:
  /// **'إعجاب'**
  String get communityLike;

  /// No description provided for @postKindAnnouncement.
  ///
  /// In ar, this message translates to:
  /// **'إعلان رسمي'**
  String get postKindAnnouncement;

  /// No description provided for @postKindQuestion.
  ///
  /// In ar, this message translates to:
  /// **'سؤال'**
  String get postKindQuestion;

  /// No description provided for @postKindComplaint.
  ///
  /// In ar, this message translates to:
  /// **'شكوى'**
  String get postKindComplaint;

  /// No description provided for @postKindSuggestion.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح'**
  String get postKindSuggestion;

  /// No description provided for @postKindAlert.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه'**
  String get postKindAlert;

  /// No description provided for @postKindGeneral.
  ///
  /// In ar, this message translates to:
  /// **'منشور'**
  String get postKindGeneral;

  /// No description provided for @postKindPoll.
  ///
  /// In ar, this message translates to:
  /// **'استطلاع'**
  String get postKindPoll;

  /// No description provided for @postKindEvent.
  ///
  /// In ar, this message translates to:
  /// **'مناسبة'**
  String get postKindEvent;

  /// No description provided for @editPost.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المنشور'**
  String get editPost;

  /// No description provided for @postEditExpired.
  ///
  /// In ar, this message translates to:
  /// **'يمكن تعديل المنشور فقط خلال أول 15 دقيقة من نشره.'**
  String get postEditExpired;

  /// No description provided for @postEditInvalidContent.
  ///
  /// In ar, this message translates to:
  /// **'أدخل نصًا من 1 إلى 5000 حرف.'**
  String get postEditInvalidContent;

  /// No description provided for @postEditFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ التعديل. حاول مرة أخرى.'**
  String get postEditFailed;

  /// No description provided for @deletePost.
  ///
  /// In ar, this message translates to:
  /// **'حذف المنشور'**
  String get deletePost;

  /// No description provided for @deletePostTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف المنشور؟'**
  String get deletePostTitle;

  /// No description provided for @deletePostConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف هذا المنشور؟ لن يعود ظاهراً لسكان الإقامة.'**
  String get deletePostConfirmation;

  /// No description provided for @reportPost.
  ///
  /// In ar, this message translates to:
  /// **'الإبلاغ عن المنشور'**
  String get reportPost;

  /// No description provided for @reportPostTitle.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإبلاغ'**
  String get reportPostTitle;

  /// No description provided for @reportReasonSpam.
  ///
  /// In ar, this message translates to:
  /// **'محتوى مزعج أو متكرر'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In ar, this message translates to:
  /// **'مضايقة أو إساءة'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In ar, this message translates to:
  /// **'محتوى غير لائق'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'انتهاك الخصوصية'**
  String get reportReasonPrivacy;

  /// No description provided for @reportReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'سبب آخر'**
  String get reportReasonOther;

  /// No description provided for @sendReport.
  ///
  /// In ar, this message translates to:
  /// **'إرسال البلاغ'**
  String get sendReport;

  /// No description provided for @reportSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال البلاغ.'**
  String get reportSent;

  /// No description provided for @reportFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إرسال البلاغ. حاول مرة أخرى.'**
  String get reportFailed;

  /// No description provided for @communityApartmentLabel.
  ///
  /// In ar, this message translates to:
  /// **'شقة {number}'**
  String communityApartmentLabel(String number);

  /// No description provided for @communityRolePresident.
  ///
  /// In ar, this message translates to:
  /// **'رئيس'**
  String get communityRolePresident;

  /// No description provided for @communityRoleDeputy.
  ///
  /// In ar, this message translates to:
  /// **'نائب الرئيس'**
  String get communityRoleDeputy;

  /// No description provided for @communityRoleTreasurer.
  ///
  /// In ar, this message translates to:
  /// **'أمين المال'**
  String get communityRoleTreasurer;

  /// No description provided for @communityRoleModerator.
  ///
  /// In ar, this message translates to:
  /// **'مشرف'**
  String get communityRoleModerator;

  /// No description provided for @communityRoleTeam.
  ///
  /// In ar, this message translates to:
  /// **'فريق دارجار'**
  String get communityRoleTeam;

  /// No description provided for @communityRoleResident.
  ///
  /// In ar, this message translates to:
  /// **'ساكن'**
  String get communityRoleResident;

  /// No description provided for @pollVotes.
  ///
  /// In ar, this message translates to:
  /// **'{count} صوت'**
  String pollVotes(int count);

  /// No description provided for @pollVoteRecorded.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل صوتك'**
  String get pollVoteRecorded;

  /// No description provided for @savePost.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get savePost;

  /// No description provided for @communityFeedDescription.
  ///
  /// In ar, this message translates to:
  /// **'آخر نشاط ومنشورات وإعلانات الإقامة.'**
  String get communityFeedDescription;

  /// No description provided for @newPost.
  ///
  /// In ar, this message translates to:
  /// **'منشور جديد'**
  String get newPost;

  /// No description provided for @officialAnnouncement.
  ///
  /// In ar, this message translates to:
  /// **'إعلان رسمي'**
  String get officialAnnouncement;

  /// No description provided for @createPost.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء منشور'**
  String get createPost;

  /// No description provided for @createPostDescription.
  ///
  /// In ar, this message translates to:
  /// **'شارك سؤالاً أو خبراً مع جيرانك داخل الإقامة.'**
  String get createPostDescription;

  /// No description provided for @postContent.
  ///
  /// In ar, this message translates to:
  /// **'محتوى المنشور'**
  String get postContent;

  /// No description provided for @publish.
  ///
  /// In ar, this message translates to:
  /// **'نشر'**
  String get publish;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @directoryPageDescription.
  ///
  /// In ar, this message translates to:
  /// **'دليل الخدمات المحلية التي يضيفها ويوصي بها سكان الإقامات.'**
  String get directoryPageDescription;

  /// No description provided for @directorySearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن خدمة...'**
  String get directorySearchHint;

  /// No description provided for @addService.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خدمة'**
  String get addService;

  /// No description provided for @createService.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خدمة جديدة'**
  String get createService;

  /// No description provided for @editService.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الخدمة'**
  String get editService;

  /// No description provided for @createServiceDescription.
  ///
  /// In ar, this message translates to:
  /// **'أضف معلومات مقدم الخدمة لتصبح متاحة لسكان الإقامات.'**
  String get createServiceDescription;

  /// No description provided for @serviceName.
  ///
  /// In ar, this message translates to:
  /// **'اسم مقدم الخدمة'**
  String get serviceName;

  /// No description provided for @serviceNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: محمد الكهربائي أو شركة الأمان'**
  String get serviceNameHint;

  /// No description provided for @serviceCategory.
  ///
  /// In ar, this message translates to:
  /// **'الصنف الرئيسي'**
  String get serviceCategory;

  /// No description provided for @selectServiceCategory.
  ///
  /// In ar, this message translates to:
  /// **'اختر الصنف الرئيسي'**
  String get selectServiceCategory;

  /// No description provided for @serviceSubcategory.
  ///
  /// In ar, this message translates to:
  /// **'نوع الخدمة'**
  String get serviceSubcategory;

  /// No description provided for @selectServiceSubcategory.
  ///
  /// In ar, this message translates to:
  /// **'اختر نوع الخدمة'**
  String get selectServiceSubcategory;

  /// No description provided for @selectServiceTypesHint.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك اختيار أكثر من نوع خدمة.'**
  String get selectServiceTypesHint;

  /// No description provided for @selectServiceCategoryFirst.
  ///
  /// In ar, this message translates to:
  /// **'اختر الصنف الرئيسي أولاً.'**
  String get selectServiceCategoryFirst;

  /// No description provided for @serviceDescription.
  ///
  /// In ar, this message translates to:
  /// **'وصف الخدمة (اختياري)'**
  String get serviceDescription;

  /// No description provided for @serviceDescriptionHint.
  ///
  /// In ar, this message translates to:
  /// **'اذكر التخصص والخدمات التي يقدمها'**
  String get serviceDescriptionHint;

  /// No description provided for @servicePhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم هاتف الخدمة'**
  String get servicePhone;

  /// No description provided for @serviceNeighborhood.
  ///
  /// In ar, this message translates to:
  /// **'الحي أو منطقة العمل'**
  String get serviceNeighborhood;

  /// No description provided for @serviceNeighborhoodOptional.
  ///
  /// In ar, this message translates to:
  /// **'الحي أو منطقة العمل (اختياري)'**
  String get serviceNeighborhoodOptional;

  /// No description provided for @serviceNeighborhoodHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: المعاريف'**
  String get serviceNeighborhoodHint;

  /// No description provided for @saveService.
  ///
  /// In ar, this message translates to:
  /// **'إضافة الخدمة'**
  String get saveService;

  /// No description provided for @servicePhoneAlreadyListed.
  ///
  /// In ar, this message translates to:
  /// **'يوجد ملف مهني بنفس رقم الهاتف.'**
  String get servicePhoneAlreadyListed;

  /// No description provided for @servicePhonePausedListing.
  ///
  /// In ar, this message translates to:
  /// **'يوجد ملف مهني بنفس رقم الهاتف، لكن صاحبه أوقف نشاطه مؤقتًا.'**
  String get servicePhonePausedListing;

  /// No description provided for @openProfessionalProfile.
  ///
  /// In ar, this message translates to:
  /// **'الانتقال إلى الملف المهني'**
  String get openProfessionalProfile;

  /// No description provided for @updateService.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get updateService;

  /// No description provided for @savingService.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ إضافة الخدمة…'**
  String get savingService;

  /// No description provided for @updatingService.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ حفظ التعديلات…'**
  String get updatingService;

  /// No description provided for @completeServiceFields.
  ///
  /// In ar, this message translates to:
  /// **'أكمل معلومات الخدمة المطلوبة وأدخل رقم هاتف صالحًا.'**
  String get completeServiceFields;

  /// No description provided for @serviceCreated.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الخدمة بنجاح.'**
  String get serviceCreated;

  /// No description provided for @serviceUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الخدمة بنجاح.'**
  String get serviceUpdated;

  /// No description provided for @serviceUpdateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديث الخدمة. حاول مرة أخرى.'**
  String get serviceUpdateFailed;

  /// No description provided for @serviceCreateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت إضافة الخدمة. تحقق من المعلومات وحاول مجددًا.'**
  String get serviceCreateFailed;

  /// No description provided for @noServicesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خدمات مضافة بعد. كن أول من يضيف خدمة موثوقة لجيرانه.'**
  String get noServicesYet;

  /// No description provided for @recommendedServicesEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الخدمات الأكثر توصية من سكان إقامتك بعد مشاركة تجاربهم.'**
  String get recommendedServicesEmptyHint;

  /// No description provided for @topServicesEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الخدمات التي جُرّبت في الإقامات وحصلت على توصيات.'**
  String get topServicesEmptyHint;

  /// No description provided for @callFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر بدء الاتصال على هذا الجهاز.'**
  String get callFailed;

  /// No description provided for @nearby.
  ///
  /// In ar, this message translates to:
  /// **'قريب'**
  String get nearby;

  /// No description provided for @craftspeople.
  ///
  /// In ar, this message translates to:
  /// **'حرفيون'**
  String get craftspeople;

  /// No description provided for @restaurants.
  ///
  /// In ar, this message translates to:
  /// **'مطاعم'**
  String get restaurants;

  /// No description provided for @cafes.
  ///
  /// In ar, this message translates to:
  /// **'مقاهي'**
  String get cafes;

  /// No description provided for @pharmacies.
  ///
  /// In ar, this message translates to:
  /// **'صيدليات'**
  String get pharmacies;

  /// No description provided for @nearbyFacilities.
  ///
  /// In ar, this message translates to:
  /// **'مرافق'**
  String get nearbyFacilities;

  /// No description provided for @recommendedByNeighbors.
  ///
  /// In ar, this message translates to:
  /// **'موصى بها من جيرانك'**
  String get recommendedByNeighbors;

  /// No description provided for @topRatedCraftspeople.
  ///
  /// In ar, this message translates to:
  /// **'الحرفيون الأعلى توصية'**
  String get topRatedCraftspeople;

  /// No description provided for @exploreNearby.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف ما حولك'**
  String get exploreNearby;

  /// No description provided for @topRatedServices.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات الأعلى توصية'**
  String get topRatedServices;

  /// No description provided for @exploreOtherServices.
  ///
  /// In ar, this message translates to:
  /// **'استكشف خدمات أخرى'**
  String get exploreOtherServices;

  /// No description provided for @otherServicesEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا خدمات إضافية حال توافرها.'**
  String get otherServicesEmptyHint;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAll;

  /// No description provided for @recommended.
  ///
  /// In ar, this message translates to:
  /// **'موصى به'**
  String get recommended;

  /// No description provided for @recommendedFromResidence.
  ///
  /// In ar, this message translates to:
  /// **'موصى به من سكان إقامة الياسمين'**
  String get recommendedFromResidence;

  /// No description provided for @searchResults.
  ///
  /// In ar, this message translates to:
  /// **'نتائج البحث'**
  String get searchResults;

  /// No description provided for @noDirectoryResults.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد نتائج مطابقة. جرّب كلمة أو فئة أخرى.'**
  String get noDirectoryResults;

  /// No description provided for @localRecommendations.
  ///
  /// In ar, this message translates to:
  /// **'{count} توصية من جيرانك'**
  String localRecommendations(int count);

  /// No description provided for @directoryProfileNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على الملف.'**
  String get directoryProfileNotFound;

  /// No description provided for @recommendationScore.
  ///
  /// In ar, this message translates to:
  /// **'نقطة الثقة'**
  String get recommendationScore;

  /// No description provided for @recommendations.
  ///
  /// In ar, this message translates to:
  /// **'التوصيات'**
  String get recommendations;

  /// No description provided for @fromYourResidence.
  ///
  /// In ar, this message translates to:
  /// **'من إقامتك'**
  String get fromYourResidence;

  /// No description provided for @call.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get call;

  /// No description provided for @recommend.
  ///
  /// In ar, this message translates to:
  /// **'أوصي به'**
  String get recommend;

  /// No description provided for @workedInResidences.
  ///
  /// In ar, this message translates to:
  /// **'إقامات عمل فيها سابقاً'**
  String get workedInResidences;

  /// No description provided for @recentReviews.
  ///
  /// In ar, this message translates to:
  /// **'آراء حديثة'**
  String get recentReviews;

  /// No description provided for @noReviewsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد آراء مكتوبة بعد.'**
  String get noReviewsYet;

  /// No description provided for @cityProfileTrustNotice.
  ///
  /// In ar, this message translates to:
  /// **'هذا ملف موحّد على مستوى المدينة. نُبرز لك توصيات سكان إقامتك مع إبقاء الخبرات الموثّقة من الإقامات الأخرى.'**
  String get cityProfileTrustNotice;

  /// No description provided for @recommendEntry.
  ///
  /// In ar, this message translates to:
  /// **'أوصِ بـ {name}'**
  String recommendEntry(String name);

  /// No description provided for @recommendationPrompt.
  ///
  /// In ar, this message translates to:
  /// **'شارك تجربتك لمساعدة جيرانك على اتخاذ قرار موثوق.'**
  String get recommendationPrompt;

  /// No description provided for @recommendationHint.
  ///
  /// In ar, this message translates to:
  /// **'ماذا أعجبك في الخدمة؟'**
  String get recommendationHint;

  /// No description provided for @publishRecommendation.
  ///
  /// In ar, this message translates to:
  /// **'نشر التوصية'**
  String get publishRecommendation;

  /// No description provided for @recommendationPublished.
  ///
  /// In ar, this message translates to:
  /// **'شكراً، نُشرت توصيتك لجيرانك.'**
  String get recommendationPublished;

  /// No description provided for @recommendationPublishFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر نشر التوصية.'**
  String get recommendationPublishFailed;

  /// No description provided for @residencePageDescription.
  ///
  /// In ar, this message translates to:
  /// **'كل ما يتعلق بإدارة وشؤون الإقامة في مكان واحد.'**
  String get residencePageDescription;

  /// No description provided for @myAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get myAccount;

  /// No description provided for @residenceFinances.
  ///
  /// In ar, this message translates to:
  /// **'مالية الإقامة'**
  String get residenceFinances;

  /// No description provided for @residenceFinancesDescription.
  ///
  /// In ar, this message translates to:
  /// **'نظرة واضحة على مداخيل الإقامة ومصاريفها وكيفية استخدام الميزانية.'**
  String get residenceFinancesDescription;

  /// No description provided for @totalIncome.
  ///
  /// In ar, this message translates to:
  /// **'مداخيل السنة'**
  String get totalIncome;

  /// No description provided for @totalExpenses.
  ///
  /// In ar, this message translates to:
  /// **'مصاريف السنة'**
  String get totalExpenses;

  /// No description provided for @currentBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الحالي'**
  String get currentBalance;

  /// No description provided for @collectionRate.
  ///
  /// In ar, this message translates to:
  /// **'نسبة التحصيل'**
  String get collectionRate;

  /// No description provided for @expenseBreakdown.
  ///
  /// In ar, this message translates to:
  /// **'توزيع المصاريف'**
  String get expenseBreakdown;

  /// No description provided for @recentExpenses.
  ///
  /// In ar, this message translates to:
  /// **'أحدث المصاريف'**
  String get recentExpenses;

  /// No description provided for @viewAllTransactions.
  ///
  /// In ar, this message translates to:
  /// **'عرض جميع العمليات'**
  String get viewAllTransactions;

  /// No description provided for @financeTransactions.
  ///
  /// In ar, this message translates to:
  /// **'سجل العمليات المالية'**
  String get financeTransactions;

  /// No description provided for @financeTransactionsDescription.
  ///
  /// In ar, this message translates to:
  /// **'سجل مفصل لمداخيل الإقامة ومصاريفها خلال الفترة المختارة.'**
  String get financeTransactionsDescription;

  /// No description provided for @selectPeriod.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الفترة الزمنية'**
  String get selectPeriod;

  /// No description provided for @periodFromTo.
  ///
  /// In ar, this message translates to:
  /// **'من {start} إلى {end}'**
  String periodFromTo(String start, String end);

  /// No description provided for @income.
  ///
  /// In ar, this message translates to:
  /// **'مداخيل'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In ar, this message translates to:
  /// **'مصاريف'**
  String get expense;

  /// No description provided for @periodIncome.
  ///
  /// In ar, this message translates to:
  /// **'مداخيل الفترة'**
  String get periodIncome;

  /// No description provided for @periodExpenses.
  ///
  /// In ar, this message translates to:
  /// **'مصاريف الفترة'**
  String get periodExpenses;

  /// No description provided for @noTransactionsInPeriod.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عمليات خلال الفترة المختارة.'**
  String get noTransactionsInPeriod;

  /// No description provided for @viewFinanceDetails.
  ///
  /// In ar, this message translates to:
  /// **'عرض تفاصيل مالية الإقامة'**
  String get viewFinanceDetails;

  /// No description provided for @currency.
  ///
  /// In ar, this message translates to:
  /// **'د'**
  String get currency;

  /// No description provided for @supportingDocument.
  ///
  /// In ar, this message translates to:
  /// **'المرفق'**
  String get supportingDocument;

  /// No description provided for @noSupportingDocument.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وثيقة مرفقة'**
  String get noSupportingDocument;

  /// No description provided for @attachSupportingDocument.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق مستند (اختياري)'**
  String get attachSupportingDocument;

  /// No description provided for @attachmentHint.
  ///
  /// In ar, this message translates to:
  /// **'أرفق فاتورة أو إيصالًا أو أي مستند يدعم هذه المعاملة.'**
  String get attachmentHint;

  /// No description provided for @replaceAttachment.
  ///
  /// In ar, this message translates to:
  /// **'استبدال المرفق'**
  String get replaceAttachment;

  /// No description provided for @attachmentInvalid.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرفاق الملف. اختر PDF أو صورة بحجم لا يتجاوز 15 MB.'**
  String get attachmentInvalid;

  /// No description provided for @viewAttachment.
  ///
  /// In ar, this message translates to:
  /// **'عرض المرفق'**
  String get viewAttachment;

  /// No description provided for @expenseCategoryMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'الصيانة والإصلاحات'**
  String get expenseCategoryMaintenance;

  /// No description provided for @expenseCategoryUtilities.
  ///
  /// In ar, this message translates to:
  /// **'الماء والكهرباء'**
  String get expenseCategoryUtilities;

  /// No description provided for @expenseCategoryCleaning.
  ///
  /// In ar, this message translates to:
  /// **'النظافة'**
  String get expenseCategoryCleaning;

  /// No description provided for @expenseCategorySecurity.
  ///
  /// In ar, this message translates to:
  /// **'الحراسة'**
  String get expenseCategorySecurity;

  /// No description provided for @expenseCategoryCustom.
  ///
  /// In ar, this message translates to:
  /// **'مصروف مخصص'**
  String get expenseCategoryCustom;

  /// No description provided for @financeManagement.
  ///
  /// In ar, this message translates to:
  /// **'إدارة مالية الإقامة'**
  String get financeManagement;

  /// No description provided for @financeManagementDescription.
  ///
  /// In ar, this message translates to:
  /// **'سجّل المداخيل الأخرى والمصاريف، وراجع مداخيل الاشتراكات المضافة تلقائياً.'**
  String get financeManagementDescription;

  /// No description provided for @manageFinanceDescription.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل مداخيل الإقامة ومصاريفها وتتبع رصيدها.'**
  String get manageFinanceDescription;

  /// No description provided for @addFinancialTransaction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عملية'**
  String get addFinancialTransaction;

  /// No description provided for @addIncome.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مدخول آخر'**
  String get addIncome;

  /// No description provided for @addExpense.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مصروف'**
  String get addExpense;

  /// No description provided for @transactionType.
  ///
  /// In ar, this message translates to:
  /// **'نوع العملية'**
  String get transactionType;

  /// No description provided for @transactionName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العملية'**
  String get transactionName;

  /// No description provided for @transactionAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get transactionAmount;

  /// No description provided for @transactionDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ العملية'**
  String get transactionDate;

  /// No description provided for @transactionNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة اختيارية'**
  String get transactionNote;

  /// No description provided for @expenseCategory.
  ///
  /// In ar, this message translates to:
  /// **'نوع المصروف'**
  String get expenseCategory;

  /// No description provided for @saveTransaction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ العملية'**
  String get saveTransaction;

  /// No description provided for @financeTransactionSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل العملية المالية.'**
  String get financeTransactionSaved;

  /// No description provided for @financeTransactionUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث العملية المالية.'**
  String get financeTransactionUpdated;

  /// No description provided for @financeTransactionDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف العملية المالية.'**
  String get financeTransactionDeleted;

  /// No description provided for @financeInvalidData.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسماً ومبلغاً صحيحاً واختر نوع المصروف عند الحاجة.'**
  String get financeInvalidData;

  /// No description provided for @financeLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بيانات مالية الإقامة. حاول مجدداً.'**
  String get financeLoadError;

  /// No description provided for @noFinancialTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عمليات مالية مسجلة.'**
  String get noFinancialTransactions;

  /// No description provided for @noExpensesRecorded.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مصاريف مسجلة خلال هذه السنة.'**
  String get noExpensesRecorded;

  /// No description provided for @manualTransaction.
  ///
  /// In ar, this message translates to:
  /// **'عملية يدوية'**
  String get manualTransaction;

  /// No description provided for @duesIncome.
  ///
  /// In ar, this message translates to:
  /// **'مدخول اشتراك'**
  String get duesIncome;

  /// No description provided for @duesIncomeForApartment.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك الشقة {apartment} عن {period}'**
  String duesIncomeForApartment(String apartment, String period);

  /// No description provided for @duesIncomeForApartmentRange.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك الشقة {apartment} عن {start} إلى {end}'**
  String duesIncomeForApartmentRange(
    String apartment,
    String start,
    String end,
  );

  /// No description provided for @editFinancialTransaction.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العملية المالية'**
  String get editFinancialTransaction;

  /// No description provided for @deleteFinancialTransaction.
  ///
  /// In ar, this message translates to:
  /// **'حذف العملية المالية'**
  String get deleteFinancialTransaction;

  /// No description provided for @confirmDeleteFinancialTransaction.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف عملية «{name}»؟ لا يمكن التراجع عن ذلك.'**
  String confirmDeleteFinancialTransaction(String name);

  /// No description provided for @financeTrackingNotice.
  ///
  /// In ar, this message translates to:
  /// **'دارجار يتتبع الأموال فقط ولا يستلمها أو يعالج أي دفعات.'**
  String get financeTrackingNotice;

  /// No description provided for @financeAutomaticDuesNotice.
  ///
  /// In ar, this message translates to:
  /// **'تُضاف أداءات الاشتراكات تلقائياً من إدارة الاشتراكات ولا يمكن تعديلها هنا.'**
  String get financeAutomaticDuesNotice;

  /// No description provided for @openingBalanceMissingTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم إدخال الرصيد الافتتاحي'**
  String get openingBalanceMissingTitle;

  /// No description provided for @openingBalanceMissingDescription.
  ///
  /// In ar, this message translates to:
  /// **'أدخل المبلغ الموجود لدى الإقامة عند بدء اعتماد دارجار حتى يكون الرصيد الحالي دقيقاً.'**
  String get openingBalanceMissingDescription;

  /// No description provided for @enterOpeningBalance.
  ///
  /// In ar, this message translates to:
  /// **'إدخال الرصيد الافتتاحي'**
  String get enterOpeningBalance;

  /// No description provided for @openingBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get openingBalance;

  /// No description provided for @openingBalanceDescription.
  ///
  /// In ar, this message translates to:
  /// **'هذه تسوية افتتاحية تُضاف إلى الرصيد الحالي ولا تُحتسب ضمن المداخيل.'**
  String get openingBalanceDescription;

  /// No description provided for @openingBalanceAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ الموجود'**
  String get openingBalanceAmount;

  /// No description provided for @openingBalanceDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الرصيد'**
  String get openingBalanceDate;

  /// No description provided for @openingBalanceZeroHint.
  ///
  /// In ar, this message translates to:
  /// **'يمكن إدخال صفر إذا لم يكن لدى الإقامة رصيد سابق.'**
  String get openingBalanceZeroHint;

  /// No description provided for @saveOpeningBalance.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الرصيد الافتتاحي'**
  String get saveOpeningBalance;

  /// No description provided for @openingBalanceSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الرصيد الافتتاحي.'**
  String get openingBalanceSaved;

  /// No description provided for @deleteOpeningBalance.
  ///
  /// In ar, this message translates to:
  /// **'حذف الرصيد الافتتاحي'**
  String get deleteOpeningBalance;

  /// No description provided for @confirmDeleteOpeningBalance.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف الرصيد الافتتاحي؟ سيُعاد احتساب الرصيد الحالي، ولا يمكن التراجع عن ذلك.'**
  String get confirmDeleteOpeningBalance;

  /// No description provided for @openingBalanceDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الرصيد الافتتاحي.'**
  String get openingBalanceDeleted;

  /// No description provided for @openingSettlement.
  ///
  /// In ar, this message translates to:
  /// **'تسوية افتتاحية'**
  String get openingSettlement;

  /// No description provided for @duesStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة الواجبات'**
  String get duesStatus;

  /// No description provided for @duesDescription.
  ///
  /// In ar, this message translates to:
  /// **'راجع السجلات المحدثة يدوياً.'**
  String get duesDescription;

  /// No description provided for @managementInformation.
  ///
  /// In ar, this message translates to:
  /// **'معلومات الإدارة'**
  String get managementInformation;

  /// No description provided for @managementPresidentVacantTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تعيين رئيس لهذه الإقامة بعد'**
  String get managementPresidentVacantTitle;

  /// No description provided for @managementSettingsDescription.
  ///
  /// In ar, this message translates to:
  /// **'بيانات رئيس الإقامة والحساب البنكي.'**
  String get managementSettingsDescription;

  /// No description provided for @managementDescription.
  ///
  /// In ar, this message translates to:
  /// **'بيانات التواصل والتحويل البنكي.'**
  String get managementDescription;

  /// No description provided for @documents.
  ///
  /// In ar, this message translates to:
  /// **'الوثائق'**
  String get documents;

  /// No description provided for @documentsDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوثائق الإدارية الخاصة بالإقامة.'**
  String get documentsDescription;

  /// No description provided for @documentsPageDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوثائق الإدارية الخاصة بالإقامة.'**
  String get documentsPageDescription;

  /// No description provided for @administrativeDocuments.
  ///
  /// In ar, this message translates to:
  /// **'الوثائق الإدارية'**
  String get administrativeDocuments;

  /// No description provided for @administrativeDocumentsDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوثائق الرسمية التي ترفعها إدارة الإقامة.'**
  String get administrativeDocumentsDescription;

  /// No description provided for @viewAllDocuments.
  ///
  /// In ar, this message translates to:
  /// **'عرض كل الوثائق'**
  String get viewAllDocuments;

  /// No description provided for @noDocuments.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة أي وثيقة إلى الإقامة بعد.'**
  String get noDocuments;

  /// No description provided for @documentsLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الوثائق. حاول مجدداً.'**
  String get documentsLoadError;

  /// No description provided for @pdfDocument.
  ///
  /// In ar, this message translates to:
  /// **'PDF'**
  String get pdfDocument;

  /// No description provided for @imageDocument.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get imageDocument;

  /// No description provided for @documentOpenError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح هذه الوثيقة.'**
  String get documentOpenError;

  /// No description provided for @downloadDocument.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل الوثيقة'**
  String get downloadDocument;

  /// No description provided for @documentDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'تم تنزيل الوثيقة.'**
  String get documentDownloaded;

  /// No description provided for @documentDownloadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تنزيل الوثيقة. حاول مجدداً.'**
  String get documentDownloadError;

  /// No description provided for @documentsManagement.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الوثائق'**
  String get documentsManagement;

  /// No description provided for @documentsManagementDescription.
  ///
  /// In ar, this message translates to:
  /// **'رفع الوثائق الرسمية وتعديل عناوينها أو حذفها.'**
  String get documentsManagementDescription;

  /// No description provided for @documentsUploadNotice.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الوثائق لجميع السكان النشطين في هذه الإقامة. الأنواع المقبولة هي PDF وJPEG وPNG وWebP بحجم أقصى 15 MB.'**
  String get documentsUploadNotice;

  /// No description provided for @documentsPermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'لا تملك صلاحية إدارة وثائق هذه الإقامة.'**
  String get documentsPermissionDenied;

  /// No description provided for @uploadDocument.
  ///
  /// In ar, this message translates to:
  /// **'رفع وثيقة'**
  String get uploadDocument;

  /// No description provided for @documentUploading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ رفع الوثيقة…'**
  String get documentUploading;

  /// No description provided for @documentUploadInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ رفع «{title}»'**
  String documentUploadInProgress(String title);

  /// No description provided for @documentUploadProgress.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل {percentage}% من الرفع'**
  String documentUploadProgress(int percentage);

  /// No description provided for @documentTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الوثيقة'**
  String get documentTitle;

  /// No description provided for @selectDocumentFile.
  ///
  /// In ar, this message translates to:
  /// **'اختيار صورة أو ملف PDF'**
  String get selectDocumentFile;

  /// No description provided for @documentFormRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عنوان الوثيقة واختر ملفاً.'**
  String get documentFormRequired;

  /// No description provided for @documentTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'يجب ألا يتجاوز حجم الوثيقة 15 MB.'**
  String get documentTooLarge;

  /// No description provided for @documentUnsupportedType.
  ///
  /// In ar, this message translates to:
  /// **'النوع غير مدعوم. اختر PDF أو JPEG أو PNG أو WebP.'**
  String get documentUnsupportedType;

  /// No description provided for @documentUploaded.
  ///
  /// In ar, this message translates to:
  /// **'تم رفع الوثيقة بنجاح.'**
  String get documentUploaded;

  /// No description provided for @documentUploadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر رفع الوثيقة. حاول مجدداً.'**
  String get documentUploadError;

  /// No description provided for @editDocument.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الوثيقة'**
  String get editDocument;

  /// No description provided for @documentUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث عنوان الوثيقة.'**
  String get documentUpdated;

  /// No description provided for @documentUpdateError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحديث الوثيقة.'**
  String get documentUpdateError;

  /// No description provided for @deleteDocument.
  ///
  /// In ar, this message translates to:
  /// **'حذف الوثيقة'**
  String get deleteDocument;

  /// No description provided for @confirmDeleteDocument.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف وثيقة «{title}»؟ لا يمكن التراجع عن ذلك.'**
  String confirmDeleteDocument(String title);

  /// No description provided for @documentDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الوثيقة.'**
  String get documentDeleted;

  /// No description provided for @documentDeleteError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الوثيقة.'**
  String get documentDeleteError;

  /// No description provided for @duesPageDescription.
  ///
  /// In ar, this message translates to:
  /// **'عرض مبسط لحالة واجبات السكن المسجلة من الإدارة.'**
  String get duesPageDescription;

  /// No description provided for @manualDuesNotice.
  ///
  /// In ar, this message translates to:
  /// **'دارجار لا يستلم الأموال. يتم الأداء خارج التطبيق وتحدّث الإدارة الحالة يدوياً.'**
  String get manualDuesNotice;

  /// No description provided for @duesManagement.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الاشتراكات'**
  String get duesManagement;

  /// No description provided for @duesManagementDescription.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ واجبات الشهر تلقائياً لكل شقة وسجّل الأداءات اليدوية.'**
  String get duesManagementDescription;

  /// No description provided for @duesCurrentMonth.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكات الشهر الحالي'**
  String get duesCurrentMonth;

  /// No description provided for @duesGeneratedNotice.
  ///
  /// In ar, this message translates to:
  /// **'تُنشأ الأشهر الناقصة تلقائياً حسب قيمة الاشتراك الحالية، وتُحفظ الأشهر المدفوعة مسبقاً بالقيمة نفسها.'**
  String get duesGeneratedNotice;

  /// No description provided for @duesApartmentsSummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص اشتراكات الشقق'**
  String get duesApartmentsSummary;

  /// No description provided for @duesOutstandingPeriods.
  ///
  /// In ar, this message translates to:
  /// **'الأشهر غير المؤداة: {count}'**
  String duesOutstandingPeriods(int count);

  /// No description provided for @duesShareReminderAction.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة إشعار'**
  String get duesShareReminderAction;

  /// No description provided for @duesShareReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة إشعار التأخر'**
  String get duesShareReminderTitle;

  /// No description provided for @duesShareReminderDescription.
  ///
  /// In ar, this message translates to:
  /// **'راجع الإشعار الإداري وعدّله قبل مشاركته عبر واتساب.'**
  String get duesShareReminderDescription;

  /// No description provided for @duesShareReminderMessageLabel.
  ///
  /// In ar, this message translates to:
  /// **'نص الإشعار'**
  String get duesShareReminderMessageLabel;

  /// No description provided for @duesShareReminderPeriodsSeparator.
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get duesShareReminderPeriodsSeparator;

  /// No description provided for @duesShareReminderMessage.
  ///
  /// In ar, this message translates to:
  /// **'🏢 *{residence}*\n*إشعار بتأخر أداء واجب الإقامة*\n────────────\n\n*الشقة:* {apartment}\n*الفترة المعنية:* {periods}\n*المبلغ المتبقي:* {amount} {currency}\n*تاريخ الإشعار:* {noticeDate}\n\nنحيطكم علمًا بأن واجب الإقامة الموضح أعلاه لا يزال مسجلًا لدينا كغير مؤدى. يرجى التواصل مع إدارة الإقامة لتسوية الوضعية، أو إشعارها إذا كان الأداء قد تم بالفعل.\n\nمع خالص التحية،\n*إدارة {residence}*\n\n_رسالة إدارية تم إعدادها عبر تطبيق Darjar._'**
  String duesShareReminderMessage(
    String residence,
    String apartment,
    String periods,
    String amount,
    String currency,
    String noticeDate,
  );

  /// No description provided for @duesAllPeriodsPaid.
  ///
  /// In ar, this message translates to:
  /// **'جميع الأشهر مؤداة'**
  String get duesAllPeriodsPaid;

  /// No description provided for @duesPeriodDetailsFor.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل اشتراكات الشقة رقم {number}'**
  String duesPeriodDetailsFor(String number);

  /// No description provided for @duesSelectApartment.
  ///
  /// In ar, this message translates to:
  /// **'اختر الشقة'**
  String get duesSelectApartment;

  /// No description provided for @duesSelectApartmentError.
  ///
  /// In ar, this message translates to:
  /// **'اختر الشقة أولاً.'**
  String get duesSelectApartmentError;

  /// No description provided for @duesPaymentDistribution.
  ///
  /// In ar, this message translates to:
  /// **'سيُوزع المبلغ تلقائياً على أقدم الأشهر غير المؤداة أولاً.'**
  String get duesPaymentDistribution;

  /// No description provided for @duesAdvancePaymentHint.
  ///
  /// In ar, this message translates to:
  /// **'بعد أداء جميع المستحقات، يمكن دفع أشهر لاحقة كاملة بقيمة {amount} د للشهر.'**
  String duesAdvancePaymentHint(String amount);

  /// No description provided for @duesNoApartment.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم ربط حسابك بشقة بعد. تواصل مع إدارة الإقامة.'**
  String get duesNoApartment;

  /// No description provided for @duesNoApartmentForManager.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم ربط حسابك بشقة بعد. قم بتعيين شقتك في صفحة الإدارة.'**
  String get duesNoApartmentForManager;

  /// No description provided for @duesNoRecords.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد اشتراكات مسجلة لهذه الشقة بعد.'**
  String get duesNoRecords;

  /// No description provided for @duesNoApartments.
  ///
  /// In ar, this message translates to:
  /// **'أضف الشقق أولاً حتى يتم إنشاء اشتراكات الشهر.'**
  String get duesNoApartments;

  /// No description provided for @duesApartment.
  ///
  /// In ar, this message translates to:
  /// **'الشقة رقم {number}'**
  String duesApartment(String number);

  /// No description provided for @duesPeriod.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك {period}'**
  String duesPeriod(String period);

  /// No description provided for @duesExpected.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المنتظر'**
  String get duesExpected;

  /// No description provided for @duesCollected.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المحصل'**
  String get duesCollected;

  /// No description provided for @duesRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المتبقي'**
  String get duesRemaining;

  /// No description provided for @duesDebitBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد المدين'**
  String get duesDebitBalance;

  /// No description provided for @duesCreditBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الدائن'**
  String get duesCreditBalance;

  /// No description provided for @duesPrepaidMonths.
  ///
  /// In ar, this message translates to:
  /// **'أشهر مؤداة مسبقاً'**
  String get duesPrepaidMonths;

  /// No description provided for @duesAmountDue.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستحق'**
  String get duesAmountDue;

  /// No description provided for @duesAmountPaid.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المؤدى'**
  String get duesAmountPaid;

  /// No description provided for @duesPaymentHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل الأداءات'**
  String get duesPaymentHistory;

  /// No description provided for @showMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get showMore;

  /// No description provided for @duesNoPayments.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تسجيل أي أداء بعد.'**
  String get duesNoPayments;

  /// No description provided for @duesStatusUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'غير مؤدى'**
  String get duesStatusUnpaid;

  /// No description provided for @duesStatusPartial.
  ///
  /// In ar, this message translates to:
  /// **'مؤدى جزئياً'**
  String get duesStatusPartial;

  /// No description provided for @duesStatusPaid.
  ///
  /// In ar, this message translates to:
  /// **'مؤدى'**
  String get duesStatusPaid;

  /// No description provided for @duesRecordPayment.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل أداء'**
  String get duesRecordPayment;

  /// No description provided for @duesRecordPaymentFor.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل أداء للشقة رقم {number}'**
  String duesRecordPaymentFor(String number);

  /// No description provided for @duesPaymentAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المؤدى'**
  String get duesPaymentAmount;

  /// No description provided for @duesPaymentDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الأداء'**
  String get duesPaymentDate;

  /// No description provided for @duesPaymentNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة اختيارية'**
  String get duesPaymentNote;

  /// No description provided for @duesSavePayment.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الأداء'**
  String get duesSavePayment;

  /// No description provided for @duesPaymentSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الأداء بنجاح.'**
  String get duesPaymentSaved;

  /// No description provided for @duesShareReceipt.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الوصل'**
  String get duesShareReceipt;

  /// No description provided for @duesDeletePayment.
  ///
  /// In ar, this message translates to:
  /// **'حذف الأداء'**
  String get duesDeletePayment;

  /// No description provided for @duesConfirmDeletePayment.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف أداء الشقة رقم {number} بقيمة {amount} د؟ سيُعاد احتساب سجل الاشتراكات ولا يمكن التراجع عن ذلك.'**
  String duesConfirmDeletePayment(String number, String amount);

  /// No description provided for @duesPaymentDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الأداء وإعادة احتساب الاشتراكات.'**
  String get duesPaymentDeleted;

  /// No description provided for @duesPaymentDeleteError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الأداء. حاول مجدداً.'**
  String get duesPaymentDeleteError;

  /// No description provided for @duesInvalidPayment.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً صحيحاً. يجب أن يساوي الجزء المدفوع مسبقاً قيمة شهر كامل أو عدة أشهر.'**
  String get duesInvalidPayment;

  /// No description provided for @duesLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بيانات الاشتراكات. حاول مجدداً.'**
  String get duesLoadError;

  /// No description provided for @duesRecordedOn.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل بتاريخ {date}'**
  String duesRecordedOn(String date);

  /// No description provided for @managementPageDescription.
  ///
  /// In ar, this message translates to:
  /// **'معلومات إدارة الإقامة وطرق التواصل المتاحة.'**
  String get managementPageDescription;

  /// No description provided for @residenceBuildingCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد العمارات'**
  String get residenceBuildingCount;

  /// No description provided for @residenceApartmentCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الشقق'**
  String get residenceApartmentCount;

  /// No description provided for @residenceConstructionYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة البناء'**
  String get residenceConstructionYear;

  /// No description provided for @residenceResidents.
  ///
  /// In ar, this message translates to:
  /// **'سكان الإقامة'**
  String get residenceResidents;

  /// No description provided for @residenceResidentsDescription.
  ///
  /// In ar, this message translates to:
  /// **'تعرّف على جيرانك وبيانات السكن داخل الإقامة.'**
  String get residenceResidentsDescription;

  /// No description provided for @residenceDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الإقامة'**
  String get residenceDelete;

  /// No description provided for @residenceDeleteDescription.
  ///
  /// In ar, this message translates to:
  /// **'حذف بيانات الإقامة وإبطال الدعوات'**
  String get residenceDeleteDescription;

  /// No description provided for @residenceDeleteConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف هذه الإقامة نهائيًا؟ ستُحذف جميع بياناتها وتُبطل الدعوات المرسلة.'**
  String get residenceDeleteConfirmation;

  /// No description provided for @residenceDeleting.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ حذف الإقامة…'**
  String get residenceDeleting;

  /// No description provided for @residenceDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الإقامة.'**
  String get residenceDeleted;

  /// No description provided for @residenceDeleteBlocked.
  ///
  /// In ar, this message translates to:
  /// **'انضم ساكن آخر إلى الإقامة، لذلك لم يعد حذفها ممكنًا.'**
  String get residenceDeleteBlocked;

  /// No description provided for @residenceDeleteError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إكمال حذف الإقامة. حاول مرة أخرى.'**
  String get residenceDeleteError;

  /// No description provided for @residenceLeave.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة الإقامة'**
  String get residenceLeave;

  /// No description provided for @residenceLeaving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ مغادرة الإقامة…'**
  String get residenceLeaving;

  /// No description provided for @residenceLeaveConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من رغبتك في مغادرة هذه الإقامة؟ ستفقد إمكانية الوصول إلى محتواها ومعلوماتها، مع الاحتفاظ بجميع بيانات الشقة وسجل مدفوعاتها.'**
  String get residenceLeaveConfirmation;

  /// No description provided for @residenceLeaveBlockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك مغادرة الإقامة'**
  String get residenceLeaveBlockedTitle;

  /// No description provided for @residenceLeaveBlockedMessage.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك مغادرة الإقامة ما دمت تمتلك صلاحيات إدارية. يرجى التنازل عن صلاحياتك الإدارية أولًا لتتمكن من المغادرة.'**
  String get residenceLeaveBlockedMessage;

  /// No description provided for @residenceLeaveBlockedAcknowledge.
  ///
  /// In ar, this message translates to:
  /// **'موافق'**
  String get residenceLeaveBlockedAcknowledge;

  /// No description provided for @residenceLeaveError.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت مغادرة الإقامة. حاول مجددًا.'**
  String get residenceLeaveError;

  /// No description provided for @residenceNoResidents.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سكان مسجلون في هذه الإقامة بعد.'**
  String get residenceNoResidents;

  /// No description provided for @residenceResidentsLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل قائمة سكان الإقامة. حاول مجدداً.'**
  String get residenceResidentsLoadError;

  /// No description provided for @residentApartment.
  ///
  /// In ar, this message translates to:
  /// **'الشقة {number}'**
  String residentApartment(String number);

  /// No description provided for @managementCompany.
  ///
  /// In ar, this message translates to:
  /// **'جهة الإدارة'**
  String get managementCompany;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف'**
  String get phone;

  /// No description provided for @officeHours.
  ///
  /// In ar, this message translates to:
  /// **'ساعات العمل'**
  String get officeHours;

  /// No description provided for @bankInformation.
  ///
  /// In ar, this message translates to:
  /// **'معلومات التحويل البنكي'**
  String get bankInformation;

  /// No description provided for @bank.
  ///
  /// In ar, this message translates to:
  /// **'البنك'**
  String get bank;

  /// No description provided for @bankName.
  ///
  /// In ar, this message translates to:
  /// **'اسم البنك'**
  String get bankName;

  /// No description provided for @bankAccount.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحساب'**
  String get bankAccount;

  /// No description provided for @managementBankLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر جلب المعلومات البنكية للإقامة.'**
  String get managementBankLoadFailed;

  /// No description provided for @managementBankAccountMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم يُضف رقم الحساب البنكي لهذه الإقامة بعد.'**
  String get managementBankAccountMissing;

  /// No description provided for @managementBankCopyAccount.
  ///
  /// In ar, this message translates to:
  /// **'نسخ رقم الحساب'**
  String get managementBankCopyAccount;

  /// No description provided for @managementBankAccountCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رقم الحساب البنكي'**
  String get managementBankAccountCopied;

  /// No description provided for @managementBankCopyFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر نسخ رقم الحساب البنكي.'**
  String get managementBankCopyFailed;

  /// No description provided for @externalTransferNotice.
  ///
  /// In ar, this message translates to:
  /// **'يتم التحويل خارج دارجار. لا يعالج التطبيق أي دفعات.'**
  String get externalTransferNotice;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get profile;

  /// No description provided for @profileResidences.
  ///
  /// In ar, this message translates to:
  /// **'الإقامات'**
  String get profileResidences;

  /// No description provided for @profileNoResidences.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إقامات مرتبطة بهذا الحساب.'**
  String get profileNoResidences;

  /// No description provided for @profileApartmentNumber.
  ///
  /// In ar, this message translates to:
  /// **'الشقة رقم {number}'**
  String profileApartmentNumber(String number);

  /// No description provided for @profileApartmentNotAssigned.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدّد الشقة بعد'**
  String get profileApartmentNotAssigned;

  /// No description provided for @profileNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم والنسب.'**
  String get profileNameRequired;

  /// No description provided for @profileSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ معلومات الحساب.'**
  String get profileSaved;

  /// No description provided for @profileSaving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ…'**
  String get profileSaving;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @signOutConfirmationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get signOutConfirmationTitle;

  /// No description provided for @signOutConfirmationDescription.
  ///
  /// In ar, this message translates to:
  /// **'ستحتاج إلى تسجيل الدخول مجدداً للوصول إلى حسابك وإقاماتك.'**
  String get signOutConfirmationDescription;

  /// No description provided for @signingOut.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تسجيل الخروج…'**
  String get signingOut;

  /// No description provided for @signOutFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الخروج. حاول مجدداً.'**
  String get signOutFailed;

  /// No description provided for @resetResidence.
  ///
  /// In ar, this message translates to:
  /// **'إعادة ضبط الإقامة'**
  String get resetResidence;

  /// No description provided for @resetResidenceDescription.
  ///
  /// In ar, this message translates to:
  /// **'إرجاع الإقامة إلى حالتها الأولى'**
  String get resetResidenceDescription;

  /// No description provided for @resetResidenceConfirmationTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة ضبط الإقامة؟'**
  String get resetResidenceConfirmationTitle;

  /// No description provided for @resetResidenceConfirmationDescription.
  ///
  /// In ar, this message translates to:
  /// **'سيُزال السكان والشقق والاشتراكات والعمليات والوثائق، وستؤرشف جميع المنشورات. لا يمكن التراجع عن هذا الإجراء.'**
  String get resetResidenceConfirmationDescription;

  /// No description provided for @resetResidenceSendCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال رمز التأكيد'**
  String get resetResidenceSendCode;

  /// No description provided for @resetResidenceCodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد رقم الهاتف'**
  String get resetResidenceCodeTitle;

  /// No description provided for @resetResidenceCodeDescription.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمزاً عبر SMS إلى رقمك. أدخله لتأكيد إعادة ضبط الإقامة.'**
  String get resetResidenceCodeDescription;

  /// No description provided for @resetResidenceCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'رمز التأكيد'**
  String get resetResidenceCodeHint;

  /// No description provided for @resetResidenceConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد وإعادة الضبط'**
  String get resetResidenceConfirm;

  /// No description provided for @resetResidenceSendingCode.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ إرسال الرمز…'**
  String get resetResidenceSendingCode;

  /// No description provided for @resetResidenceInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ إعادة ضبط الإقامة…'**
  String get resetResidenceInProgress;

  /// No description provided for @resetResidenceSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت إعادة الإقامة إلى حالتها الأولى.'**
  String get resetResidenceSuccess;

  /// No description provided for @resetResidenceFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت إعادة ضبط الإقامة. حاول مجدداً.'**
  String get resetResidenceFailed;

  /// No description provided for @resetResidenceInvalidCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز التأكيد غير صحيح.'**
  String get resetResidenceInvalidCode;

  /// No description provided for @privacyPolicy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyPolicy;

  /// No description provided for @aboutApp.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get aboutApp;

  /// No description provided for @aboutAppInstagram.
  ///
  /// In ar, this message translates to:
  /// **'إنستغرام'**
  String get aboutAppInstagram;

  /// No description provided for @aboutAppDescription.
  ///
  /// In ar, this message translates to:
  /// **'منصة رقمية تساعد سكان الإقامة على التواصل ومتابعة شؤون إقامتهم.'**
  String get aboutAppDescription;

  /// No description provided for @appVersion.
  ///
  /// In ar, this message translates to:
  /// **'النسخة'**
  String get appVersion;

  /// No description provided for @appRevision.
  ///
  /// In ar, this message translates to:
  /// **'التصحيح'**
  String get appRevision;

  /// No description provided for @appPublisher.
  ///
  /// In ar, this message translates to:
  /// **'الناشر'**
  String get appPublisher;

  /// No description provided for @appCopyright.
  ///
  /// In ar, this message translates to:
  /// **'جميع الحقوق محفوظة © 2026 ⁦Raqmain®⁩'**
  String get appCopyright;

  /// No description provided for @notAvailable.
  ///
  /// In ar, this message translates to:
  /// **'غير متاح'**
  String get notAvailable;

  /// No description provided for @privacyPolicyIntroduction.
  ///
  /// In ar, this message translates to:
  /// **'تحترم Raqmain خصوصيتك. توضّح هذه السياسة كيف يجمع تطبيق دارجار بياناتك ويستخدمها ويحميها عند استعمال خدماته.'**
  String get privacyPolicyIntroduction;

  /// No description provided for @privacyPolicyLastUpdated.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث: 9 غشت 2026'**
  String get privacyPolicyLastUpdated;

  /// No description provided for @privacyPolicyDataTitle.
  ///
  /// In ar, this message translates to:
  /// **'البيانات التي نجمعها'**
  String get privacyPolicyDataTitle;

  /// No description provided for @privacyPolicyDataBody.
  ///
  /// In ar, this message translates to:
  /// **'قد نجمع معلومات الحساب مثل الاسم ورقم الهاتف وصورة الملف الشخصي، ومعلومات الإقامة والشقة والعضوية، والمحتوى الذي تضيفه مثل المنشورات والوثائق والمعاملات المسجلة يدويًا، إضافة إلى بيانات تقنية ضرورية لتشغيل التطبيق وتشخيص الأعطال وإرسال الإشعارات. لا يحتفظ دارجار بأموالك ولا يعالج الدفعات.'**
  String get privacyPolicyDataBody;

  /// No description provided for @privacyPolicyUseTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف نستخدم البيانات'**
  String get privacyPolicyUseTitle;

  /// No description provided for @privacyPolicyUseBody.
  ///
  /// In ar, this message translates to:
  /// **'نستخدم البيانات لإنشاء حسابك والتحقق منه، وربطك بإقامتك، وإتاحة خصائص التواصل والإدارة، وعرض المعلومات المسموح بها لأعضاء الإقامة، وإرسال التنبيهات، وحماية الخدمة ومنع إساءة الاستخدام، وتحسين الأداء وتجربة المستخدم.'**
  String get privacyPolicyUseBody;

  /// No description provided for @privacyPolicySharingTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة البيانات'**
  String get privacyPolicySharingTitle;

  /// No description provided for @privacyPolicySharingBody.
  ///
  /// In ar, this message translates to:
  /// **'تُشارك معلومات الإقامة فقط مع الأعضاء المخولين وفق دور كل مستخدم. وقد نستعين بمزودي خدمات موثوقين للاستضافة والمصادقة والتخزين والإشعارات والرسائل، بالقدر اللازم لتقديم الخدمة. لا نبيع بياناتك الشخصية ولا نشاركها لأغراض إعلانية، وقد نفصح عنها إذا أوجب القانون ذلك أو لحماية الحقوق والسلامة.'**
  String get privacyPolicySharingBody;

  /// No description provided for @privacyPolicyRetentionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاحتفاظ بالبيانات'**
  String get privacyPolicyRetentionTitle;

  /// No description provided for @privacyPolicyRetentionBody.
  ///
  /// In ar, this message translates to:
  /// **'نحتفظ بالبيانات ما دام حسابك أو عضويتك فعالين، أو للمدة اللازمة لتقديم الخدمة والوفاء بالالتزامات القانونية وحل النزاعات. قد تبقى نسخ احتياطية لمدة محدودة قبل حذفها بصورة آمنة.'**
  String get privacyPolicyRetentionBody;

  /// No description provided for @privacyPolicySecurityTitle.
  ///
  /// In ar, this message translates to:
  /// **'أمن البيانات'**
  String get privacyPolicySecurityTitle;

  /// No description provided for @privacyPolicySecurityBody.
  ///
  /// In ar, this message translates to:
  /// **'نطبّق إجراءات تقنية وتنظيمية معقولة لحماية البيانات من الوصول أو التغيير أو الفقد غير المصرح به. ومع ذلك، لا توجد وسيلة نقل أو تخزين إلكترونية تضمن أمانًا مطلقًا، لذلك ننصحك بحماية جهازك ورمز التحقق الخاص بك.'**
  String get privacyPolicySecurityBody;

  /// No description provided for @privacyPolicyRightsTitle.
  ///
  /// In ar, this message translates to:
  /// **'حقوقك واختياراتك'**
  String get privacyPolicyRightsTitle;

  /// No description provided for @privacyPolicyRightsBody.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك مراجعة بيانات حسابك وتصحيحها، وطلب الوصول إلى بياناتك أو حذفها أو تقييد استخدامها أو الاعتراض عليه حيث يسمح القانون. يمكنك كذلك تعطيل الإشعارات من إعدادات جهازك. قد نطلب التحقق من هويتك قبل تنفيذ الطلب.'**
  String get privacyPolicyRightsBody;

  /// No description provided for @privacyPolicyChildrenTitle.
  ///
  /// In ar, this message translates to:
  /// **'خصوصية الأطفال'**
  String get privacyPolicyChildrenTitle;

  /// No description provided for @privacyPolicyChildrenBody.
  ///
  /// In ar, this message translates to:
  /// **'دارجار غير موجّه للأطفال دون السن القانونية لاستعمال الخدمات الرقمية بصورة مستقلة، ولا نجمع بياناتهم عن قصد دون أساس قانوني أو موافقة ولي الأمر عند وجوبها. إذا اعتقدت أن طفلًا زوّدنا ببياناته على نحو غير مناسب، فتواصل معنا.'**
  String get privacyPolicyChildrenBody;

  /// No description provided for @privacyPolicyChangesTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغييرات هذه السياسة'**
  String get privacyPolicyChangesTitle;

  /// No description provided for @privacyPolicyChangesBody.
  ///
  /// In ar, this message translates to:
  /// **'قد نحدّث هذه السياسة عند تطوير الخدمة أو تغيّر المتطلبات القانونية. سنعرض النسخة المحدّثة وتاريخ سريانها داخل التطبيق، وسنبلغك بالتغييرات الجوهرية عند الحاجة.'**
  String get privacyPolicyChangesBody;

  /// No description provided for @privacyPolicyContactTitle.
  ///
  /// In ar, this message translates to:
  /// **'التواصل معنا'**
  String get privacyPolicyContactTitle;

  /// No description provided for @privacyPolicyContactBody.
  ///
  /// In ar, this message translates to:
  /// **'للاستفسار عن الخصوصية أو ممارسة حقوقك، تواصل مع Raqmain عبر support@raqmain.ma. سنراجع طلبك ونرد عليه خلال مدة معقولة ووفق القانون المطبق.'**
  String get privacyPolicyContactBody;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف حساب دارجار'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountIntroduction.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك بدء حذف حسابك والبيانات الشخصية المرتبطة به مباشرة من داخل دارجار.'**
  String get deleteAccountIntroduction;

  /// No description provided for @deleteAccountRequestTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي سيحدث؟'**
  String get deleteAccountRequestTitle;

  /// No description provided for @deleteAccountRequestBody.
  ///
  /// In ar, this message translates to:
  /// **'بعد التأكيد، سيُخفى حسابك فوراً عن الإقامات وتُسجّل عليه حالة «مطلوب للحذف». سنعالج الحذف النهائي أو إخفاء الهوية خلال 30 يوماً، ثم نبلغك عند اكتماله.'**
  String get deleteAccountRequestBody;

  /// No description provided for @deleteAccountRequestAction.
  ///
  /// In ar, this message translates to:
  /// **'طلب حذف الحساب'**
  String get deleteAccountRequestAction;

  /// No description provided for @deleteAccountRequesting.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تسجيل الطلب…'**
  String get deleteAccountRequesting;

  /// No description provided for @deleteAccountConfirmationTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب حذف الحساب؟'**
  String get deleteAccountConfirmationTitle;

  /// No description provided for @deleteAccountConfirmationBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُخفى حسابك فوراً، وسيتم تسجيل خروجك وبدء معالجة الحذف النهائي. لن تتمكن من الوصول إلى حسابك أو إقاماتك بعد التأكيد.'**
  String get deleteAccountConfirmationBody;

  /// No description provided for @deleteAccountConfirmAction.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد طلب الحذف'**
  String get deleteAccountConfirmAction;

  /// No description provided for @deleteAccountRequestSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام طلبك وإخفاء حسابك. سنستكمل معالجة الحذف خلال 30 يوماً ونبلغك عند اكتماله.'**
  String get deleteAccountRequestSuccess;

  /// No description provided for @deleteAccountRequestFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل طلب الحذف. حاول مجدداً.'**
  String get deleteAccountRequestFailed;

  /// No description provided for @deleteAccountSignInRequired.
  ///
  /// In ar, this message translates to:
  /// **'لبدء الطلب بأمان، سجّل الدخول إلى الحساب الذي تريد حذفه ثم افتح هذه الصفحة من «حسابي».'**
  String get deleteAccountSignInRequired;

  /// No description provided for @deleteAccountSignInAction.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get deleteAccountSignInAction;

  /// No description provided for @accountDeletionPendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب حذف حسابك قيد المعالجة'**
  String get accountDeletionPendingTitle;

  /// No description provided for @accountDeletionPendingBody.
  ///
  /// In ar, this message translates to:
  /// **'تم إخفاء الحساب ولا يمكن استخدامه الآن. سنستكمل معالجة الحذف خلال 30 يوماً ونبلغك عند اكتماله.'**
  String get accountDeletionPendingBody;

  /// No description provided for @deleteAccountDeletedDataTitle.
  ///
  /// In ar, this message translates to:
  /// **'البيانات التي يشملها الطلب'**
  String get deleteAccountDeletedDataTitle;

  /// No description provided for @deleteAccountDeletedDataBody.
  ///
  /// In ar, this message translates to:
  /// **'يشمل الطلب حساب المصادقة وملفك الشخصي وعضويات الإقامات ورموز الإشعارات والمحتوى الشخصي المرتبط بحسابك. وقد يُخفى ارتباط هويتك بالمحتوى الذي يلزم إبقاؤه مفهوماً لباقي أعضاء الإقامة بدلاً من الاحتفاظ بهويتك.'**
  String get deleteAccountDeletedDataBody;

  /// No description provided for @deleteAccountRetentionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاحتفاظ المحدود'**
  String get deleteAccountRetentionTitle;

  /// No description provided for @deleteAccountRetentionBody.
  ///
  /// In ar, this message translates to:
  /// **'قد نحتفظ ببعض السجلات فقط إذا أوجب القانون ذلك، أو لأغراض الأمن ومنع الاحتيال وحل النزاعات وتطبيق الشروط. يقتصر الاحتفاظ على القدر الضروري، وتُحذف البيانات عند انتهاء المدة المعمول بها.'**
  String get deleteAccountRetentionBody;

  /// No description provided for @deleteAccountSafetyNotice.
  ///
  /// In ar, this message translates to:
  /// **'يُعد تسجيل دخولك وتأكيدك في هذه الصفحة إثباتاً للطلب. لن نطلب منك إرسال رمز تحقق أو كلمة مرور أو وثيقة هوية عبر البريد.'**
  String get deleteAccountSafetyNotice;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @editProfileName.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الاسم والنسب'**
  String get editProfileName;

  /// No description provided for @editProfileNameDescription.
  ///
  /// In ar, this message translates to:
  /// **'حدّث الاسم الذي يظهر لجيرانك في الإقامات.'**
  String get editProfileNameDescription;

  /// No description provided for @profileRolePresident.
  ///
  /// In ar, this message translates to:
  /// **'رئيس'**
  String get profileRolePresident;

  /// No description provided for @profileRoleDeputy.
  ///
  /// In ar, this message translates to:
  /// **'نائب'**
  String get profileRoleDeputy;

  /// No description provided for @profileRoleTreasurer.
  ///
  /// In ar, this message translates to:
  /// **'أمين'**
  String get profileRoleTreasurer;

  /// No description provided for @profileRoleResident.
  ///
  /// In ar, this message translates to:
  /// **'ساكن'**
  String get profileRoleResident;

  /// No description provided for @residenceAdministration.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة'**
  String get residenceAdministration;

  /// No description provided for @residenceAdministrationDescription.
  ///
  /// In ar, this message translates to:
  /// **'أدوات إدارة الإقامة المخصصة للرئيس والأشخاص المخوّلين.'**
  String get residenceAdministrationDescription;

  /// No description provided for @residenceAwaitingPresidentTitle.
  ///
  /// In ar, this message translates to:
  /// **'إقامتك بانتظار تعيين رئيس'**
  String get residenceAwaitingPresidentTitle;

  /// No description provided for @residenceAwaitingPresidentDescription.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك البدء بإضافة الشقق والسكان ودعوة جيرانك. لتفعيل بقية أدوات الإدارة والمالية، يجب {appointmentLink}.'**
  String residenceAwaitingPresidentDescription(String appointmentLink);

  /// No description provided for @residencePresidentAppointmentLink.
  ///
  /// In ar, this message translates to:
  /// **'تعيين رئيس للإقامة'**
  String get residencePresidentAppointmentLink;

  /// No description provided for @appointResidencePresident.
  ///
  /// In ar, this message translates to:
  /// **'تعيين رئيس الإقامة'**
  String get appointResidencePresident;

  /// No description provided for @residencePresidentTitle.
  ///
  /// In ar, this message translates to:
  /// **'رئيس الإقامة'**
  String get residencePresidentTitle;

  /// No description provided for @residencePresidentVacant.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تعيين رئيس لهذه الإقامة بعد.'**
  String get residencePresidentVacant;

  /// No description provided for @residencePresidentVacantDescription.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تعيين نفسك أو اختيار أحد السكان المنضمين لتولي إدارة شؤون الإقامة.'**
  String get residencePresidentVacantDescription;

  /// No description provided for @residencePresidentAppoint.
  ///
  /// In ar, this message translates to:
  /// **'تعيين الرئيس'**
  String get residencePresidentAppoint;

  /// No description provided for @residencePresidentChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختر رئيس الإقامة'**
  String get residencePresidentChoose;

  /// No description provided for @residencePresidentYou.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get residencePresidentYou;

  /// No description provided for @residencePresidentSearch.
  ///
  /// In ar, this message translates to:
  /// **'البحث باسم الساكن'**
  String get residencePresidentSearch;

  /// No description provided for @residencePresidentNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على سكان بهذا الاسم.'**
  String get residencePresidentNoResults;

  /// No description provided for @residencePresidentAppointSelf.
  ///
  /// In ar, this message translates to:
  /// **'تعيين نفسي رئيسًا'**
  String get residencePresidentAppointSelf;

  /// No description provided for @residencePresidentMissingResident.
  ///
  /// In ar, this message translates to:
  /// **'لم تجد الشخص المطلوب؟'**
  String get residencePresidentMissingResident;

  /// No description provided for @residencePresidentInviteResident.
  ///
  /// In ar, this message translates to:
  /// **'دعوة السكان'**
  String get residencePresidentInviteResident;

  /// No description provided for @residencePresidentContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get residencePresidentContinue;

  /// No description provided for @residencePresidentAssumeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تولي رئاسة الإقامة'**
  String get residencePresidentAssumeTitle;

  /// No description provided for @residencePresidentAssumeDescription.
  ///
  /// In ar, this message translates to:
  /// **'ستصبح رئيسًا لهذه الإقامة، وستحصل على صلاحيات إدارة شؤونها الإدارية والمالية.'**
  String get residencePresidentAssumeDescription;

  /// No description provided for @residencePresidentAssume.
  ///
  /// In ar, this message translates to:
  /// **'تولي الرئاسة'**
  String get residencePresidentAssume;

  /// No description provided for @residencePresidentAppointConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'سيصبح {name} رئيسًا لهذه الإقامة، وسيحصل على صلاحيات إدارتها الإدارية والمالية.'**
  String residencePresidentAppointConfirmation(String name);

  /// No description provided for @residencePresidentConfirmAppointment.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التعيين'**
  String get residencePresidentConfirmAppointment;

  /// No description provided for @residencePresidentDuties.
  ///
  /// In ar, this message translates to:
  /// **'يتولى رئيس الإقامة إدارة الشؤون الإدارية والمالية عبر دارجار.'**
  String get residencePresidentDuties;

  /// No description provided for @residencePresidentChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الرئيس'**
  String get residencePresidentChange;

  /// No description provided for @residencePresidentCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الرئيس الحالي'**
  String get residencePresidentCurrent;

  /// No description provided for @residencePresidentChangeConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'ستُنقل الرئاسة من {previousName} إلى {newName}. سيحصل {newName} على صلاحيات الرئاسة، وسيفقد {previousName} هذه الصلاحيات.'**
  String residencePresidentChangeConfirmation(
    String previousName,
    String newName,
  );

  /// No description provided for @residencePresidentConfirmChange.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد تغيير الرئيس'**
  String get residencePresidentConfirmChange;

  /// No description provided for @residencePresidentAppointed.
  ///
  /// In ar, this message translates to:
  /// **'تم تعيين رئيس الإقامة.'**
  String get residencePresidentAppointed;

  /// No description provided for @residencePresidentChanged.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير رئيس الإقامة.'**
  String get residencePresidentChanged;

  /// No description provided for @residencePresidentProfileUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'بيانات رئيس الإقامة غير متاحة مؤقتًا.'**
  String get residencePresidentProfileUnavailable;

  /// No description provided for @residencePresidentLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل معلومات رئيس الإقامة والسكان.'**
  String get residencePresidentLoadFailed;

  /// No description provided for @residencePresidentSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ التعيين. حاول مرة أخرى.'**
  String get residencePresidentSaveFailed;

  /// No description provided for @residencePresidentSelectionExpired.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إتمام التعيين. ربما تغيّرت الصلاحيات أو عضوية الساكن أو الرئيس الحالي.'**
  String get residencePresidentSelectionExpired;

  /// No description provided for @appActivityResidencePresidentAppointed.
  ///
  /// In ar, this message translates to:
  /// **'تعيين رئيس الإقامة'**
  String get appActivityResidencePresidentAppointed;

  /// No description provided for @appActivityResidencePresidentChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيير رئيس الإقامة'**
  String get appActivityResidencePresidentChanged;

  /// No description provided for @apartmentsAndResidents.
  ///
  /// In ar, this message translates to:
  /// **'الشقق والسكان'**
  String get apartmentsAndResidents;

  /// No description provided for @residenceSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الإقامة'**
  String get residenceSettings;

  /// No description provided for @apartments.
  ///
  /// In ar, this message translates to:
  /// **'الشقق والسكان'**
  String get apartments;

  /// No description provided for @apartmentsManagementDescription.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الشقق وتوزيع السكان داخل الإقامة'**
  String get apartmentsManagementDescription;

  /// No description provided for @projects.
  ///
  /// In ar, this message translates to:
  /// **'المشاريع'**
  String get projects;

  /// No description provided for @projectsManagementDescription.
  ///
  /// In ar, this message translates to:
  /// **'المشاريع الاستثنائية، مشاريع الصيانة'**
  String get projectsManagementDescription;

  /// No description provided for @residenceManagementDescription.
  ///
  /// In ar, this message translates to:
  /// **'هيكلة الإقامة، معلومات الإقامة، قيمة الاشتراك'**
  String get residenceManagementDescription;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @residence.
  ///
  /// In ar, this message translates to:
  /// **'الإقامة'**
  String get residence;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @appActivityLog.
  ///
  /// In ar, this message translates to:
  /// **'نشاط التطبيق'**
  String get appActivityLog;

  /// No description provided for @appActivityDenied.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصفحة مخصّصة لمطوّري التطبيق.'**
  String get appActivityDenied;

  /// No description provided for @appActivityLoadMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض أحداث أقدم'**
  String get appActivityLoadMore;

  /// No description provided for @appActivityEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أحداث في السجل بعد.'**
  String get appActivityEmpty;

  /// No description provided for @appActivityLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل النشاط.'**
  String get appActivityLoadFailed;

  /// No description provided for @appActivityAccountCreated.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get appActivityAccountCreated;

  /// No description provided for @appActivityResidenceCreated.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء إقامة'**
  String get appActivityResidenceCreated;

  /// No description provided for @appActivityResidentJoined.
  ///
  /// In ar, this message translates to:
  /// **'انضمام ساكن'**
  String get appActivityResidentJoined;

  /// No description provided for @appActivityFirstPost.
  ///
  /// In ar, this message translates to:
  /// **'نشر أول منشور في الإقامة'**
  String get appActivityFirstPost;

  /// No description provided for @appActivityAccountDeletionRequested.
  ///
  /// In ar, this message translates to:
  /// **'طلب حذف حساب'**
  String get appActivityAccountDeletionRequested;

  /// No description provided for @appActivityAccountDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حذف حساب'**
  String get appActivityAccountDeleted;

  /// No description provided for @appActivityResidenceDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حذف إقامة'**
  String get appActivityResidenceDeleted;

  /// No description provided for @appActivityOpenResidence.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإقامة للدعم'**
  String get appActivityOpenResidence;

  /// No description provided for @appActivitySupportMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع الدعم'**
  String get appActivitySupportMode;

  /// No description provided for @appActivityExitSupport.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الدعم'**
  String get appActivityExitSupport;

  /// No description provided for @appActivitySupportFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الإقامة في وضع الدعم.'**
  String get appActivitySupportFailed;

  /// No description provided for @appActivityResidenceId.
  ///
  /// In ar, this message translates to:
  /// **'معرّف الإقامة'**
  String get appActivityResidenceId;

  /// No description provided for @appActivityResidentName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الساكن'**
  String get appActivityResidentName;

  /// No description provided for @generalSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات العامة'**
  String get generalSettings;

  /// No description provided for @appearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get appearance;

  /// No description provided for @appearanceDescription.
  ///
  /// In ar, this message translates to:
  /// **'اختر المظهر المناسب لك أو اتبع إعداد الجهاز.'**
  String get appearanceDescription;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @professionalSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات الاحترافية'**
  String get professionalSettings;

  /// No description provided for @professionalAccountDescription.
  ///
  /// In ar, this message translates to:
  /// **'من أجل إدارة إقامات متعددة، يرجى التبديل إلى الحساب الاحترافي.'**
  String get professionalAccountDescription;

  /// No description provided for @switchToProfessionalAccount.
  ///
  /// In ar, this message translates to:
  /// **'التبديل إلى الحساب الاحترافي'**
  String get switchToProfessionalAccount;

  /// No description provided for @replayOnboarding.
  ///
  /// In ar, this message translates to:
  /// **'إعادة عرض البداية'**
  String get replayOnboarding;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اختيار اللغة'**
  String get chooseLanguage;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @amazigh.
  ///
  /// In ar, this message translates to:
  /// **'الأمازيغية'**
  String get amazigh;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'الإنجليزية'**
  String get english;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا'**
  String get comingSoon;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @markAllNotificationsRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get markAllNotificationsRead;

  /// No description provided for @noNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات حاليًا.'**
  String get noNotifications;

  /// No description provided for @notificationsLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الإشعارات.'**
  String get notificationsLoadError;

  /// No description provided for @residentJoinedNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'ساكن جديد'**
  String get residentJoinedNotificationTitle;

  /// No description provided for @residentJoinedNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'انضم {resident} إلى الإقامة.'**
  String residentJoinedNotificationBody(String resident);

  /// No description provided for @newPostNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'منشور جديد'**
  String get newPostNotificationTitle;

  /// No description provided for @newPostNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'أضاف {author} منشورًا جديدًا.'**
  String newPostNotificationBody(String author);

  /// No description provided for @postLikedNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعجاب جديد'**
  String get postLikedNotificationTitle;

  /// No description provided for @postLikedNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'أُعجب {actor} بمنشورك.'**
  String postLikedNotificationBody(String actor);

  /// No description provided for @postCommentedNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعليق جديد'**
  String get postCommentedNotificationTitle;

  /// No description provided for @postCommentedNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'علّق {actor} على منشورك.'**
  String postCommentedNotificationBody(String actor);

  /// No description provided for @duesOverdueNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأخر الأداء'**
  String get duesOverdueNotificationTitle;

  /// No description provided for @duesOverdueNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'تأخر أداء واجب الفترة {period}.'**
  String duesOverdueNotificationBody(String period);

  /// No description provided for @budgetChangedNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الميزانية'**
  String get budgetChangedNotificationTitle;

  /// No description provided for @budgetChangedNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث ميزانية الإقامة.'**
  String get budgetChangedNotificationBody;

  /// No description provided for @duesMarkedPaidNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل أداء اشتراكك'**
  String get duesMarkedPaidNotificationTitle;

  /// No description provided for @duesMarkedPaidNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل اشتراكك عن الفترة {period} كمؤدى.'**
  String duesMarkedPaidNotificationBody(String period);

  /// No description provided for @waterInterruptionNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'انقطاع مبرمج للماء'**
  String get waterInterruptionNotificationTitle;

  /// No description provided for @waterInterruptionNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم قطع الماء غداً من 6 إلى 10 صباحاً لأشغال الصيانة.'**
  String get waterInterruptionNotificationBody;

  /// No description provided for @duesReminderNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بواجبات الإقامة'**
  String get duesReminderNotificationTitle;

  /// No description provided for @duesReminderNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'يرجى مراجعة حالة واجبات هذا الشهر في صفحة الإقامة.'**
  String get duesReminderNotificationBody;

  /// No description provided for @maintenanceNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'صيانة المصعد'**
  String get maintenanceNotificationTitle;

  /// No description provided for @maintenanceNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت صيانة المصعد وأصبح متاحاً للاستعمال.'**
  String get maintenanceNotificationBody;

  /// No description provided for @notificationTimeNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get notificationTimeNow;

  /// No description provided for @notificationTimeMinutes.
  ///
  /// In ar, this message translates to:
  /// **'منذ {minutes} د'**
  String notificationTimeMinutes(int minutes);

  /// No description provided for @notificationTimeHours.
  ///
  /// In ar, this message translates to:
  /// **'منذ {hours} س'**
  String notificationTimeHours(int hours);

  /// No description provided for @notificationTimeYesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get notificationTimeYesterday;

  /// No description provided for @notificationTimeDays.
  ///
  /// In ar, this message translates to:
  /// **'منذ {days} أيام'**
  String notificationTimeDays(int days);

  /// No description provided for @communityNotifications.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات الموجز'**
  String get communityNotifications;

  /// No description provided for @residenceNotifications.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات الإقامة'**
  String get residenceNotifications;

  /// No description provided for @importantNotifications.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات هامة'**
  String get importantNotifications;

  /// No description provided for @paymentRecordedNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل دفعتك'**
  String get paymentRecordedNotificationTitle;

  /// No description provided for @paymentRecordedNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل دفعة بقيمة {amount} درهم.'**
  String paymentRecordedNotificationBody(String amount);

  /// No description provided for @overdueDuesNotification.
  ///
  /// In ar, this message translates to:
  /// **'مستحقات {period} متأخرة'**
  String overdueDuesNotification(String period);

  /// No description provided for @membershipApprovedNotification.
  ///
  /// In ar, this message translates to:
  /// **'وافق الرئيس على طلب انضمامك إلى الإقامة'**
  String get membershipApprovedNotification;

  /// No description provided for @residenceCreatedNotification.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء إقامتك'**
  String get residenceCreatedNotification;

  /// No description provided for @residenceSettingsPageDescription.
  ///
  /// In ar, this message translates to:
  /// **'تحكّم في معلومات الإقامة وهيكلها والاشتراك.'**
  String get residenceSettingsPageDescription;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get saveChanges;

  /// No description provided for @residenceInformation.
  ///
  /// In ar, this message translates to:
  /// **'معلومات الإقامة'**
  String get residenceInformation;

  /// No description provided for @residenceInformationDescription.
  ///
  /// In ar, this message translates to:
  /// **'البيانات الأساسية التي تظهر لسكان الإقامة.'**
  String get residenceInformationDescription;

  /// No description provided for @residenceId.
  ///
  /// In ar, this message translates to:
  /// **'معرّف الإقامة'**
  String get residenceId;

  /// No description provided for @copy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get copy;

  /// No description provided for @residenceIdCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ معرّف الإقامة.'**
  String get residenceIdCopied;

  /// No description provided for @residenceImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة أو شعار الإقامة'**
  String get residenceImage;

  /// No description provided for @squareImageRecommended.
  ///
  /// In ar, this message translates to:
  /// **'يفضّل اختيار صورة مربعة للحصول على أفضل عرض.'**
  String get squareImageRecommended;

  /// No description provided for @addImage.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة'**
  String get addImage;

  /// No description provided for @changeImage.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الصورة'**
  String get changeImage;

  /// No description provided for @removeImage.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الصورة'**
  String get removeImage;

  /// No description provided for @imageProcessingFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر اختيار الصورة أو معالجتها. اختر JPG أو PNG أو WebP بحجم أقل من 8MB.'**
  String get imageProcessingFailed;

  /// No description provided for @imageUploadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر رفع الصورة. تحقق من الاتصال والصلاحيات ثم حاول مجددًا.'**
  String get imageUploadFailed;

  /// No description provided for @profileImageSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث صورة البروفايل.'**
  String get profileImageSaved;

  /// No description provided for @profileImageRemoved.
  ///
  /// In ar, this message translates to:
  /// **'تمت إزالة صورة البروفايل.'**
  String get profileImageRemoved;

  /// No description provided for @address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get address;

  /// No description provided for @establishmentYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة التأسيس'**
  String get establishmentYear;

  /// No description provided for @residenceStructure.
  ///
  /// In ar, this message translates to:
  /// **'هيكل الإقامة'**
  String get residenceStructure;

  /// No description provided for @residenceStructureDescription.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ مباني الإقامة وحدد اسماً وعدد الطوابق فوق الأرضي لكل مبنى.'**
  String get residenceStructureDescription;

  /// No description provided for @buildings.
  ///
  /// In ar, this message translates to:
  /// **'البنايات'**
  String get buildings;

  /// No description provided for @floors.
  ///
  /// In ar, this message translates to:
  /// **'الطوابق'**
  String get floors;

  /// No description provided for @manageStructure.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الهيكل'**
  String get manageStructure;

  /// No description provided for @buildingName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المبنى'**
  String get buildingName;

  /// No description provided for @buildingNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: جناح أ'**
  String get buildingNameHint;

  /// No description provided for @floorCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الطوابق فوق الأرضي'**
  String get floorCount;

  /// No description provided for @decreaseFloorCount.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص عدد الطوابق'**
  String get decreaseFloorCount;

  /// No description provided for @increaseFloorCount.
  ///
  /// In ar, this message translates to:
  /// **'زيادة عدد الطوابق'**
  String get increaseFloorCount;

  /// No description provided for @buildingFloorCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الطوابق فوق الأرضي: {count}'**
  String buildingFloorCount(int count);

  /// No description provided for @addBuilding.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مبنى'**
  String get addBuilding;

  /// No description provided for @editBuilding.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المبنى'**
  String get editBuilding;

  /// No description provided for @deleteBuilding.
  ///
  /// In ar, this message translates to:
  /// **'حذف المبنى'**
  String get deleteBuilding;

  /// No description provided for @atLeastOneBuilding.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تحتوي الإقامة على مبنى واحد على الأقل.'**
  String get atLeastOneBuilding;

  /// No description provided for @checkBuildingFields.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم المبنى وعدد طوابق صحيحاً.'**
  String get checkBuildingFields;

  /// No description provided for @structureContainsApartments.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف مبنى أو طابق يحتوي على شقق. احذف الشقق أولاً.'**
  String get structureContainsApartments;

  /// No description provided for @confirmDeleteBuilding.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف {name} من هيكل الإقامة؟'**
  String confirmDeleteBuilding(String name);

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @subscription.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراك'**
  String get subscription;

  /// No description provided for @subscriptionDescription.
  ///
  /// In ar, this message translates to:
  /// **'حدّد القيمة الافتراضية لاشتراك سكان الإقامة.'**
  String get subscriptionDescription;

  /// No description provided for @defaultSubscription.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراك الافتراضي'**
  String get defaultSubscription;

  /// No description provided for @monthly.
  ///
  /// In ar, this message translates to:
  /// **'شهري'**
  String get monthly;

  /// No description provided for @amount.
  ///
  /// In ar, this message translates to:
  /// **'القيمة'**
  String get amount;

  /// No description provided for @joiningResidence.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام للإقامة'**
  String get joiningResidence;

  /// No description provided for @joiningResidenceDescription.
  ///
  /// In ar, this message translates to:
  /// **'شارك الدعوة وتحكّم في استقبال طلبات السكان الجدد.'**
  String get joiningResidenceDescription;

  /// No description provided for @permanentInvitationLink.
  ///
  /// In ar, this message translates to:
  /// **'رابط الدعوة الدائم'**
  String get permanentInvitationLink;

  /// No description provided for @copyLink.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرابط'**
  String get copyLink;

  /// No description provided for @showQrCode.
  ///
  /// In ar, this message translates to:
  /// **'عرض رمز QR'**
  String get showQrCode;

  /// No description provided for @hideQrCode.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء رمز QR'**
  String get hideQrCode;

  /// No description provided for @invitationQrCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز دعوة الإقامة'**
  String get invitationQrCode;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @scanToJoin.
  ///
  /// In ar, this message translates to:
  /// **'امسح الرمز للانضمام'**
  String get scanToJoin;

  /// No description provided for @allowJoinRequests.
  ///
  /// In ar, this message translates to:
  /// **'السماح بطلبات انضمام جديدة'**
  String get allowJoinRequests;

  /// No description provided for @joinRequestsEnabledDescription.
  ///
  /// In ar, this message translates to:
  /// **'يمكن للسكان الجدد إرسال طلب للانضمام.'**
  String get joinRequestsEnabledDescription;

  /// No description provided for @joinRequestsDisabledDescription.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الانضمام الجديدة متوقفة حالياً.'**
  String get joinRequestsDisabledDescription;

  /// No description provided for @invitationExplorationNotice.
  ///
  /// In ar, this message translates to:
  /// **'يبقى الرابط صالحاً لاستكشاف الإقامة على الويب، لكن لا يمكن إرسال طلب انضمام جديد.'**
  String get invitationExplorationNotice;

  /// No description provided for @invitationLinkCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رابط الدعوة.'**
  String get invitationLinkCopied;

  /// No description provided for @residenceSettingsSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ إعدادات الإقامة.'**
  String get residenceSettingsSaved;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم حفظ التعديلات'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesDescription.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم حفظ التعديلات التي أجريتها. هل تريد حفظها قبل العودة؟'**
  String get unsavedChangesDescription;

  /// No description provided for @discardChanges.
  ///
  /// In ar, this message translates to:
  /// **'العودة دون حفظ'**
  String get discardChanges;

  /// No description provided for @checkResidenceSettingsFields.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق من معلومات الإقامة وقيمة الاشتراك.'**
  String get checkResidenceSettingsFields;

  /// No description provided for @authPhoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ برقم هاتفك'**
  String get authPhoneTitle;

  /// No description provided for @authPhoneDescription.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتفك للدخول إلى حسابك أو إنشاء حساب جديد.'**
  String get authPhoneDescription;

  /// No description provided for @authPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'0600000001'**
  String get authPhoneHint;

  /// No description provided for @authSendCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال رمز التحقق'**
  String get authSendCode;

  /// No description provided for @authSendingCode.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ إرسال الرمز…'**
  String get authSendingCode;

  /// No description provided for @authCodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز التحقق'**
  String get authCodeTitle;

  /// No description provided for @authCodeDescription.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز المكوّن من 6 أرقام المرسل إلى {phoneNumber}.'**
  String authCodeDescription(String phoneNumber);

  /// No description provided for @authCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'6 أرقام'**
  String get authCodeHint;

  /// No description provided for @authVerifying.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق…'**
  String get authVerifying;

  /// No description provided for @authResendCode.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز'**
  String get authResendCode;

  /// No description provided for @authResendCodeIn.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز بعد {seconds} ثانية'**
  String authResendCodeIn(int seconds);

  /// No description provided for @authChangePhone.
  ///
  /// In ar, this message translates to:
  /// **'تغيير رقم الهاتف'**
  String get authChangePhone;

  /// No description provided for @authPrivacyNotice.
  ///
  /// In ar, this message translates to:
  /// **'يُستخدم رقم هاتفك لتسجيل الدخول وحماية حسابك وفق {privacyPolicyLink}.'**
  String authPrivacyNotice(String privacyPolicyLink);

  /// No description provided for @authPrivacyPolicyLink.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get authPrivacyPolicyLink;

  /// No description provided for @authInvalidPhone.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتف صحيحاً.'**
  String get authInvalidPhone;

  /// No description provided for @authInvalidCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق غير صحيح. راجع الرمز وحاول مجدداً.'**
  String get authInvalidCode;

  /// No description provided for @authCodeExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية الرمز. اطلب رمزاً جديداً.'**
  String get authCodeExpired;

  /// No description provided for @authTooManyRequests.
  ///
  /// In ar, this message translates to:
  /// **'تمت محاولات كثيرة. انتظر قليلاً ثم حاول مجدداً.'**
  String get authTooManyRequests;

  /// No description provided for @authNetworkError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال. تحقق من الإنترنت وحاول مجدداً.'**
  String get authNetworkError;

  /// No description provided for @authLocalDevelopmentNotConfigured.
  ///
  /// In ar, this message translates to:
  /// **'شغّل النسخة المحلية عبر tool/run_web_local.sh لتسجيل الدخول دون SMS.'**
  String get authLocalDevelopmentNotConfigured;

  /// No description provided for @authUnauthorizedDomain.
  ///
  /// In ar, this message translates to:
  /// **'هذا النطاق غير مسموح له بتسجيل الدخول. أضفه إلى النطاقات المعتمدة في Firebase Authentication.'**
  String get authUnauthorizedDomain;

  /// No description provided for @authCaptchaFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال التحقق الأمني. أعد المحاولة وأكمل اختبار reCAPTCHA.'**
  String get authCaptchaFailed;

  /// No description provided for @authPhoneOperationNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'عملية تسجيل الدخول بالهاتف غير مسموحة. تحقّق من السماح للمغرب في سياسة مناطق SMS وربط المشروع بحساب فوترة.'**
  String get authPhoneOperationNotAllowed;

  /// No description provided for @authUnexpectedError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الدخول الآن. حاول مجدداً.'**
  String get authUnexpectedError;

  /// No description provided for @accountResolutionTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد معلوماتك'**
  String get accountResolutionTitle;

  /// No description provided for @accountResolutionDescription.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق من معلوماتك، ثم اختر الإقامات التي تنتمي إليها.'**
  String get accountResolutionDescription;

  /// No description provided for @accountResolutionFullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get accountResolutionFullName;

  /// No description provided for @accountResolutionInvitationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تمت دعوتك إلى هذه الإقامات'**
  String get accountResolutionInvitationsTitle;

  /// No description provided for @accountResolutionInvitationsDescription.
  ///
  /// In ar, this message translates to:
  /// **'علّم الإقامات التي تنتمي إليها. ستبقى الدعوات غير المحددة معلّقة لتراجعها لاحقاً.'**
  String get accountResolutionInvitationsDescription;

  /// No description provided for @accountResolutionRole.
  ///
  /// In ar, this message translates to:
  /// **'الصفة: {role}'**
  String accountResolutionRole(String role);

  /// No description provided for @accountRoleResident.
  ///
  /// In ar, this message translates to:
  /// **'ساكن'**
  String get accountRoleResident;

  /// No description provided for @accountRoleModerator.
  ///
  /// In ar, this message translates to:
  /// **'أمين'**
  String get accountRoleModerator;

  /// No description provided for @accountRoleManager.
  ///
  /// In ar, this message translates to:
  /// **'نائب'**
  String get accountRoleManager;

  /// No description provided for @accountRoleOwner.
  ///
  /// In ar, this message translates to:
  /// **'رئيس'**
  String get accountRoleOwner;

  /// No description provided for @accountResolutionConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد والانضمام إلى الإقامات المحددة'**
  String get accountResolutionConfirm;

  /// No description provided for @accountResolutionAccepting.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تأكيد العضوية…'**
  String get accountResolutionAccepting;

  /// No description provided for @accountResolutionPendingNotice.
  ///
  /// In ar, this message translates to:
  /// **'لن تُرفض الإقامات غير المحددة، وستبقى دعواتها معلّقة.'**
  String get accountResolutionPendingNotice;

  /// No description provided for @accountResolutionRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get accountResolutionRetry;

  /// No description provided for @accountResolutionPermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'لا تسمح قواعد قاعدة البيانات بقراءة هذه الدعوات أو قبولها. انشر قواعد Firestore الجديدة ثم حاول مجدداً.'**
  String get accountResolutionPermissionDenied;

  /// No description provided for @accountResolutionFailedPrecondition.
  ///
  /// In ar, this message translates to:
  /// **'فهرس قاعدة البيانات المطلوب غير جاهز بعد. انتظر اكتمال بنائه ثم حاول مجدداً.'**
  String get accountResolutionFailedPrecondition;

  /// No description provided for @accountResolutionMissingProfile.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم والنسب للمتابعة.'**
  String get accountResolutionMissingProfile;

  /// No description provided for @accountResolutionSignedOut.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلسة تسجيل الدخول. سجّل الدخول مجدداً.'**
  String get accountResolutionSignedOut;

  /// No description provided for @accountResolutionUnexpectedError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الدعوات أو تأكيدها الآن. حاول مجدداً.'**
  String get accountResolutionUnexpectedError;

  /// No description provided for @duesStatusExempt.
  ///
  /// In ar, this message translates to:
  /// **'معفى'**
  String get duesStatusExempt;

  /// No description provided for @duesExemptAction.
  ///
  /// In ar, this message translates to:
  /// **'إعفاء'**
  String get duesExemptAction;

  /// No description provided for @duesExemptTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعفاء اشتراكات الشقة'**
  String get duesExemptTitle;

  /// No description provided for @duesExemptWarning.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه: سيتم إعفاء الشقة بدءًا من أقدم شهر غير مؤدى، وإزالة الأشهر المعفاة من المبالغ المطلوبة والمتأخرة وإحصائيات التحصيل. لا يشمل الإعفاء الأشهر المؤداة جزئيًا، ولا يسجل أي مبلغ كمداخيل.'**
  String get duesExemptWarning;

  /// No description provided for @duesExemptAll.
  ///
  /// In ar, this message translates to:
  /// **'إعفاء جميع الأشهر غير المؤداة'**
  String get duesExemptAll;

  /// No description provided for @duesExemptSome.
  ///
  /// In ar, this message translates to:
  /// **'تحديد عدد الأشهر'**
  String get duesExemptSome;

  /// No description provided for @duesExemptCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأشهر'**
  String get duesExemptCount;

  /// No description provided for @duesExemptInvalidCount.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عددًا صحيحًا بين 1 وعدد الأشهر غير المؤداة.'**
  String get duesExemptInvalidCount;

  /// No description provided for @duesExemptConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الإعفاء'**
  String get duesExemptConfirm;

  /// No description provided for @duesExemptSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم إعفاء الأشهر وتحديث الإحصائيات.'**
  String get duesExemptSaved;

  /// No description provided for @duesExemptError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إتمام الإعفاء. حدّث البيانات وحاول مجددًا.'**
  String get duesExemptError;

  /// No description provided for @duesNoOutstandingPeriods.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أشهر مستحقة'**
  String get duesNoOutstandingPeriods;

  /// No description provided for @deleteFeedActivityTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحدث؟'**
  String get deleteFeedActivityTitle;

  /// No description provided for @deleteFeedActivityConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف هذا الحدث من الموجز لدى جميع السكان. لن يتم حذف العملية أو الوثيقة المرتبطة به.'**
  String get deleteFeedActivityConfirmation;

  /// No description provided for @showSimilarActivities.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{عرض 1 نشاط مشابه} =2{عرض نشاطين مشابهين} few{عرض {count} أنشطة مشابهة} other{عرض {count} نشاطًا مشابهًا}}'**
  String showSimilarActivities(int count);

  /// No description provided for @hideSimilarActivities.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الأنشطة المشابهة'**
  String get hideSimilarActivities;

  /// No description provided for @installAppTitle.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت تطبيق دارجار'**
  String get installAppTitle;

  /// No description provided for @installAppDescription.
  ///
  /// In ar, this message translates to:
  /// **'حمّل دارجار على هاتفك وابدأ التواصل مع جيرانك ومتابعة شؤون إقامتك. اختر متجر جهازك من الروابط أدناه.'**
  String get installAppDescription;

  /// No description provided for @installOpenFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح المتجر. يرجى المحاولة مرة أخرى.'**
  String get installOpenFailed;

  /// No description provided for @postShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get postShare;

  /// No description provided for @postSharePreparing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التجهيز…'**
  String get postSharePreparing;

  /// No description provided for @postShareFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تجهيز الصورة أو مشاركتها. تأكد من الاتصال وحاول مجددًا.'**
  String get postShareFailed;

  /// No description provided for @postShareTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'هذا المنشور طويل جدًا لمشاركته في صورة واحدة واضحة. جرّب مشاركة منشور أقصر.'**
  String get postShareTooLarge;

  /// No description provided for @postShareTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة المنشور'**
  String get postShareTitle;

  /// No description provided for @postShareDescription.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك مشاركة المنشور عبر واتساب أو أي تطبيق آخر'**
  String get postShareDescription;

  /// No description provided for @postShareImage.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة كصورة'**
  String get postShareImage;

  /// No description provided for @postShareText.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة كنص'**
  String get postShareText;

  /// No description provided for @postShareImageDescription.
  ///
  /// In ar, this message translates to:
  /// **'محتوى المنشور وصوره المرفقة'**
  String get postShareImageDescription;

  /// No description provided for @postShareTextDescription.
  ///
  /// In ar, this message translates to:
  /// **'نص المنشور فقط دون الصور'**
  String get postShareTextDescription;

  /// No description provided for @postShareTextFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت مشاركة النص. يرجى المحاولة مرة أخرى.'**
  String get postShareTextFailed;

  /// No description provided for @postSharePreparingImage.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز صورة المنشور…'**
  String get postSharePreparingImage;

  /// No description provided for @postSharePreparingImageDescription.
  ///
  /// In ar, this message translates to:
  /// **'يتم إعداد النص والصور للمشاركة. يرجى الانتظار.'**
  String get postSharePreparingImageDescription;

  /// No description provided for @accountSupportTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدعم والتواصل'**
  String get accountSupportTitle;

  /// No description provided for @accountSupportContactTitle.
  ///
  /// In ar, this message translates to:
  /// **'نحن هنا لمساعدتك'**
  String get accountSupportContactTitle;

  /// No description provided for @accountSupportContactDescription.
  ///
  /// In ar, this message translates to:
  /// **'هل لديك استفسار أو واجهت صعوبة في استخدام دارجار؟ يسعدنا مساعدتك والاستماع إلى ملاحظاتك واقتراحاتك.'**
  String get accountSupportContactDescription;

  /// No description provided for @accountSupportWhatsAppAction.
  ///
  /// In ar, this message translates to:
  /// **'واتساب: تواصل معنا'**
  String get accountSupportWhatsAppAction;

  /// No description provided for @accountSupportEmailAction.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني: راسلنا'**
  String get accountSupportEmailAction;

  /// No description provided for @supportContactError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح وسيلة التواصل.'**
  String get supportContactError;

  /// No description provided for @whatsAppSupportPromptTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل تحتاج إلى مساعدة؟'**
  String get whatsAppSupportPromptTitle;

  /// No description provided for @whatsAppSupportPromptDescription.
  ///
  /// In ar, this message translates to:
  /// **'السماح لفريق دارجار بالتواصل معك عبر واتساب لمساعدتك على إعداد إقامتك والإجابة عن استفساراتك. هل ترغب في ذلك؟'**
  String get whatsAppSupportPromptDescription;

  /// No description provided for @whatsAppSupportAccept.
  ///
  /// In ar, this message translates to:
  /// **'نعم، أرحب بالتواصل'**
  String get whatsAppSupportAccept;

  /// No description provided for @whatsAppSupportDecline.
  ///
  /// In ar, this message translates to:
  /// **'لا، شكرًا'**
  String get whatsAppSupportDecline;

  /// No description provided for @whatsAppSupportSettingTitle.
  ///
  /// In ar, this message translates to:
  /// **'التواصل معك عبر واتساب'**
  String get whatsAppSupportSettingTitle;

  /// No description provided for @whatsAppSupportDescription.
  ///
  /// In ar, this message translates to:
  /// **'السماح لفريق دارجار بالتواصل معك عبر واتساب لمساعدتك على إعداد إقامتك والإجابة عن استفساراتك.'**
  String get whatsAppSupportDescription;

  /// No description provided for @whatsAppSupportEnabledMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ موافقتك على التواصل عبر واتساب.'**
  String get whatsAppSupportEnabledMessage;

  /// No description provided for @whatsAppSupportDisabledMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم سحب موافقتك على التواصل عبر واتساب.'**
  String get whatsAppSupportDisabledMessage;

  /// No description provided for @whatsAppSupportSaveError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ تفضيل واتساب. يمكنك المحاولة من صفحة الدعم والتواصل.'**
  String get whatsAppSupportSaveError;

  /// No description provided for @professionalOption.
  ///
  /// In ar, this message translates to:
  /// **'أنا مهني'**
  String get professionalOption;

  /// No description provided for @professionalOptionDescription.
  ///
  /// In ar, this message translates to:
  /// **'أضف خدماتك إلى دليل المدينة وعرّف السكان بما تقدمه.'**
  String get professionalOptionDescription;

  /// No description provided for @claimProfessionalTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل هذا ملفك المهني؟'**
  String get claimProfessionalTitle;

  /// No description provided for @claimProfessionalDescription.
  ///
  /// In ar, this message translates to:
  /// **'وجدنا ملفا مهنيا مسجلا برقم هاتفك في دليل خدمات دارجار. يمكنك ربطه بحسابك وإدارة معلوماته والاحتفاظ بالتوصيات والتقييمات السابقة.'**
  String get claimProfessionalDescription;

  /// No description provided for @claimProfessionalAction.
  ///
  /// In ar, this message translates to:
  /// **'إدارة ملفي المهني'**
  String get claimProfessionalAction;

  /// No description provided for @claimProfessionalMultiple.
  ///
  /// In ar, this message translates to:
  /// **'اختر ملفا واحدا من الملفات المسجلة برقمك.'**
  String get claimProfessionalMultiple;

  /// No description provided for @professionalNotNow.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get professionalNotNow;

  /// No description provided for @professionalProfileUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الوصول إلى الملف المهني.'**
  String get professionalProfileUnavailable;

  /// No description provided for @professionalPhoneInUse.
  ///
  /// In ar, this message translates to:
  /// **'رقمك مرتبط بملف في دليل الخدمات بالفعل. راجع الملفات الموجودة قبل إنشاء ملف.'**
  String get professionalPhoneInUse;

  /// No description provided for @professionalClaimUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'لم يعد هذا الملف متاحا للمطالبة. أعد فتح خيار «أنا مهني» للتحقق من الملفات المتاحة.'**
  String get professionalClaimUnavailable;

  /// No description provided for @professionalCreateTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء ملف مهني'**
  String get professionalCreateTitle;

  /// No description provided for @professionalVerifiedContact.
  ///
  /// In ar, this message translates to:
  /// **'رقم التواصل المؤكد'**
  String get professionalVerifiedContact;

  /// No description provided for @professionalPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة في دليل الخدمات'**
  String get professionalPreview;

  /// No description provided for @professionalWorkspaceTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملفي المهني'**
  String get professionalWorkspaceTitle;

  /// No description provided for @professionalWorkspaceDescription.
  ///
  /// In ar, this message translates to:
  /// **'إدارة معلوماتك المهنية على دارجار'**
  String get professionalWorkspaceDescription;

  /// No description provided for @professionalShareCard.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة بطاقتي'**
  String get professionalShareCard;

  /// No description provided for @professionalReputation.
  ///
  /// In ar, this message translates to:
  /// **'سمعتي المهنية'**
  String get professionalReputation;

  /// No description provided for @professionalReviews.
  ///
  /// In ar, this message translates to:
  /// **'الآراء'**
  String get professionalReviews;

  /// No description provided for @professionalReputationEmpty.
  ///
  /// In ar, this message translates to:
  /// **'شارك ملفك المهني مع زبائنك وشجّعهم على تقييم وتوصية خدمتك عبر دارجار.'**
  String get professionalReputationEmpty;

  /// No description provided for @professionalCardPreparing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز البطاقة…'**
  String get professionalCardPreparing;

  /// No description provided for @professionalCardShareFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر مشاركة البطاقة المهنية. حاول مجددًا.'**
  String get professionalCardShareFailed;

  /// No description provided for @professionalCardServices.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get professionalCardServices;

  /// No description provided for @professionalCardFindMe.
  ///
  /// In ar, this message translates to:
  /// **'تجدني على دارجار'**
  String get professionalCardFindMe;

  /// No description provided for @professionalCardDirectoryCaption.
  ///
  /// In ar, this message translates to:
  /// **'دليل المهنيين لخدمات إقامتك'**
  String get professionalCardDirectoryCaption;

  /// No description provided for @professionalCardRecommendationCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{توصية واحدة} two{توصيتان} few{{count} توصيات} other{{count} توصية}}'**
  String professionalCardRecommendationCount(int count);

  /// No description provided for @professionalSelfListed.
  ///
  /// In ar, this message translates to:
  /// **'أضافه المهني'**
  String get professionalSelfListed;

  /// No description provided for @professionalResidentListed.
  ///
  /// In ar, this message translates to:
  /// **'أضافه أحد السكان'**
  String get professionalResidentListed;

  /// No description provided for @selectSpace.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الفضاء'**
  String get selectSpace;

  /// No description provided for @addSpace.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فضاء جديد'**
  String get addSpace;

  /// No description provided for @addSpaceDescription.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء إقامة أو الانضمام إليها أو إضافة خدماتك.'**
  String get addSpaceDescription;

  /// No description provided for @currentSpace.
  ///
  /// In ar, this message translates to:
  /// **'الفضاء النشط'**
  String get currentSpace;

  /// No description provided for @professionalDeleteService.
  ///
  /// In ar, this message translates to:
  /// **'حذف الخدمة'**
  String get professionalDeleteService;

  /// No description provided for @professionalDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الخدمة؟'**
  String get professionalDeleteTitle;

  /// No description provided for @professionalDeleteDescription.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف ملف «{name}» من دليل المدينة. سيبقى حسابك وإقاماتك المرتبطة به.'**
  String professionalDeleteDescription(String name);

  /// No description provided for @professionalServiceDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الخدمة من الدليل.'**
  String get professionalServiceDeleted;

  /// No description provided for @professionalServiceDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حذف الخدمة. حاول مجددًا.'**
  String get professionalServiceDeleteFailed;

  /// No description provided for @professionalServiceOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات إضافية'**
  String get professionalServiceOptions;

  /// No description provided for @professionalPauseActivity.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف النشاط'**
  String get professionalPauseActivity;

  /// No description provided for @professionalResumeActivity.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل النشاط'**
  String get professionalResumeActivity;

  /// No description provided for @professionalPauseTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف نشاطك المهني؟'**
  String get professionalPauseTitle;

  /// No description provided for @professionalPauseDescription.
  ///
  /// In ar, this message translates to:
  /// **'لن يظهر ملفك في دليل الخدمات، ولن يتمكن السكان من العثور عليه من خلال البحث. يمكنك إعادة تفعيله في أي وقت، مع الاحتفاظ بتوصياتك وتقييماتك السابقة.'**
  String get professionalPauseDescription;

  /// No description provided for @professionalActivityPaused.
  ///
  /// In ar, this message translates to:
  /// **'النشاط متوقف'**
  String get professionalActivityPaused;

  /// No description provided for @professionalServicePaused.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف النشاط.'**
  String get professionalServicePaused;

  /// No description provided for @professionalServiceResumed.
  ///
  /// In ar, this message translates to:
  /// **'أُعيد تفعيل النشاط.'**
  String get professionalServiceResumed;

  /// No description provided for @professionalAvailabilityUpdateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تغيير حالة النشاط. حاول مجددًا.'**
  String get professionalAvailabilityUpdateFailed;

  /// No description provided for @professionalServiceHasFeedback.
  ///
  /// In ar, this message translates to:
  /// **'يتعذّر حذف خدمة لديها توصيات أو تقييمات. يمكنك إيقاف النشاط لإخفائها من الدليل.'**
  String get professionalServiceHasFeedback;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'zgh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'zgh':
      return AppLocalizationsZgh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

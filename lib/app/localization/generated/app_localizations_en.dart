// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'DarJar';

  @override
  String get siteTitle => 'دارجار - كل ما يهمّ إقامتك في مكان واحد';

  @override
  String get dataLoading => 'Loading data…';

  @override
  String get brandLatin => 'DarJar';

  @override
  String get community => 'Feed';

  @override
  String get directory => 'Services';

  @override
  String get demoResidence => 'Yasmeen Residence';

  @override
  String get selectResidence => 'Select residence';

  @override
  String get residenceSwitcherDescription =>
      'Choose the residence you want to browse and manage now.';

  @override
  String get newResidence => 'New residence';

  @override
  String get newResidenceDescription => 'Create or join a new residence';

  @override
  String get switchingResidence => 'Switching residence…';

  @override
  String get currentResidence => 'Current';

  @override
  String get acceptInvitation => 'Join';

  @override
  String get residenceInvitations => 'New residence invitations';

  @override
  String get residenceContextLoadError =>
      'The account residences could not be loaded.';

  @override
  String residenceDisplayName(String name) {
    return '$name Residence';
  }

  @override
  String get communityDescription =>
      'Residence activity, resident posts, and announcements.';

  @override
  String get shellPreviewDescription =>
      'A preview of the responsive navigation shell. Product functionality arrives in Milestone 2.';

  @override
  String get milestoneTwo => 'Coming in Milestone 2';

  @override
  String get buttons => 'Buttons';

  @override
  String get primaryAction => 'Primary action';

  @override
  String get secondaryAction => 'Secondary action';

  @override
  String get disabledAction => 'Unavailable';

  @override
  String get fields => 'Fields';

  @override
  String get residenceName => 'Residence name';

  @override
  String get residenceNameHint => 'Example: Yasmeen';

  @override
  String get chipsAndBadges => 'Chips and badges';

  @override
  String get all => 'All';

  @override
  String get announcements => 'Announcements';

  @override
  String get newLabel => 'New';

  @override
  String get completedLabel => 'Completed';

  @override
  String get processingLabel => 'Processing';

  @override
  String get cards => 'Cards';

  @override
  String get sampleCardTitle => 'Residence announcement';

  @override
  String get sampleCardDescription =>
      'An example of a simple, clear content card in DarJar.';

  @override
  String get onboardingHeadline => 'Apartment living, all in one place';

  @override
  String get onboardingDescription =>
      'Connect with neighbors, discover trusted local services, and follow residence matters with ease and privacy.';

  @override
  String get onboardingCreateResidence => 'Create your residence';

  @override
  String get onboardingJoinResidence => 'Join your residence';

  @override
  String get onboardingOfferServices => 'Offer your services';

  @override
  String get landingDarjarTitle => 'DarJar';

  @override
  String get landingDarjarDescription =>
      'One organized place for residence news, information, and everyday matters, keeping every resident informed.';

  @override
  String get landingFinanceTitle => 'Residence finances';

  @override
  String get landingFinanceDescription =>
      'A clear view of income, expenses, the current balance, transactions, and supporting documents when available.';

  @override
  String get landingCommunityTitle => 'Feed';

  @override
  String get landingCommunityDescription =>
      'Residence activity, resident posts, and organized communication about shared life.';

  @override
  String get landingServicesTitle => 'Services';

  @override
  String get landingServicesDescription =>
      'Discover useful local services and experiences shared through the DarJar community for everyday residence needs.';

  @override
  String get landingManagementTitle => 'Residence management';

  @override
  String get landingManagementDescription =>
      'Simple tools for organizing apartments, residents, subscriptions, and residence details according to each user’s permissions.';

  @override
  String get landingCtaTitle => 'Bring your residence closer with DarJar';

  @override
  String get landingCtaDescription =>
      'Start now to create your residence or join your neighbors.';

  @override
  String get landingSupport => 'Support and contact';

  @override
  String get landingDeleteAccount => 'Delete account';

  @override
  String get landingSupportDescription =>
      'We’re happy to help and answer your questions by email.';

  @override
  String get landingSupportEmailAction => 'Send an email';

  @override
  String get landingLearnMore => 'Learn more';

  @override
  String get getStarted => 'Get started';

  @override
  String get back => 'Back';

  @override
  String get residenceSetupTitle => 'How would you like to start?';

  @override
  String get residenceSetupDescription =>
      'Join your residence, create one for your neighbors, or add your services to the city directory.';

  @override
  String get residenceSetupSignedInAs => 'You\'re signed in with';

  @override
  String get joinMyResidence => 'Join my residence';

  @override
  String get joinMyResidenceDescription =>
      'Find your residence using the code you received.';

  @override
  String get createNewResidence => 'Create a new residence';

  @override
  String get createNewResidenceDescription =>
      'Add your residence and start inviting your neighbors.';

  @override
  String get createResidenceFormDescription =>
      'Enter the residence details and your basic information to continue.';

  @override
  String get yourInformation => 'Your information';

  @override
  String get setupChecklistTitle => 'Let’s set up your residence!';

  @override
  String get setupChecklistDescription =>
      'Set up your residence at your own pace and invite your neighbors to join.';

  @override
  String get setupChecklistCreateResidence => 'Create the residence';

  @override
  String get setupChecklistSetFloorCount => 'Set the number of floors';

  @override
  String get setupChecklistAddApartments => 'Add apartments';

  @override
  String get setupChecklistInviteNeighbors => 'Invite neighbors';

  @override
  String get setupChecklistHide => 'Hide this card';

  @override
  String get setupChecklistHiddenNotificationTitle => 'Setup card hidden';

  @override
  String get setupChecklistHiddenNotificationBody =>
      'Tap here to show it again in the feed.';

  @override
  String setupChecklistProgress(int completed, int total) {
    return '$completed of $total steps';
  }

  @override
  String get createResidence => 'Create residence';

  @override
  String get joinResidence => 'Join residence';

  @override
  String get city => 'City';

  @override
  String get cityHint => 'Example: Casablanca';

  @override
  String get citySelectHint => 'Select a city';

  @override
  String get cityPickerTitle => 'Choose a city';

  @override
  String get citySearchLabel => 'Search for a city';

  @override
  String get citySearchHint => 'Type a city name, for example: Casablanca';

  @override
  String get citySearchPrompt => 'Start typing a city name to see results.';

  @override
  String get citySearchNoResults =>
      'We could not find a city with that name. Try another name.';

  @override
  String get cityCasablanca => 'Casablanca';

  @override
  String get cityRabat => 'Rabat';

  @override
  String get cityMarrakesh => 'Marrakesh';

  @override
  String get cityTangier => 'Tangier';

  @override
  String get cityAgadir => 'Agadir';

  @override
  String get cityFes => 'Fes';

  @override
  String get unit => 'Unit';

  @override
  String get unitHint => 'Example: Building B, apartment 12';

  @override
  String get invitationCode => 'Invitation code';

  @override
  String get invitationCodeHint => 'Example: 48273165';

  @override
  String get createAndContinue => 'Create and continue';

  @override
  String get joinAndContinue => 'Join and continue';

  @override
  String get residenceAddressHint => 'Example: 12 Yasmeen Street, Maarif';

  @override
  String get countryCode => 'Country code';

  @override
  String get countryCodePickerTitle => 'Choose a country code';

  @override
  String get countryGroupArab => 'Arab countries';

  @override
  String get countryGroupEurope => 'Europe';

  @override
  String get countryGroupNorthAmerica => 'North America';

  @override
  String get countryMorocco => 'Morocco';

  @override
  String get countryAlgeria => 'Algeria';

  @override
  String get countryTunisia => 'Tunisia';

  @override
  String get countryFrance => 'France';

  @override
  String get countrySpain => 'Spain';

  @override
  String get countryUnitedStatesCanada => 'United States and Canada';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get phoneNumberHint => 'Example: 06 12 34 56 78';

  @override
  String get localPhoneNumberHint => 'Example: 6 12 34 56 78';

  @override
  String get firstName => 'First name';

  @override
  String get firstNameHint => 'Enter your first name';

  @override
  String get lastName => 'Last name';

  @override
  String get lastNameHint => 'Enter your last name';

  @override
  String get lastNamePrivacyHint =>
      'Your last name is not shown to other residents.';

  @override
  String get joinPhoneDescription =>
      'Enter your phone number to check whether it is linked to a residence.';

  @override
  String get verificationCodeNotice =>
      'A verification code will be sent to your phone number.';

  @override
  String get verificationCode => 'Verification code';

  @override
  String get verificationCodeHint => 'Enter any code for testing for now';

  @override
  String get verify => 'Verify';

  @override
  String get phoneNotRegisteredTitle =>
      'This number is not registered in any residence';

  @override
  String get phoneNotRegisteredDescription =>
      'If you received an invitation link, please tap it to join the residence.';

  @override
  String get joinCodeDescription =>
      'Enter the residence code, or tap the invitation link again to fill it automatically.';

  @override
  String get searchResidence => 'Find residence';

  @override
  String get searchingResidence => 'Searching…';

  @override
  String get joinApartmentNumber => 'Apartment number';

  @override
  String get joinApartmentHint => 'Select your apartment';

  @override
  String joinApartmentOption(String number, String building, String floor) {
    return 'Apartment $number · $building · $floor';
  }

  @override
  String get joinNoApartments =>
      'There are no apartments available to select in this residence. Contact its manager.';

  @override
  String get residenceCodeInvalid => 'Enter the 8-digit residence code.';

  @override
  String get residenceCodeNotFound => 'No residence was found with this code';

  @override
  String get residenceCodeNotFoundDescription =>
      'Check the code with the person who sent it to you, then try again.';

  @override
  String get joinRequestsClosed =>
      'Join requests are currently disabled for this residence.';

  @override
  String get sendingJoinRequest => 'Joining…';

  @override
  String get joinRequestSent => 'You joined the residence';

  @override
  String get joinRequestSentDescription =>
      'Your membership is active and you can now access the residence.';

  @override
  String get creatingResidence => 'Creating residence…';

  @override
  String get setupFieldRequired => 'This field is required.';

  @override
  String get setupCompleteRequiredFields =>
      'Complete all residence, first name, and last name fields.';

  @override
  String get setupCompleteJoinFields =>
      'Enter your first and last name, then select your apartment number.';

  @override
  String get setupUnexpectedError =>
      'The operation could not be completed right now. Try again.';

  @override
  String get communityFilterSaved => 'Saved';

  @override
  String get communityFilterUpdates => 'Updates';

  @override
  String get communityFilterEvents => 'Events';

  @override
  String get communityFilterPosts => 'Posts';

  @override
  String get communityFilterFinance => 'Finance';

  @override
  String get communityFilterPolls => 'Polls';

  @override
  String get communityComposerPrompt => 'What would you like to share?';

  @override
  String get communityActionFailed => 'Could not complete the action.';

  @override
  String get communityLoadFailed => 'Could not load the feed.';

  @override
  String get communityPulse => 'Residence pulse';

  @override
  String get communityResidentsStat => 'residents';

  @override
  String get communityInteractionsThisWeek => 'interactions this week';

  @override
  String get communityUpcomingEvents => 'upcoming events';

  @override
  String get communityPrivateTitle => 'Private to your residence';

  @override
  String get communityPrivateDescription =>
      'Be kind, clear, and respect your neighbors’ privacy.';

  @override
  String get communityEmptyCategory => 'No feed items in this category';

  @override
  String get communityShowAll => 'Show all';

  @override
  String get communityLike => 'Like';

  @override
  String get postKindAnnouncement => 'Announcement';

  @override
  String get postKindQuestion => 'Question';

  @override
  String get postKindComplaint => 'Complaint';

  @override
  String get postKindSuggestion => 'Suggestion';

  @override
  String get postKindAlert => 'Alert';

  @override
  String get postKindGeneral => 'Post';

  @override
  String get postKindPoll => 'Poll';

  @override
  String get postKindEvent => 'Event';

  @override
  String get editPost => 'Edit post';

  @override
  String get postEditExpired =>
      'You can only edit a post within 15 minutes of first publishing it.';

  @override
  String get postEditInvalidContent => 'Enter between 1 and 5,000 characters.';

  @override
  String get postEditFailed => 'Could not save your edit. Try again.';

  @override
  String get deletePost => 'Delete post';

  @override
  String get deletePostTitle => 'Delete post?';

  @override
  String get deletePostConfirmation =>
      'Delete this post? It will no longer be visible to residents.';

  @override
  String get reportPost => 'Report post';

  @override
  String get reportPostTitle => 'Reason for reporting';

  @override
  String get reportReasonSpam => 'Spam or repeated content';

  @override
  String get reportReasonHarassment => 'Harassment or abuse';

  @override
  String get reportReasonInappropriate => 'Inappropriate content';

  @override
  String get reportReasonPrivacy => 'Privacy violation';

  @override
  String get reportReasonOther => 'Other reason';

  @override
  String get sendReport => 'Send report';

  @override
  String get reportSent => 'Report sent.';

  @override
  String get reportFailed => 'Could not send the report. Try again.';

  @override
  String communityApartmentLabel(String number) {
    return 'Apartment $number';
  }

  @override
  String get communityRolePresident => 'President';

  @override
  String get communityRoleDeputy => 'Deputy';

  @override
  String get communityRoleTreasurer => 'Treasurer';

  @override
  String get communityRoleModerator => 'Moderator';

  @override
  String get communityRoleTeam => 'DarJar team';

  @override
  String get communityRoleResident => 'Resident';

  @override
  String pollVotes(int count) {
    return '$count votes';
  }

  @override
  String get pollVoteRecorded => 'Vote recorded';

  @override
  String get savePost => 'Save';

  @override
  String get communityFeedDescription =>
      'The latest residence activity, posts, and announcements.';

  @override
  String get newPost => 'New post';

  @override
  String get officialAnnouncement => 'Official announcement';

  @override
  String get createPost => 'Create post';

  @override
  String get createPostDescription =>
      'Share a question or update with neighbors in your residence.';

  @override
  String get postContent => 'Post content';

  @override
  String get publish => 'Publish';

  @override
  String get cancel => 'Cancel';

  @override
  String get directoryPageDescription =>
      'Local services added and recommended by residence members.';

  @override
  String get directorySearchHint => 'Search for a service...';

  @override
  String get addService => 'Add service';

  @override
  String get createService => 'Add a new service';

  @override
  String get editService => 'Edit service';

  @override
  String get createServiceDescription =>
      'Add the provider details so residence members can find the service.';

  @override
  String get serviceName => 'Service provider name';

  @override
  String get serviceNameHint =>
      'Example: Mohamed Electrician or Al Aman Company';

  @override
  String get serviceCategory => 'Main category';

  @override
  String get selectServiceCategory => 'Select a main category';

  @override
  String get serviceSubcategory => 'Service type';

  @override
  String get selectServiceSubcategory => 'Select a service type';

  @override
  String get selectServiceTypesHint =>
      'You can select more than one service type.';

  @override
  String get selectServiceCategoryFirst => 'Select the main category first.';

  @override
  String get serviceDescription => 'Service description (optional)';

  @override
  String get serviceDescriptionHint =>
      'Describe the specialty and services provided';

  @override
  String get servicePhone => 'Service phone number';

  @override
  String get serviceNeighborhood => 'Neighborhood or service area';

  @override
  String get serviceNeighborhoodOptional =>
      'Neighborhood or service area (optional)';

  @override
  String get serviceNeighborhoodHint => 'Example: Maarif';

  @override
  String get saveService => 'Add service';

  @override
  String get servicePhoneAlreadyListed =>
      'A professional profile already uses this phone number.';

  @override
  String get servicePhonePausedListing =>
      'A professional profile uses this phone number, and its owner has temporarily paused their activity.';

  @override
  String get openProfessionalProfile => 'Open professional profile';

  @override
  String get updateService => 'Save changes';

  @override
  String get savingService => 'Adding service…';

  @override
  String get updatingService => 'Saving changes…';

  @override
  String get completeServiceFields =>
      'Complete the required service details and enter a valid phone number.';

  @override
  String get serviceCreated => 'Service added successfully.';

  @override
  String get serviceUpdated => 'Service updated successfully.';

  @override
  String get serviceUpdateFailed =>
      'Could not update the service. Please try again.';

  @override
  String get serviceCreateFailed =>
      'Could not add the service. Check the details and try again.';

  @override
  String get noServicesYet =>
      'No services have been added yet. Be the first to add a trusted service for neighbors.';

  @override
  String get recommendedServicesEmptyHint =>
      'Services most recommended by your residence neighbors will appear here after they share their experiences.';

  @override
  String get topServicesEmptyHint =>
      'Services tried in residences and supported by recommendations will appear here.';

  @override
  String get callFailed => 'A phone call could not be started on this device.';

  @override
  String get nearby => 'Nearby';

  @override
  String get craftspeople => 'Craftspeople';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get cafes => 'Cafés';

  @override
  String get pharmacies => 'Pharmacies';

  @override
  String get nearbyFacilities => 'Facilities';

  @override
  String get recommendedByNeighbors => 'Recommended by your neighbors';

  @override
  String get topRatedCraftspeople => 'Most recommended craftspeople';

  @override
  String get exploreNearby => 'Explore nearby';

  @override
  String get topRatedServices => 'Most recommended services';

  @override
  String get exploreOtherServices => 'Explore other services';

  @override
  String get otherServicesEmptyHint =>
      'Additional services will appear here when available.';

  @override
  String get viewAll => 'View all';

  @override
  String get recommended => 'Recommended';

  @override
  String get recommendedFromResidence =>
      'Recommended by Yasmeen Residence residents';

  @override
  String get searchResults => 'Search results';

  @override
  String get noDirectoryResults =>
      'No matching results. Try another term or category.';

  @override
  String localRecommendations(int count) {
    return '$count recommendations from your neighbors';
  }

  @override
  String get directoryProfileNotFound => 'Directory profile not found.';

  @override
  String get recommendationScore => 'Trust score';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get fromYourResidence => 'From your residence';

  @override
  String get call => 'Call';

  @override
  String get recommend => 'Recommend';

  @override
  String get workedInResidences => 'Residences previously served';

  @override
  String get recentReviews => 'Recent reviews';

  @override
  String get noReviewsYet => 'No written reviews yet.';

  @override
  String get cityProfileTrustNotice =>
      'This is one shared city profile. DarJar highlights recommendations from your residence while preserving trusted work across other residences.';

  @override
  String recommendEntry(String name) {
    return 'Recommend $name';
  }

  @override
  String get recommendationPrompt =>
      'Share your experience to help neighbors make a trusted choice.';

  @override
  String get recommendationHint => 'What stood out about the service?';

  @override
  String get publishRecommendation => 'Publish recommendation';

  @override
  String get recommendationPublished =>
      'Thanks. Your recommendation is now visible to neighbors.';

  @override
  String get recommendationPublishFailed =>
      'Could not publish the recommendation.';

  @override
  String get residencePageDescription =>
      'Everything related to residence management in one place.';

  @override
  String get myAccount => 'My account';

  @override
  String get residenceFinances => 'Residence finances';

  @override
  String get residenceFinancesDescription =>
      'A clear view of residence income, expenses, and how the shared budget is used.';

  @override
  String get totalIncome => 'Income this year';

  @override
  String get totalExpenses => 'Expenses this year';

  @override
  String get currentBalance => 'Current balance';

  @override
  String get collectionRate => 'Collection rate';

  @override
  String get expenseBreakdown => 'Expense breakdown';

  @override
  String get recentExpenses => 'Recent expenses';

  @override
  String get viewAllTransactions => 'View all transactions';

  @override
  String get financeTransactions => 'Financial transactions';

  @override
  String get financeTransactionsDescription =>
      'A detailed record of residence income and expenses for the selected period.';

  @override
  String get selectPeriod => 'Select date range';

  @override
  String periodFromTo(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get periodIncome => 'Period income';

  @override
  String get periodExpenses => 'Period expenses';

  @override
  String get noTransactionsInPeriod =>
      'No transactions in the selected period.';

  @override
  String get viewFinanceDetails => 'View residence finance details';

  @override
  String get currency => 'MAD';

  @override
  String get supportingDocument => 'Attachment';

  @override
  String get noSupportingDocument => 'No document attached';

  @override
  String get attachSupportingDocument => 'Attach document (optional)';

  @override
  String get attachmentHint =>
      'Attach an invoice, receipt, or any document supporting this transaction.';

  @override
  String get replaceAttachment => 'Replace attachment';

  @override
  String get attachmentInvalid =>
      'The file could not be attached. Select a PDF or image up to 15 MB.';

  @override
  String get viewAttachment => 'View attachment';

  @override
  String get expenseCategoryMaintenance => 'Maintenance and repairs';

  @override
  String get expenseCategoryUtilities => 'Water and electricity';

  @override
  String get expenseCategoryCleaning => 'Cleaning';

  @override
  String get expenseCategorySecurity => 'Security';

  @override
  String get expenseCategoryCustom => 'Custom expense';

  @override
  String get financeManagement => 'Residence finance management';

  @override
  String get financeManagementDescription =>
      'Record other income and expenses, and review subscription income added automatically.';

  @override
  String get manageFinanceDescription =>
      'Record residence income and expenses and track its balance.';

  @override
  String get addFinancialTransaction => 'Add transaction';

  @override
  String get addIncome => 'Add other income';

  @override
  String get addExpense => 'Add expense';

  @override
  String get transactionType => 'Transaction type';

  @override
  String get transactionName => 'Transaction name';

  @override
  String get transactionAmount => 'Amount';

  @override
  String get transactionDate => 'Transaction date';

  @override
  String get transactionNote => 'Optional note';

  @override
  String get expenseCategory => 'Expense category';

  @override
  String get saveTransaction => 'Save transaction';

  @override
  String get financeTransactionSaved =>
      'The financial transaction was recorded.';

  @override
  String get financeTransactionUpdated =>
      'The financial transaction was updated.';

  @override
  String get financeTransactionDeleted =>
      'The financial transaction was deleted.';

  @override
  String get financeInvalidData =>
      'Enter a name and valid amount, and select an expense category when needed.';

  @override
  String get financeLoadError =>
      'Residence finance data could not be loaded. Try again.';

  @override
  String get noFinancialTransactions =>
      'No financial transactions have been recorded.';

  @override
  String get noExpensesRecorded => 'No expenses have been recorded this year.';

  @override
  String get manualTransaction => 'Manual transaction';

  @override
  String get duesIncome => 'Subscription income';

  @override
  String duesIncomeForApartment(String apartment, String period) {
    return 'Apartment $apartment subscription for $period';
  }

  @override
  String duesIncomeForApartmentRange(
    String apartment,
    String start,
    String end,
  ) {
    return 'Apartment $apartment subscription from $start to $end';
  }

  @override
  String get editFinancialTransaction => 'Edit financial transaction';

  @override
  String get deleteFinancialTransaction => 'Delete financial transaction';

  @override
  String confirmDeleteFinancialTransaction(String name) {
    return 'Delete “$name”? This action cannot be undone.';
  }

  @override
  String get financeTrackingNotice =>
      'DarJar only tracks money and does not receive or process payments.';

  @override
  String get financeAutomaticDuesNotice =>
      'Subscription payments are added automatically from dues management and cannot be edited here.';

  @override
  String get openingBalanceMissingTitle =>
      'Opening balance has not been entered';

  @override
  String get openingBalanceMissingDescription =>
      'Enter the funds held by the residence when DarJar tracking began so the current balance is accurate.';

  @override
  String get enterOpeningBalance => 'Enter opening balance';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get openingBalanceDescription =>
      'This opening adjustment affects the current balance but is not counted as income.';

  @override
  String get openingBalanceAmount => 'Funds on hand';

  @override
  String get openingBalanceDate => 'Balance date';

  @override
  String get openingBalanceZeroHint =>
      'Enter zero if the residence had no prior balance.';

  @override
  String get saveOpeningBalance => 'Save opening balance';

  @override
  String get openingBalanceSaved => 'Opening balance saved.';

  @override
  String get deleteOpeningBalance => 'Delete opening balance';

  @override
  String get confirmDeleteOpeningBalance =>
      'Delete the opening balance? The current balance will be recalculated, and this action cannot be undone.';

  @override
  String get openingBalanceDeleted => 'Opening balance deleted.';

  @override
  String get openingSettlement => 'Opening adjustment';

  @override
  String get duesStatus => 'Dues status';

  @override
  String get duesDescription => 'Review manually updated records.';

  @override
  String get managementInformation => 'Management information';

  @override
  String get managementPresidentVacantTitle =>
      'This residence does not have a president yet';

  @override
  String get managementSettingsDescription =>
      'Residence president and bank account details.';

  @override
  String get managementDescription => 'Contact and bank transfer information.';

  @override
  String get documents => 'Documents';

  @override
  String get documentsDescription =>
      'Administrative documents for the residence.';

  @override
  String get documentsPageDescription =>
      'Administrative documents for the residence.';

  @override
  String get administrativeDocuments => 'Administrative documents';

  @override
  String get administrativeDocumentsDescription =>
      'Official documents uploaded by residence management.';

  @override
  String get viewAllDocuments => 'View all documents';

  @override
  String get noDocuments =>
      'No documents have been added to this residence yet.';

  @override
  String get documentsLoadError => 'Documents could not be loaded. Try again.';

  @override
  String get pdfDocument => 'PDF';

  @override
  String get imageDocument => 'Image';

  @override
  String get documentOpenError => 'This document could not be opened.';

  @override
  String get downloadDocument => 'Download document';

  @override
  String get documentDownloaded => 'The document was downloaded.';

  @override
  String get documentDownloadError =>
      'The document could not be downloaded. Try again.';

  @override
  String get documentsManagement => 'Document management';

  @override
  String get documentsManagementDescription =>
      'Upload official documents and edit their titles or delete them.';

  @override
  String get documentsUploadNotice =>
      'Documents are visible to all active residents in this residence. Accepted types are PDF, JPEG, PNG, and WebP, up to 15 MB.';

  @override
  String get documentsPermissionDenied =>
      'You do not have permission to manage this residence\'s documents.';

  @override
  String get uploadDocument => 'Upload document';

  @override
  String get documentUploading => 'Uploading document…';

  @override
  String documentUploadInProgress(String title) {
    return 'Uploading “$title”';
  }

  @override
  String documentUploadProgress(int percentage) {
    return '$percentage% uploaded';
  }

  @override
  String get documentTitle => 'Document title';

  @override
  String get selectDocumentFile => 'Select an image or PDF';

  @override
  String get documentFormRequired => 'Enter a title and select a file.';

  @override
  String get documentTooLarge => 'The document must not exceed 15 MB.';

  @override
  String get documentUnsupportedType =>
      'Unsupported type. Select a PDF, JPEG, PNG, or WebP file.';

  @override
  String get documentUploaded => 'Document uploaded successfully.';

  @override
  String get documentUploadError =>
      'The document could not be uploaded. Try again.';

  @override
  String get editDocument => 'Edit document';

  @override
  String get documentUpdated => 'Document title updated.';

  @override
  String get documentUpdateError => 'The document could not be updated.';

  @override
  String get deleteDocument => 'Delete document';

  @override
  String confirmDeleteDocument(String title) {
    return 'Delete “$title”? This action cannot be undone.';
  }

  @override
  String get documentDeleted => 'Document deleted.';

  @override
  String get documentDeleteError => 'The document could not be deleted.';

  @override
  String get duesPageDescription =>
      'A simple view of residence dues recorded by management.';

  @override
  String get manualDuesNotice =>
      'DarJar does not collect money. Payment happens outside the app and management updates the status manually.';

  @override
  String get duesManagement => 'Dues management';

  @override
  String get duesManagementDescription =>
      'Generate monthly apartment dues and record manual payments.';

  @override
  String get duesCurrentMonth => 'Current month dues';

  @override
  String get duesGeneratedNotice =>
      'Missing months are generated automatically at the current subscription amount, and prepaid months keep that same amount.';

  @override
  String get duesApartmentsSummary => 'Apartment subscriptions summary';

  @override
  String duesOutstandingPeriods(int count) {
    return 'Unpaid months: $count';
  }

  @override
  String get duesShareReminderAction => 'Share notice';

  @override
  String get duesShareReminderTitle => 'Share overdue notice';

  @override
  String get duesShareReminderDescription =>
      'Review and edit the administrative notice before sharing it on WhatsApp.';

  @override
  String get duesShareReminderMessageLabel => 'Notice message';

  @override
  String get duesShareReminderPeriodsSeparator => ', ';

  @override
  String duesShareReminderMessage(
    String residence,
    String apartment,
    String periods,
    String amount,
    String currency,
    String noticeDate,
  ) {
    return '🏢 *$residence*\n*Overdue residence dues notice*\n────────────\n\n*Apartment:* $apartment\n*Relevant period:* $periods\n*Remaining amount:* $amount $currency\n*Notice date:* $noticeDate\n\nPlease note that the residence dues shown above are still recorded as unpaid. Contact the residence management to settle the balance, or let them know if payment has already been made.\n\nKind regards,\n*$residence Management*\n\n_Administrative notice prepared using the Darjar app._';
  }

  @override
  String get duesAllPeriodsPaid => 'All months are paid';

  @override
  String duesPeriodDetailsFor(String number) {
    return 'Subscription details for apartment $number';
  }

  @override
  String get duesSelectApartment => 'Select apartment';

  @override
  String get duesSelectApartmentError => 'Select an apartment first.';

  @override
  String get duesPaymentDistribution =>
      'The amount will be applied automatically to the oldest unpaid months first.';

  @override
  String duesAdvancePaymentHint(String amount) {
    return 'After settling all dues, complete future months can be prepaid at $amount MAD per month.';
  }

  @override
  String get duesNoApartment =>
      'Your account is not linked to an apartment yet. Contact residence management.';

  @override
  String get duesNoApartmentForManager =>
      'Your account is not linked to an apartment yet. Assign your apartment on the Administration page.';

  @override
  String get duesNoRecords =>
      'No dues have been recorded for this apartment yet.';

  @override
  String get duesNoApartments =>
      'Add apartments first to generate monthly dues.';

  @override
  String duesApartment(String number) {
    return 'Apartment $number';
  }

  @override
  String duesPeriod(String period) {
    return '$period dues';
  }

  @override
  String get duesExpected => 'Expected amount';

  @override
  String get duesCollected => 'Collected amount';

  @override
  String get duesRemaining => 'Remaining amount';

  @override
  String get duesDebitBalance => 'Debit balance';

  @override
  String get duesCreditBalance => 'Credit balance';

  @override
  String get duesPrepaidMonths => 'Prepaid months';

  @override
  String get duesAmountDue => 'Amount due';

  @override
  String get duesAmountPaid => 'Amount paid';

  @override
  String get duesPaymentHistory => 'Payment history';

  @override
  String get showMore => 'Show more';

  @override
  String get duesNoPayments => 'No payment has been recorded yet.';

  @override
  String get duesStatusUnpaid => 'Unpaid';

  @override
  String get duesStatusPartial => 'Partially paid';

  @override
  String get duesStatusPaid => 'Paid';

  @override
  String get duesRecordPayment => 'Record payment';

  @override
  String duesRecordPaymentFor(String number) {
    return 'Record payment for apartment $number';
  }

  @override
  String get duesPaymentAmount => 'Amount paid';

  @override
  String get duesPaymentDate => 'Payment date';

  @override
  String get duesPaymentNote => 'Optional note';

  @override
  String get duesSavePayment => 'Save payment';

  @override
  String get duesPaymentSaved => 'Payment recorded successfully.';

  @override
  String get duesShareReceipt => 'Share receipt';

  @override
  String get duesDeletePayment => 'Delete payment';

  @override
  String duesConfirmDeletePayment(String number, String amount) {
    return 'Delete the $amount MAD payment for apartment $number? The subscription history will be recalculated and this cannot be undone.';
  }

  @override
  String get duesPaymentDeleted =>
      'Payment deleted and subscriptions recalculated.';

  @override
  String get duesPaymentDeleteError =>
      'The payment could not be deleted. Try again.';

  @override
  String get duesInvalidPayment =>
      'Enter a valid amount. Any advance portion must equal one or more complete monthly subscriptions.';

  @override
  String get duesLoadError => 'Dues data could not be loaded. Try again.';

  @override
  String duesRecordedOn(String date) {
    return 'Recorded on $date';
  }

  @override
  String get managementPageDescription =>
      'Residence management details and available contact methods.';

  @override
  String get residenceBuildingCount => 'Buildings';

  @override
  String get residenceApartmentCount => 'Apartments';

  @override
  String get residenceConstructionYear => 'Construction year';

  @override
  String get residenceResidents => 'Residence residents';

  @override
  String get residenceResidentsDescription =>
      'Meet your neighbors and see where they live in the residence.';

  @override
  String get residenceDelete => 'Delete residence';

  @override
  String get residenceDeleteDescription =>
      'Delete residence data and invalidate invitations';

  @override
  String get residenceDeleteConfirmation =>
      'Permanently delete this residence? All its data will be deleted and any invitations will be invalidated.';

  @override
  String get residenceDeleting => 'Deleting residence…';

  @override
  String get residenceDeleted => 'Residence deleted.';

  @override
  String get residenceDeleteBlocked =>
      'Another resident has joined this residence, so it can no longer be deleted.';

  @override
  String get residenceDeleteError =>
      'Could not finish deleting the residence. Try again.';

  @override
  String get residenceLeave => 'Leave residence';

  @override
  String get residenceLeaving => 'Leaving residence…';

  @override
  String get residenceLeaveConfirmation =>
      'Are you sure you want to leave this residence? You\'ll lose access to its content and information. All apartment data and payment history will be kept.';

  @override
  String get residenceLeaveBlockedTitle => 'You can\'t leave the residence';

  @override
  String get residenceLeaveBlockedMessage =>
      'You can\'t leave the residence while you have administrative permissions. Please give up those permissions before leaving.';

  @override
  String get residenceLeaveBlockedAcknowledge => 'OK';

  @override
  String get residenceLeaveError =>
      'Couldn\'t leave the residence. Please try again.';

  @override
  String get residenceNoResidents =>
      'No residents have been registered in this residence yet.';

  @override
  String get residenceResidentsLoadError =>
      'The residence residents could not be loaded. Try again.';

  @override
  String residentApartment(String number) {
    return 'Apartment $number';
  }

  @override
  String get managementCompany => 'Management organization';

  @override
  String get phone => 'Phone';

  @override
  String get officeHours => 'Office hours';

  @override
  String get bankInformation => 'Bank transfer information';

  @override
  String get bank => 'Bank';

  @override
  String get bankName => 'Bank name';

  @override
  String get bankAccount => 'Account number';

  @override
  String get managementBankLoadFailed =>
      'Couldn’t load the residence’s bank details.';

  @override
  String get managementBankAccountMissing =>
      'A bank account number has yet to be added for this residence.';

  @override
  String get managementBankCopyAccount => 'Copy account number';

  @override
  String get managementBankAccountCopied => 'Bank account number copied';

  @override
  String get managementBankCopyFailed =>
      'Couldn’t copy the bank account number.';

  @override
  String get externalTransferNotice =>
      'Transfers happen outside DarJar. The application does not process payments.';

  @override
  String get profile => 'Profile';

  @override
  String get profileResidences => 'Residences';

  @override
  String get profileNoResidences => 'No residences are linked to this account.';

  @override
  String profileApartmentNumber(String number) {
    return 'Apartment $number';
  }

  @override
  String get profileApartmentNotAssigned => 'Apartment not assigned yet';

  @override
  String get profileNameRequired => 'Enter your first and last name.';

  @override
  String get profileSaved => 'Account information saved.';

  @override
  String get profileSaving => 'Saving…';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmationTitle => 'Sign out?';

  @override
  String get signOutConfirmationDescription =>
      'You will need to sign in again to access your account and residences.';

  @override
  String get signingOut => 'Signing out…';

  @override
  String get signOutFailed => 'Could not sign out. Try again.';

  @override
  String get resetResidence => 'Reset residence';

  @override
  String get resetResidenceDescription =>
      'Restore the residence to its initial state';

  @override
  String get resetResidenceConfirmationTitle => 'Reset residence?';

  @override
  String get resetResidenceConfirmationDescription =>
      'Residents, apartments, dues, transactions, and documents will be removed, and all posts will be archived. This action cannot be undone.';

  @override
  String get resetResidenceSendCode => 'Send confirmation code';

  @override
  String get resetResidenceCodeTitle => 'Confirm your phone number';

  @override
  String get resetResidenceCodeDescription =>
      'We sent an SMS code to your number. Enter it to confirm the residence reset.';

  @override
  String get resetResidenceCodeHint => 'Confirmation code';

  @override
  String get resetResidenceConfirm => 'Confirm and reset';

  @override
  String get resetResidenceSendingCode => 'Sending code…';

  @override
  String get resetResidenceInProgress => 'Resetting residence…';

  @override
  String get resetResidenceSuccess =>
      'The residence was restored to its initial state.';

  @override
  String get resetResidenceFailed =>
      'Could not reset the residence. Try again.';

  @override
  String get resetResidenceInvalidCode => 'The confirmation code is incorrect.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get aboutApp => 'About the app';

  @override
  String get aboutAppInstagram => 'Instagram';

  @override
  String get aboutAppDescription =>
      'A digital platform that helps residence neighbors connect and follow shared residence matters.';

  @override
  String get appVersion => 'Version';

  @override
  String get appRevision => 'Revision';

  @override
  String get appPublisher => 'Publisher';

  @override
  String get appCopyright => 'All rights reserved © 2026 Raqmain®';

  @override
  String get notAvailable => 'Not available';

  @override
  String get privacyPolicyIntroduction =>
      'Raqmain respects your privacy. This policy explains how the DarJar application collects, uses, and protects your data when you use its services.';

  @override
  String get privacyPolicyLastUpdated => 'Last updated: August 9, 2026';

  @override
  String get privacyPolicyDataTitle => 'Data we collect';

  @override
  String get privacyPolicyDataBody =>
      'We may collect account information such as your name, phone number, and profile photo; residence, apartment, and membership details; content you add such as posts, documents, and manually recorded transactions; and technical data needed to operate the app, diagnose errors, and deliver notifications. DarJar does not hold your money or process payments.';

  @override
  String get privacyPolicyUseTitle => 'How we use data';

  @override
  String get privacyPolicyUseBody =>
      'We use data to create and verify your account, connect you to your residence, provide communication and management features, show authorized information to residence members, send alerts, protect the service and prevent misuse, and improve performance and user experience.';

  @override
  String get privacyPolicySharingTitle => 'Data sharing';

  @override
  String get privacyPolicySharingBody =>
      'Residence information is shared only with authorized members according to each user\'s role. We may use trusted providers for hosting, authentication, storage, notifications, and messaging, to the extent needed to provide the service. We do not sell personal data or share it for advertising, and may disclose it when required by law or to protect rights and safety.';

  @override
  String get privacyPolicyRetentionTitle => 'Data retention';

  @override
  String get privacyPolicyRetentionBody =>
      'We retain data while your account or membership is active, or as needed to provide the service, meet legal obligations, and resolve disputes. Backup copies may remain for a limited period before secure deletion.';

  @override
  String get privacyPolicySecurityTitle => 'Data security';

  @override
  String get privacyPolicySecurityBody =>
      'We apply reasonable technical and organizational safeguards against unauthorized access, alteration, or loss. No electronic transmission or storage method is completely secure, so you should also protect your device and verification code.';

  @override
  String get privacyPolicyRightsTitle => 'Your rights and choices';

  @override
  String get privacyPolicyRightsBody =>
      'You may review and correct account data and request access, deletion, restriction, or objection where the law permits. You can disable notifications in your device settings. We may verify your identity before fulfilling a request.';

  @override
  String get privacyPolicyChildrenTitle => 'Children\'s privacy';

  @override
  String get privacyPolicyChildrenBody =>
      'DarJar is not directed to children below the legal age for independently using digital services, and we do not knowingly collect their data without a legal basis or parental consent where required. Contact us if you believe a child provided data inappropriately.';

  @override
  String get privacyPolicyChangesTitle => 'Changes to this policy';

  @override
  String get privacyPolicyChangesBody =>
      'We may update this policy as the service evolves or legal requirements change. We will display the updated version and effective date in the app and provide notice of material changes when appropriate.';

  @override
  String get privacyPolicyContactTitle => 'Contact us';

  @override
  String get privacyPolicyContactBody =>
      'For privacy questions or to exercise your rights, contact Raqmain at support@raqmain.ma. We will review and respond within a reasonable period under applicable law.';

  @override
  String get deleteAccountTitle => 'Delete your DarJar account';

  @override
  String get deleteAccountIntroduction =>
      'You can initiate deletion of your account and its associated personal data directly inside DarJar.';

  @override
  String get deleteAccountRequestTitle => 'What happens next?';

  @override
  String get deleteAccountRequestBody =>
      'After confirmation, your account is immediately hidden from residences and marked as deletion requested. We will permanently delete or anonymize the covered data within 30 days and notify you when processing is complete.';

  @override
  String get deleteAccountRequestAction => 'Request account deletion';

  @override
  String get deleteAccountRequesting => 'Submitting request…';

  @override
  String get deleteAccountConfirmationTitle => 'Request account deletion?';

  @override
  String get deleteAccountConfirmationBody =>
      'Your account will be hidden immediately, you will be signed out, and permanent deletion processing will begin. You will no longer be able to access your account or residences after confirming.';

  @override
  String get deleteAccountConfirmAction => 'Confirm deletion request';

  @override
  String get deleteAccountRequestSuccess =>
      'Your request was received and your account was hidden. We will complete deletion processing within 30 days and notify you when it is complete.';

  @override
  String get deleteAccountRequestFailed =>
      'The deletion request could not be submitted. Try again.';

  @override
  String get deleteAccountSignInRequired =>
      'To start securely, sign in to the account you want to delete, then open this page from Profile.';

  @override
  String get deleteAccountSignInAction => 'Sign in';

  @override
  String get accountDeletionPendingTitle =>
      'Your deletion request is being processed';

  @override
  String get accountDeletionPendingBody =>
      'The account is hidden and can no longer be used. We will complete deletion processing within 30 days and notify you when it is complete.';

  @override
  String get deleteAccountDeletedDataTitle => 'Data covered by the request';

  @override
  String get deleteAccountDeletedDataBody =>
      'The request covers your authentication account, profile, residence memberships, notification tokens, and personal content associated with your account. Content that must remain understandable to other residence members may be anonymized instead of retaining your identity.';

  @override
  String get deleteAccountRetentionTitle => 'Limited retention';

  @override
  String get deleteAccountRetentionBody =>
      'Some records may be retained only when required by law or for security, fraud prevention, dispute resolution, or enforcing our terms. Any retained data is limited to what is necessary and removed when the applicable retention period ends.';

  @override
  String get deleteAccountSafetyNotice =>
      'Your signed-in session and confirmation on this page verify the request. We will not ask you to email a verification code, password, or identity document.';

  @override
  String get edit => 'Edit';

  @override
  String get editProfileName => 'Edit name';

  @override
  String get editProfileNameDescription =>
      'Update the name shown to neighbors in your residences.';

  @override
  String get profileRolePresident => 'President';

  @override
  String get profileRoleDeputy => 'Deputy';

  @override
  String get profileRoleTreasurer => 'Treasurer';

  @override
  String get profileRoleResident => 'Resident';

  @override
  String get residenceAdministration => 'Management';

  @override
  String get residenceAdministrationDescription =>
      'Residence management tools for the president and authorized people.';

  @override
  String get residenceAwaitingPresidentTitle =>
      'Your residence is waiting for a president';

  @override
  String residenceAwaitingPresidentDescription(String appointmentLink) {
    return 'You can start by adding apartments and residents and inviting your neighbors. To enable the remaining management and finance tools, you must $appointmentLink.';
  }

  @override
  String get residencePresidentAppointmentLink =>
      'appoint a residence president';

  @override
  String get appointResidencePresident => 'Appoint a residence president';

  @override
  String get residencePresidentTitle => 'Residence president';

  @override
  String get residencePresidentVacant =>
      'This residence does not have a president yet.';

  @override
  String get residencePresidentVacantDescription =>
      'You can appoint yourself or choose a resident who has joined to manage the residence.';

  @override
  String get residencePresidentAppoint => 'Appoint president';

  @override
  String get residencePresidentChoose => 'Choose a residence president';

  @override
  String get residencePresidentYou => 'You';

  @override
  String get residencePresidentSearch => 'Search by resident name';

  @override
  String get residencePresidentNoResults => 'No residents match this name.';

  @override
  String get residencePresidentAppointSelf => 'Appoint myself as president';

  @override
  String get residencePresidentMissingResident =>
      'Can’t find the person you’re looking for?';

  @override
  String get residencePresidentInviteResident => 'Invite residents';

  @override
  String get residencePresidentContinue => 'Continue';

  @override
  String get residencePresidentAssumeTitle => 'Become residence president';

  @override
  String get residencePresidentAssumeDescription =>
      'You’ll become president of this residence and gain permission to manage its administration and finances.';

  @override
  String get residencePresidentAssume => 'Become president';

  @override
  String residencePresidentAppointConfirmation(String name) {
    return '$name will become president of this residence and gain permission to manage its administration and finances.';
  }

  @override
  String get residencePresidentConfirmAppointment => 'Confirm appointment';

  @override
  String get residencePresidentDuties =>
      'The residence president manages administration and finances through DarJar.';

  @override
  String get residencePresidentChange => 'Change president';

  @override
  String get residencePresidentCurrent => 'Current president';

  @override
  String residencePresidentChangeConfirmation(
    String previousName,
    String newName,
  ) {
    return 'The presidency will transfer from $previousName to $newName. $newName will gain presidential permissions, and $previousName will lose them.';
  }

  @override
  String get residencePresidentConfirmChange => 'Confirm change';

  @override
  String get residencePresidentAppointed =>
      'The residence president was appointed.';

  @override
  String get residencePresidentChanged =>
      'The residence president was changed.';

  @override
  String get residencePresidentProfileUnavailable =>
      'The residence president’s profile is temporarily unavailable.';

  @override
  String get residencePresidentLoadFailed =>
      'Couldn’t load the residence president and residents.';

  @override
  String get residencePresidentSaveFailed =>
      'Couldn’t save the appointment. Try again.';

  @override
  String get residencePresidentSelectionExpired =>
      'The appointment couldn’t be completed. Permissions, membership, or the current president may have changed.';

  @override
  String get appActivityResidencePresidentAppointed =>
      'Residence president appointed';

  @override
  String get appActivityResidencePresidentChanged =>
      'Residence president changed';

  @override
  String get apartmentsAndResidents => 'Apartments and residents';

  @override
  String get residenceSettings => 'Residence settings';

  @override
  String get apartments => 'Apartments and residents';

  @override
  String get apartmentsManagementDescription =>
      'Manage apartments and resident assignments';

  @override
  String get projects => 'Projects';

  @override
  String get projectsManagementDescription =>
      'Exceptional projects, maintenance projects';

  @override
  String get residenceManagementDescription =>
      'Residence structure, residence information, dues amount';

  @override
  String get email => 'Email';

  @override
  String get residence => 'Residence';

  @override
  String get settings => 'Settings';

  @override
  String get appActivityLog => 'App activity';

  @override
  String get appActivityDenied => 'This page is for app developers.';

  @override
  String get appActivityLoadMore => 'Show older events';

  @override
  String get appActivityEmpty => 'There are no events yet.';

  @override
  String get appActivityLoadFailed => 'Could not load activity.';

  @override
  String get appActivityAccountCreated => 'Account created';

  @override
  String get appActivityResidenceCreated => 'Residence created';

  @override
  String get appActivityResidentJoined => 'Resident joined';

  @override
  String get appActivityFirstPost => 'First post published in residence';

  @override
  String get appActivityAccountDeletionRequested =>
      'Account deletion requested';

  @override
  String get appActivityAccountDeleted => 'Account deleted';

  @override
  String get appActivityResidenceDeleted => 'Residence deleted';

  @override
  String get appActivityOpenResidence => 'Open residence for support';

  @override
  String get appActivitySupportMode => 'Support mode';

  @override
  String get appActivityExitSupport => 'Exit support';

  @override
  String get appActivitySupportFailed =>
      'Could not open the residence in support mode.';

  @override
  String get appActivityResidenceId => 'Residence ID';

  @override
  String get appActivityResidentName => 'Resident name';

  @override
  String get generalSettings => 'General settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceDescription =>
      'Choose your preferred appearance or follow your device setting.';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get professionalSettings => 'Professional settings';

  @override
  String get professionalAccountDescription =>
      'To manage multiple residences, please switch to a professional account.';

  @override
  String get switchToProfessionalAccount => 'Switch to a professional account';

  @override
  String get replayOnboarding => 'Replay onboarding';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get arabic => 'Arabic';

  @override
  String get amazigh => 'Amazigh';

  @override
  String get english => 'English';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllNotificationsRead => 'Mark all as read';

  @override
  String get noNotifications => 'There are no notifications right now.';

  @override
  String get notificationsLoadError => 'Notifications could not be loaded.';

  @override
  String get residentJoinedNotificationTitle => 'New resident';

  @override
  String residentJoinedNotificationBody(String resident) {
    return '$resident joined the residence.';
  }

  @override
  String get newPostNotificationTitle => 'New post';

  @override
  String newPostNotificationBody(String author) {
    return '$author added a new post.';
  }

  @override
  String get postLikedNotificationTitle => 'New like';

  @override
  String postLikedNotificationBody(String actor) {
    return '$actor liked your post.';
  }

  @override
  String get postCommentedNotificationTitle => 'New comment';

  @override
  String postCommentedNotificationBody(String actor) {
    return '$actor commented on your post.';
  }

  @override
  String get duesOverdueNotificationTitle => 'Overdue dues';

  @override
  String duesOverdueNotificationBody(String period) {
    return 'Dues for $period are overdue.';
  }

  @override
  String get budgetChangedNotificationTitle => 'Budget update';

  @override
  String get budgetChangedNotificationBody =>
      'The residence budget was updated.';

  @override
  String get duesMarkedPaidNotificationTitle =>
      'Your dues payment was recorded';

  @override
  String duesMarkedPaidNotificationBody(String period) {
    return 'Your dues for $period were recorded as paid.';
  }

  @override
  String get waterInterruptionNotificationTitle =>
      'Scheduled water interruption';

  @override
  String get waterInterruptionNotificationBody =>
      'Water will be off tomorrow from 6 to 10 AM for maintenance.';

  @override
  String get duesReminderNotificationTitle => 'Residence dues reminder';

  @override
  String get duesReminderNotificationBody =>
      'Please review this month\'s dues status on the residence page.';

  @override
  String get maintenanceNotificationTitle => 'Elevator maintenance';

  @override
  String get maintenanceNotificationBody =>
      'Elevator maintenance is complete and it is available for use.';

  @override
  String get notificationTimeNow => 'Now';

  @override
  String notificationTimeMinutes(int minutes) {
    return '$minutes min ago';
  }

  @override
  String notificationTimeHours(int hours) {
    return '$hours hr ago';
  }

  @override
  String get notificationTimeYesterday => 'Yesterday';

  @override
  String notificationTimeDays(int days) {
    return '$days days ago';
  }

  @override
  String get communityNotifications => 'Feed notifications';

  @override
  String get residenceNotifications => 'Residence notifications';

  @override
  String get importantNotifications => 'Important notifications';

  @override
  String get paymentRecordedNotificationTitle => 'Your payment was recorded';

  @override
  String paymentRecordedNotificationBody(String amount) {
    return 'A payment of $amount MAD was recorded.';
  }

  @override
  String overdueDuesNotification(String period) {
    return 'Dues for $period are overdue';
  }

  @override
  String get membershipApprovedNotification =>
      'The president approved your request to join the residence';

  @override
  String get residenceCreatedNotification => 'Your residence was created';

  @override
  String get residenceSettingsPageDescription =>
      'Manage residence information, structure, and subscriptions.';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get residenceInformation => 'Residence information';

  @override
  String get residenceInformationDescription =>
      'Core information visible to residence members.';

  @override
  String get residenceId => 'Residence ID';

  @override
  String get copy => 'Copy';

  @override
  String get residenceIdCopied => 'Residence ID copied.';

  @override
  String get residenceImage => 'Residence image or logo';

  @override
  String get squareImageRecommended =>
      'A square image is recommended for the best display.';

  @override
  String get addImage => 'Add image';

  @override
  String get changeImage => 'Change image';

  @override
  String get removeImage => 'Remove image';

  @override
  String get imageProcessingFailed =>
      'The image could not be selected or processed. Choose a JPG, PNG, or WebP under 8MB.';

  @override
  String get imageUploadFailed =>
      'The image could not be uploaded. Check your connection and permissions, then try again.';

  @override
  String get profileImageSaved => 'Profile photo updated.';

  @override
  String get profileImageRemoved => 'Profile photo removed.';

  @override
  String get address => 'Address';

  @override
  String get establishmentYear => 'Establishment year';

  @override
  String get residenceStructure => 'Residence structure';

  @override
  String get residenceStructureDescription =>
      'Create residence buildings and set a name and the number of floors above ground for each one.';

  @override
  String get buildings => 'Buildings';

  @override
  String get floors => 'Floors';

  @override
  String get manageStructure => 'Manage structure';

  @override
  String get buildingName => 'Building name';

  @override
  String get buildingNameHint => 'Example: Wing A';

  @override
  String get floorCount => 'Floors above ground';

  @override
  String get decreaseFloorCount => 'Decrease floor count';

  @override
  String get increaseFloorCount => 'Increase floor count';

  @override
  String buildingFloorCount(int count) {
    return 'Floors above ground: $count';
  }

  @override
  String get addBuilding => 'Add building';

  @override
  String get editBuilding => 'Edit building';

  @override
  String get deleteBuilding => 'Delete building';

  @override
  String get atLeastOneBuilding =>
      'A residence must have at least one building.';

  @override
  String get checkBuildingFields =>
      'Enter a building name and a valid number of floors.';

  @override
  String get structureContainsApartments =>
      'A building or floor containing apartments cannot be removed. Delete its apartments first.';

  @override
  String confirmDeleteBuilding(String name) {
    return 'Delete $name from the residence structure?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get subscription => 'Subscription';

  @override
  String get subscriptionDescription =>
      'Set the default subscription amount for residents.';

  @override
  String get defaultSubscription => 'Default subscription';

  @override
  String get monthly => 'Monthly';

  @override
  String get amount => 'Amount';

  @override
  String get joiningResidence => 'Joining the residence';

  @override
  String get joiningResidenceDescription =>
      'Share the invitation and control new resident requests.';

  @override
  String get permanentInvitationLink => 'Permanent invitation link';

  @override
  String get copyLink => 'Copy link';

  @override
  String get showQrCode => 'Show QR code';

  @override
  String get hideQrCode => 'Hide QR code';

  @override
  String get invitationQrCode => 'Residence invitation QR code';

  @override
  String get close => 'Close';

  @override
  String get scanToJoin => 'Scan to join';

  @override
  String get allowJoinRequests => 'Allow new join requests';

  @override
  String get joinRequestsEnabledDescription =>
      'New residents can submit a request to join.';

  @override
  String get joinRequestsDisabledDescription =>
      'New join requests are currently paused.';

  @override
  String get invitationExplorationNotice =>
      'The link remains valid for exploring the residence on the web, but a new join request cannot be submitted.';

  @override
  String get invitationLinkCopied => 'Invitation link copied.';

  @override
  String get residenceSettingsSaved => 'Residence settings saved.';

  @override
  String get unsavedChangesTitle => 'Changes not saved';

  @override
  String get unsavedChangesDescription =>
      'Your changes have not been saved. Would you like to save them before leaving?';

  @override
  String get discardChanges => 'Leave without saving';

  @override
  String get checkResidenceSettingsFields =>
      'Check the residence information and subscription amount.';

  @override
  String get authPhoneTitle => 'Sign in with your phone';

  @override
  String get authPhoneDescription =>
      'We will send a short code to verify your phone number and protect your account.';

  @override
  String get authPhoneHint => '0600000001';

  @override
  String get authSendCode => 'Send verification code';

  @override
  String get authSendingCode => 'Sending code…';

  @override
  String get authCodeTitle => 'Enter the verification code';

  @override
  String authCodeDescription(String phoneNumber) {
    return 'Enter the 6-digit code sent to $phoneNumber.';
  }

  @override
  String get authCodeHint => '6 digits';

  @override
  String get authVerifying => 'Verifying…';

  @override
  String get authResendCode => 'Resend code';

  @override
  String authResendCodeIn(int seconds) {
    return 'Resend code in $seconds seconds';
  }

  @override
  String get authChangePhone => 'Change phone number';

  @override
  String authPrivacyNotice(String privacyPolicyLink) {
    return 'Your phone number is used to sign in and protect your account under the $privacyPolicyLink.';
  }

  @override
  String get authPrivacyPolicyLink => 'privacy policy';

  @override
  String get authInvalidPhone => 'Enter a valid phone number.';

  @override
  String get authInvalidCode =>
      'The verification code is incorrect. Check it and try again.';

  @override
  String get authCodeExpired => 'The code has expired. Request a new one.';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get authNetworkError =>
      'Could not connect. Check your internet connection and try again.';

  @override
  String get authLocalDevelopmentNotConfigured =>
      'Run the local app with tool/run_web_local.sh to sign in without SMS.';

  @override
  String get authUnauthorizedDomain =>
      'This domain is not authorized for sign-in. Add it to Firebase Authentication authorized domains.';

  @override
  String get authCaptchaFailed =>
      'Security verification could not be completed. Try again and complete the reCAPTCHA challenge.';

  @override
  String get authPhoneOperationNotAllowed =>
      'Phone sign-in is not allowed. Check that Morocco is allowed in the SMS region policy and that billing is linked to the project.';

  @override
  String get authUnexpectedError => 'Could not sign in right now. Try again.';

  @override
  String get accountResolutionTitle => 'Confirm your information';

  @override
  String get accountResolutionDescription =>
      'Check your information, then select the residences you belong to.';

  @override
  String get accountResolutionFullName => 'Full name';

  @override
  String get accountResolutionInvitationsTitle =>
      'You have been invited to these residences';

  @override
  String get accountResolutionInvitationsDescription =>
      'Select the residences you belong to. Unselected invitations will remain pending for later.';

  @override
  String accountResolutionRole(String role) {
    return 'Role: $role';
  }

  @override
  String get accountRoleResident => 'Resident';

  @override
  String get accountRoleModerator => 'Treasurer';

  @override
  String get accountRoleManager => 'Deputy';

  @override
  String get accountRoleOwner => 'President';

  @override
  String get accountResolutionConfirm => 'Confirm and join selected residences';

  @override
  String get accountResolutionAccepting => 'Confirming memberships…';

  @override
  String get accountResolutionPendingNotice =>
      'Unselected residences will not be declined; their invitations will remain pending.';

  @override
  String get accountResolutionRetry => 'Try again';

  @override
  String get accountResolutionPermissionDenied =>
      'The database rules do not allow these invitations to be read or accepted. Deploy the new Firestore rules and try again.';

  @override
  String get accountResolutionFailedPrecondition =>
      'The required database index is not ready yet. Wait for it to finish building, then try again.';

  @override
  String get accountResolutionMissingProfile =>
      'Enter your first and last name to continue.';

  @override
  String get accountResolutionSignedOut =>
      'Your sign-in session ended. Sign in again.';

  @override
  String get accountResolutionUnexpectedError =>
      'Invitations could not be loaded or confirmed right now. Try again.';

  @override
  String get duesStatusExempt => 'Exempt';

  @override
  String get duesExemptAction => 'Exempt';

  @override
  String get duesExemptTitle => 'Exempt apartment dues';

  @override
  String get duesExemptWarning =>
      'Warning: Exemption starts with the oldest unpaid month and removes exempt months from expected dues, arrears, and collection statistics. Partially paid months are excluded. No income is recorded.';

  @override
  String get duesExemptAll => 'Exempt all unpaid months';

  @override
  String get duesExemptSome => 'Choose a number of months';

  @override
  String get duesExemptCount => 'Number of months';

  @override
  String get duesExemptInvalidCount =>
      'Enter a whole number between 1 and the number of unpaid months.';

  @override
  String get duesExemptConfirm => 'Confirm exemption';

  @override
  String get duesExemptSaved => 'Months exempted and statistics updated.';

  @override
  String get duesExemptError =>
      'Could not exempt dues. Refresh the data and try again.';

  @override
  String get duesNoOutstandingPeriods => 'No outstanding months';

  @override
  String get deleteFeedActivityTitle => 'Delete activity?';

  @override
  String get deleteFeedActivityConfirmation =>
      'This activity will be removed from the feed for all residents. The related transaction or document will not be deleted.';

  @override
  String showSimilarActivities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count similar activities',
      one: 'Show 1 similar activity',
    );
    return '$_temp0';
  }

  @override
  String get hideSimilarActivities => 'Hide similar activities';

  @override
  String get installAppTitle => 'Install DarJar';

  @override
  String get installAppDescription =>
      'Download DarJar on your phone to connect with neighbors and follow residence matters. Choose your device’s store below.';

  @override
  String get installOpenFailed => 'Could not open the store. Please try again.';

  @override
  String get postShare => 'Share';

  @override
  String get postSharePreparing => 'Preparing…';

  @override
  String get postShareFailed =>
      'Could not prepare or share the image. Check your connection and try again.';

  @override
  String get postShareTooLarge =>
      'This post is too long for a single readable image. Try sharing a shorter post.';

  @override
  String get postShareTitle => 'Share post';

  @override
  String get postShareDescription =>
      'You can share the post via WhatsApp or any other app';

  @override
  String get postShareImage => 'Share as image';

  @override
  String get postShareText => 'Share as text';

  @override
  String get postShareImageDescription =>
      'The post content and its attached images';

  @override
  String get postShareTextDescription => 'Only the post text, without images';

  @override
  String get postShareTextFailed =>
      'Could not share the text. Please try again.';

  @override
  String get postSharePreparingImage => 'Preparing the post image…';

  @override
  String get postSharePreparingImageDescription =>
      'Preparing the text and images for sharing. Please wait.';

  @override
  String get accountSupportTitle => 'Support and contact';

  @override
  String get accountSupportContactTitle => 'We\'re here to help';

  @override
  String get accountSupportContactDescription =>
      'Have a question or trouble using DarJar? We\'re happy to help and hear your feedback and suggestions.';

  @override
  String get accountSupportWhatsAppAction => 'WhatsApp: Chat with us';

  @override
  String get accountSupportEmailAction => 'Email: Write to us';

  @override
  String get supportContactError => 'Couldn\'t open the contact link.';

  @override
  String get whatsAppSupportPromptTitle => 'Need a hand?';

  @override
  String get whatsAppSupportPromptDescription =>
      'The DarJar team can contact you on WhatsApp to help set up your residence and answer your questions. Would you like us to reach out?';

  @override
  String get whatsAppSupportAccept => 'Yes, contact me';

  @override
  String get whatsAppSupportDecline => 'No, thanks';

  @override
  String get whatsAppSupportSettingTitle => 'Contact me on WhatsApp';

  @override
  String get whatsAppSupportDescription =>
      'The DarJar team can contact you on WhatsApp to help set up your residence and answer your questions.';

  @override
  String get whatsAppSupportEnabledMessage => 'WhatsApp contact enabled.';

  @override
  String get whatsAppSupportDisabledMessage => 'WhatsApp consent withdrawn.';

  @override
  String get whatsAppSupportSaveError =>
      'Couldn\'t save your WhatsApp preference. You can try again from Support and contact.';

  @override
  String get professionalOption => 'I’m a professional';

  @override
  String get professionalOptionDescription =>
      'Add your services to the city directory and show residents what you offer.';

  @override
  String get claimProfessionalTitle => 'Is this your professional profile?';

  @override
  String get claimProfessionalDescription =>
      'We found a professional profile in the DarJar directory with your phone number. Link it to your account to manage it and keep its existing recommendations and ratings.';

  @override
  String get claimProfessionalAction => 'Manage my professional profile';

  @override
  String get claimProfessionalMultiple =>
      'Choose one of the profiles listed with your phone number.';

  @override
  String get professionalNotNow => 'Not now';

  @override
  String get professionalProfileUnavailable =>
      'The professional profile is unavailable.';

  @override
  String get professionalPhoneInUse =>
      'Your number is already linked to a directory listing. Check the existing listings before creating a profile.';

  @override
  String get professionalClaimUnavailable =>
      'This listing is no longer available to claim. Open “I’m a professional” again to check available listings.';

  @override
  String get professionalCreateTitle => 'Create a professional profile';

  @override
  String get professionalVerifiedContact => 'Verified contact number';

  @override
  String get professionalPreview => 'Preview in the directory';

  @override
  String get professionalWorkspaceTitle => 'My professional profile';

  @override
  String get professionalWorkspaceDescription =>
      'Manage your professional information on DarJar';

  @override
  String get professionalShareCard => 'Share my card';

  @override
  String get professionalReputation => 'My professional reputation';

  @override
  String get professionalReviews => 'Reviews';

  @override
  String get professionalReputationEmpty =>
      'Share your professional profile with your customers and encourage them to rate and recommend your service on DarJar.';

  @override
  String get professionalCardPreparing => 'Preparing card…';

  @override
  String get professionalCardShareFailed =>
      'Could not share your professional card. Try again.';

  @override
  String get professionalCardServices => 'Services';

  @override
  String get professionalCardFindMe => 'Find me on DarJar';

  @override
  String get professionalCardDirectoryCaption =>
      'The directory of professionals for your residence';

  @override
  String professionalCardRecommendationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recommendations',
      one: '$count recommendation',
    );
    return '$_temp0';
  }

  @override
  String get professionalSelfListed => 'Listed by the professional';

  @override
  String get professionalResidentListed => 'Listed by a resident';

  @override
  String get selectSpace => 'Choose a space';

  @override
  String get addSpace => 'Add a new space';

  @override
  String get addSpaceDescription =>
      'Create or join a residence, or add your services.';

  @override
  String get currentSpace => 'Current space';

  @override
  String get professionalDeleteService => 'Delete service';

  @override
  String get professionalDeleteTitle => 'Delete this service?';

  @override
  String professionalDeleteDescription(String name) {
    return '“$name” will be removed from the city directory. Your account and residence memberships will remain.';
  }

  @override
  String get professionalServiceDeleted =>
      'The service was removed from the directory.';

  @override
  String get professionalServiceDeleteFailed =>
      'Could not delete the service. Try again.';

  @override
  String get professionalServiceOptions => 'More options';

  @override
  String get professionalPauseActivity => 'Pause activity';

  @override
  String get professionalResumeActivity => 'Reactivate activity';

  @override
  String get professionalPauseTitle => 'Pause your professional activity?';

  @override
  String get professionalPauseDescription =>
      'Your profile will be hidden from the directory and residents will not be able to find it in search. You can reactivate it at any time and keep your existing recommendations and ratings.';

  @override
  String get professionalActivityPaused => 'Activity paused';

  @override
  String get professionalServicePaused => 'Your activity has been paused.';

  @override
  String get professionalServiceResumed =>
      'Your activity has been reactivated.';

  @override
  String get professionalAvailabilityUpdateFailed =>
      'Could not update your activity status. Try again.';

  @override
  String get professionalServiceHasFeedback =>
      'A service with recommendations or ratings cannot be deleted. You can pause it to hide it from the directory.';
}

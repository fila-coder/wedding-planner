import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
  ];

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'Wedding Planner Ethiopia'**
  String get appTitle;

  /// Welcome screen title
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// Welcome screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Plan your perfect Ethiopian wedding'**
  String get welcomeSubtitle;

  /// Get started button
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// Language selection title
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Amharic language option
  ///
  /// In en, this message translates to:
  /// **'አማርኛ'**
  String get amharic;

  /// Continue button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Language setting label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Splash screen loading text
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get splashLoading;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Version label in settings
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// Shown when a route does not exist
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue planning your wedding'**
  String get loginSubtitle;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginButton;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to start planning'**
  String get registerSubtitle;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerButton;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get displayName;

  /// No description provided for @selectRole.
  ///
  /// In en, this message translates to:
  /// **'I am a'**
  String get selectRole;

  /// No description provided for @roleCouple.
  ///
  /// In en, this message translates to:
  /// **'Couple'**
  String get roleCouple;

  /// No description provided for @roleVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get roleVendor;

  /// No description provided for @noAccountRegister.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get noAccountRegister;

  /// No description provided for @haveAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign In'**
  String get haveAccountLogin;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordMismatch;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get validationNameRequired;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed. Please check your details and try again.'**
  String get authErrorGeneric;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This deletes everything forever. Your profile, vendor shop, wedding, guests, bookings, payments, tasks, budget data, invitations and notifications will all be deleted. This cannot be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand. Delete everything forever.'**
  String get deleteAccountUnderstand;

  /// No description provided for @deleteAccountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password to confirm it is you.'**
  String get deleteAccountPasswordHint;

  /// No description provided for @deleteAccountGoogleNote.
  ///
  /// In en, this message translates to:
  /// **'You signed in with Google. Tapping Delete will ask Google to confirm it is you, then delete everything.'**
  String get deleteAccountGoogleNote;

  /// No description provided for @deleteAccountPhoneNote.
  ///
  /// In en, this message translates to:
  /// **'You signed in with a phone number. If your sign-in is too old, you will be asked to sign out, sign in again, then delete.'**
  String get deleteAccountPhoneNote;

  /// No description provided for @deleteAccountDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account forever'**
  String get deleteAccountDeleteButton;

  /// No description provided for @deleteAccountCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get deleteAccountCancel;

  /// No description provided for @deleteAccountFreshLogin.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in is too old. Sign out, sign in again, then delete your account.'**
  String get deleteAccountFreshLogin;

  /// No description provided for @deleteAccountDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Your data could not be fully deleted. Your account is still there. Please try again.'**
  String get deleteAccountDataFailed;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is wrong. Try again.'**
  String get deleteAccountWrongPassword;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: 8 December 2026'**
  String get privacyLastUpdated;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'Erkab Designs built the Wedding Planner Ethiopia app. This policy explains what information the app collects, who can see it, and what happens when you delete your account.'**
  String get privacyIntro;

  /// No description provided for @privacyCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'What we collect'**
  String get privacyCollectTitle;

  /// No description provided for @privacyCollectBody.
  ///
  /// In en, this message translates to:
  /// **'Your account details (name, email address, and phone number if you sign in with a phone number) and your role as a couple or a vendor. Your wedding details (names, date, city, venue, budget and contact phone). Your guest list and RSVP answers. Your bookings and payment records (amounts, payment method, notes and any agreed price). Vendor business details, service and package details, and subscription payment submissions (transaction ID and optional receipt photo). The app does not use advertising or analytics tools.'**
  String get privacyCollectBody;

  /// No description provided for @privacyPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get privacyPhotosTitle;

  /// No description provided for @privacyPhotosBody.
  ///
  /// In en, this message translates to:
  /// **'Photos you upload — your couple photo, vendor work photos and payment receipt photos — are stored on Cloudinary. The app stores only the web address (link) of each photo in its database. Deleting your account removes those links from the app. The photo files themselves are not deleted from photo storage by the app; contact us using the address below if you want a photo file removed.'**
  String get privacyPhotosBody;

  /// No description provided for @privacySharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Who sees your details'**
  String get privacySharingTitle;

  /// No description provided for @privacySharingBody.
  ///
  /// In en, this message translates to:
  /// **'Vendors appear in the public marketplace with their business name, city, fee range, photos and social links. A vendor\'s phone number and email stay hidden until a couple sends a booking request. Anyone with an invitation link can see the couple names, wedding date and city on the invitation card, and can answer the RSVP. Erkab Designs administrators can see records when they run the service or fix a mistake. We do not sell your data, and we do not share it with advertisers.'**
  String get privacySharingBody;

  /// No description provided for @privacyPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get privacyPaymentsTitle;

  /// No description provided for @privacyPaymentsBody.
  ///
  /// In en, this message translates to:
  /// **'The app does not move money and does not process card payments. Vendor subscription payments are made outside the app, and the app records only the transaction ID and optional receipt you submit. Payments between couples and vendors are records of payments made outside the app.'**
  String get privacyPaymentsBody;

  /// No description provided for @privacyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account'**
  String get privacyDeleteTitle;

  /// No description provided for @privacyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'In Settings, Delete account removes your sign-in and all of your data in the app: your profile, vendor shop, wedding, guests, bookings, payments, tasks, budget data, invitations and notifications. This cannot be undone. Photo files in photo storage are covered under Photos above.'**
  String get privacyDeleteBody;

  /// No description provided for @privacyContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get privacyContactTitle;

  /// No description provided for @privacyContactBody.
  ///
  /// In en, this message translates to:
  /// **'If you have questions about this policy, or you want a photo file removed, contact Erkab Designs at:'**
  String get privacyContactBody;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Continue with phone number'**
  String get authContinueWithPhone;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authPhoneNumber;

  /// No description provided for @authPhoneExample.
  ///
  /// In en, this message translates to:
  /// **'Example: 0912345678'**
  String get authPhoneExample;

  /// No description provided for @authSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get authSendCode;

  /// No description provided for @authCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent. Enter the 6-digit code.'**
  String get authCodeSent;

  /// No description provided for @authVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get authVerificationCode;

  /// No description provided for @authVerifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify and sign in'**
  String get authVerifyCode;

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendCode;

  /// No description provided for @authInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Ethiopian phone number.'**
  String get authInvalidPhone;

  /// No description provided for @authInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get authInvalidCode;

  /// No description provided for @authChooseRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'How will you use the app?'**
  String get authChooseRoleTitle;

  /// No description provided for @authFinishSetup.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authFinishSetup;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get signedInAs;

  /// No description provided for @createWeddingTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Your Wedding'**
  String get createWeddingTitle;

  /// No description provided for @createWeddingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your wedding so we can help you plan'**
  String get createWeddingSubtitle;

  /// No description provided for @createWeddingButton.
  ///
  /// In en, this message translates to:
  /// **'Save Wedding'**
  String get createWeddingButton;

  /// No description provided for @brideName.
  ///
  /// In en, this message translates to:
  /// **'Bride\'s name'**
  String get brideName;

  /// No description provided for @groomName.
  ///
  /// In en, this message translates to:
  /// **'Groom\'s name'**
  String get groomName;

  /// No description provided for @weddingDate.
  ///
  /// In en, this message translates to:
  /// **'Wedding date'**
  String get weddingDate;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @weddingType.
  ///
  /// In en, this message translates to:
  /// **'Where will your wedding be celebrated?'**
  String get weddingType;

  /// No description provided for @weddingTypeHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel / Venue'**
  String get weddingTypeHotel;

  /// No description provided for @weddingTypeChurch.
  ///
  /// In en, this message translates to:
  /// **'Church / Religious'**
  String get weddingTypeChurch;

  /// No description provided for @religion.
  ///
  /// In en, this message translates to:
  /// **'Religion'**
  String get religion;

  /// No description provided for @religionOrthodox.
  ///
  /// In en, this message translates to:
  /// **'Orthodox'**
  String get religionOrthodox;

  /// No description provided for @religionProtestant.
  ///
  /// In en, this message translates to:
  /// **'Protestant'**
  String get religionProtestant;

  /// No description provided for @religionIslamic.
  ///
  /// In en, this message translates to:
  /// **'Islamic'**
  String get religionIslamic;

  /// No description provided for @religionOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get religionOther;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @venueOptional.
  ///
  /// In en, this message translates to:
  /// **'Venue name (optional)'**
  String get venueOptional;

  /// No description provided for @expectedGuests.
  ///
  /// In en, this message translates to:
  /// **'Expected number of guests'**
  String get expectedGuests;

  /// No description provided for @totalBudgetEtb.
  ///
  /// In en, this message translates to:
  /// **'Total budget'**
  String get totalBudgetEtb;

  /// No description provided for @contactPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Contact phone (optional)'**
  String get contactPhoneOptional;

  /// No description provided for @validationBrideRequired.
  ///
  /// In en, this message translates to:
  /// **'Bride\'s name is required'**
  String get validationBrideRequired;

  /// No description provided for @validationGroomRequired.
  ///
  /// In en, this message translates to:
  /// **'Groom\'s name is required'**
  String get validationGroomRequired;

  /// No description provided for @validationDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a wedding date'**
  String get validationDateRequired;

  /// No description provided for @validationCityRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a city'**
  String get validationCityRequired;

  /// No description provided for @validationReligionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a religion'**
  String get validationReligionRequired;

  /// No description provided for @validationGuestsRequired.
  ///
  /// In en, this message translates to:
  /// **'Number of guests is required'**
  String get validationGuestsRequired;

  /// No description provided for @validationGuestsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of guests'**
  String get validationGuestsInvalid;

  /// No description provided for @validationBudgetRequired.
  ///
  /// In en, this message translates to:
  /// **'Budget is required'**
  String get validationBudgetRequired;

  /// No description provided for @validationBudgetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid budget amount'**
  String get validationBudgetInvalid;

  /// No description provided for @weddingCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Wedding profile created successfully'**
  String get weddingCreatedSuccess;

  /// No description provided for @weddingCreateError.
  ///
  /// In en, this message translates to:
  /// **'Could not create wedding. Please try again.'**
  String get weddingCreateError;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'My Wedding'**
  String get dashboardTitle;

  /// No description provided for @dashboardNoWedding.
  ///
  /// In en, this message translates to:
  /// **'You have not created a wedding yet.'**
  String get dashboardNoWedding;

  /// No description provided for @dashboardCountdown.
  ///
  /// In en, this message translates to:
  /// **'Days until the wedding'**
  String get dashboardCountdown;

  /// No description provided for @dashboardDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'days left'**
  String get dashboardDaysLeft;

  /// No description provided for @dashboardBudgetOverview.
  ///
  /// In en, this message translates to:
  /// **'Budget overview'**
  String get dashboardBudgetOverview;

  /// No description provided for @dashboardBudgetTotal.
  ///
  /// In en, this message translates to:
  /// **'Total budget'**
  String get dashboardBudgetTotal;

  /// No description provided for @dashboardBudgetSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get dashboardBudgetSpent;

  /// No description provided for @dashboardBudgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get dashboardBudgetRemaining;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Plan your wedding'**
  String get dashboardQuickActions;

  /// No description provided for @dashboardActionBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget details'**
  String get dashboardActionBudget;

  /// No description provided for @dashboardActionVendors.
  ///
  /// In en, this message translates to:
  /// **'Vendors'**
  String get dashboardActionVendors;

  /// No description provided for @dashboardActionTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get dashboardActionTimeline;

  /// No description provided for @dashboardActionGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get dashboardActionGuests;

  /// No description provided for @budgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetTitle;

  /// No description provided for @budgetAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get budgetAddExpense;

  /// No description provided for @budgetSaveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get budgetSaveExpense;

  /// No description provided for @budgetExpenseAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get budgetExpenseAmount;

  /// No description provided for @budgetExpenseDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get budgetExpenseDate;

  /// No description provided for @budgetExpenseNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get budgetExpenseNote;

  /// No description provided for @budgetExpenseAdded.
  ///
  /// In en, this message translates to:
  /// **'Expense added'**
  String get budgetExpenseAdded;

  /// No description provided for @budgetCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get budgetCategory;

  /// No description provided for @budgetApplyRecommended.
  ///
  /// In en, this message translates to:
  /// **'Use recommended'**
  String get budgetApplyRecommended;

  /// No description provided for @budgetEditAllocations.
  ///
  /// In en, this message translates to:
  /// **'Edit allocations'**
  String get budgetEditAllocations;

  /// No description provided for @budgetSaveAllocations.
  ///
  /// In en, this message translates to:
  /// **'Save allocations'**
  String get budgetSaveAllocations;

  /// No description provided for @budgetAllocationsSaved.
  ///
  /// In en, this message translates to:
  /// **'Allocations saved'**
  String get budgetAllocationsSaved;

  /// No description provided for @budgetByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get budgetByCategory;

  /// No description provided for @budgetAllocated.
  ///
  /// In en, this message translates to:
  /// **'Allocated'**
  String get budgetAllocated;

  /// No description provided for @budgetRecentExpenses.
  ///
  /// In en, this message translates to:
  /// **'Recent expenses'**
  String get budgetRecentExpenses;

  /// No description provided for @budgetNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get budgetNoExpenses;

  /// No description provided for @budgetOverBudgetWarning.
  ///
  /// In en, this message translates to:
  /// **'You are over budget'**
  String get budgetOverBudgetWarning;

  /// No description provided for @budgetLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load budget. Please try again.'**
  String get budgetLoadError;

  /// No description provided for @budgetCatVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get budgetCatVenue;

  /// No description provided for @budgetCatFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get budgetCatFood;

  /// No description provided for @budgetCatDecorations.
  ///
  /// In en, this message translates to:
  /// **'Decorations'**
  String get budgetCatDecorations;

  /// No description provided for @budgetCatPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get budgetCatPhotography;

  /// No description provided for @budgetCatVideography.
  ///
  /// In en, this message translates to:
  /// **'Videography'**
  String get budgetCatVideography;

  /// No description provided for @budgetCatMakeup.
  ///
  /// In en, this message translates to:
  /// **'Makeup'**
  String get budgetCatMakeup;

  /// No description provided for @budgetCatClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get budgetCatClothing;

  /// No description provided for @budgetCatTransportation.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get budgetCatTransportation;

  /// No description provided for @budgetCatInvitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation'**
  String get budgetCatInvitation;

  /// No description provided for @budgetCatEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get budgetCatEntertainment;

  /// No description provided for @budgetCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get budgetCatOther;

  /// No description provided for @budgetCatEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency / reserve'**
  String get budgetCatEmergency;

  /// No description provided for @marketplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Vendors'**
  String get marketplaceTitle;

  /// No description provided for @marketplaceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search vendors...'**
  String get marketplaceSearchHint;

  /// No description provided for @marketplaceAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get marketplaceAllCategories;

  /// No description provided for @marketplaceAllCities.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get marketplaceAllCities;

  /// No description provided for @marketplaceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vendors found. Try changing filters.'**
  String get marketplaceEmpty;

  /// No description provided for @marketplaceLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load vendors. Please try again.'**
  String get marketplaceLoadError;

  /// No description provided for @marketplaceFromPrice.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get marketplaceFromPrice;

  /// No description provided for @vendorDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get vendorDetailTitle;

  /// No description provided for @vendorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Vendor not found'**
  String get vendorNotFound;

  /// No description provided for @vendorReviews.
  ///
  /// In en, this message translates to:
  /// **'reviews'**
  String get vendorReviews;

  /// No description provided for @vendorBookingComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Booking will be available in a future update.'**
  String get vendorBookingComingSoon;

  /// No description provided for @vendorCatHotels.
  ///
  /// In en, this message translates to:
  /// **'Hotels'**
  String get vendorCatHotels;

  /// No description provided for @vendorCatWeddingHalls.
  ///
  /// In en, this message translates to:
  /// **'Wedding halls'**
  String get vendorCatWeddingHalls;

  /// No description provided for @vendorCatDecorations.
  ///
  /// In en, this message translates to:
  /// **'Decor'**
  String get vendorCatDecorations;

  /// No description provided for @vendorCatPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get vendorCatPhotography;

  /// No description provided for @vendorCatVideography.
  ///
  /// In en, this message translates to:
  /// **'Videography'**
  String get vendorCatVideography;

  /// No description provided for @vendorCatMakeup.
  ///
  /// In en, this message translates to:
  /// **'Makeup'**
  String get vendorCatMakeup;

  /// No description provided for @vendorCatClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get vendorCatClothing;

  /// No description provided for @vendorCatTransportation.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get vendorCatTransportation;

  /// No description provided for @vendorCatFlowers.
  ///
  /// In en, this message translates to:
  /// **'Flowers'**
  String get vendorCatFlowers;

  /// No description provided for @vendorCatCake.
  ///
  /// In en, this message translates to:
  /// **'Cake'**
  String get vendorCatCake;

  /// No description provided for @vendorCatMusicDj.
  ///
  /// In en, this message translates to:
  /// **'Music / DJ'**
  String get vendorCatMusicDj;

  /// No description provided for @vendorCatCatering.
  ///
  /// In en, this message translates to:
  /// **'Catering'**
  String get vendorCatCatering;

  /// No description provided for @vendorCatInvitationPrinting.
  ///
  /// In en, this message translates to:
  /// **'Invitation printing'**
  String get vendorCatInvitationPrinting;

  /// No description provided for @vendorCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vendorCatOther;

  /// No description provided for @vendorServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get vendorServices;

  /// No description provided for @vendorPackages.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get vendorPackages;

  /// No description provided for @vendorNoServices.
  ///
  /// In en, this message translates to:
  /// **'No services listed yet.'**
  String get vendorNoServices;

  /// No description provided for @vendorNoPackages.
  ///
  /// In en, this message translates to:
  /// **'No packages listed yet.'**
  String get vendorNoPackages;

  /// No description provided for @vendorAddService.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get vendorAddService;

  /// No description provided for @vendorAddPackage.
  ///
  /// In en, this message translates to:
  /// **'Add package'**
  String get vendorAddPackage;

  /// No description provided for @vendorServiceName.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get vendorServiceName;

  /// No description provided for @vendorServiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get vendorServiceDescription;

  /// No description provided for @vendorServicePrice.
  ///
  /// In en, this message translates to:
  /// **'Price (optional)'**
  String get vendorServicePrice;

  /// No description provided for @vendorSaveService.
  ///
  /// In en, this message translates to:
  /// **'Save service'**
  String get vendorSaveService;

  /// No description provided for @vendorServiceAdded.
  ///
  /// In en, this message translates to:
  /// **'Service added'**
  String get vendorServiceAdded;

  /// No description provided for @vendorPackageName.
  ///
  /// In en, this message translates to:
  /// **'Package name'**
  String get vendorPackageName;

  /// No description provided for @vendorPackageDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get vendorPackageDescription;

  /// No description provided for @vendorPackagePrice.
  ///
  /// In en, this message translates to:
  /// **'Package price'**
  String get vendorPackagePrice;

  /// No description provided for @vendorPackageItems.
  ///
  /// In en, this message translates to:
  /// **'Included items'**
  String get vendorPackageItems;

  /// No description provided for @vendorPackageItemsHint.
  ///
  /// In en, this message translates to:
  /// **'One item per line'**
  String get vendorPackageItemsHint;

  /// No description provided for @vendorSavePackage.
  ///
  /// In en, this message translates to:
  /// **'Save package'**
  String get vendorSavePackage;

  /// No description provided for @vendorPackageAdded.
  ///
  /// In en, this message translates to:
  /// **'Package added'**
  String get vendorPackageAdded;

  /// No description provided for @bookingRequest.
  ///
  /// In en, this message translates to:
  /// **'Request booking'**
  String get bookingRequest;

  /// No description provided for @bookingCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Request booking'**
  String get bookingCreateTitle;

  /// No description provided for @bookingDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get bookingDate;

  /// No description provided for @bookingSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get bookingSelectDate;

  /// No description provided for @bookingTimeOptional.
  ///
  /// In en, this message translates to:
  /// **'Time (optional)'**
  String get bookingTimeOptional;

  /// No description provided for @bookingSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Select a time'**
  String get bookingSelectTime;

  /// No description provided for @bookingNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get bookingNotes;

  /// No description provided for @bookingSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get bookingSubmit;

  /// No description provided for @bookingSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Booking request submitted'**
  String get bookingSubmitted;

  /// No description provided for @bookingSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Could not submit booking. Please try again.'**
  String get bookingSubmitError;

  /// No description provided for @bookingSelectOffer.
  ///
  /// In en, this message translates to:
  /// **'Select a package or service'**
  String get bookingSelectOffer;

  /// No description provided for @bookingNeedWedding.
  ///
  /// In en, this message translates to:
  /// **'Create a wedding profile before booking a vendor.'**
  String get bookingNeedWedding;

  /// No description provided for @myBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookingsTitle;

  /// No description provided for @vendorBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking requests'**
  String get vendorBookingsTitle;

  /// No description provided for @bookingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet.'**
  String get bookingEmpty;

  /// No description provided for @bookingLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load bookings.'**
  String get bookingLoadError;

  /// No description provided for @bookingStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get bookingStatusPending;

  /// No description provided for @bookingStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get bookingStatusAccepted;

  /// No description provided for @bookingStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get bookingStatusRejected;

  /// No description provided for @bookingStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get bookingStatusCancelled;

  /// No description provided for @bookingStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get bookingStatusCompleted;

  /// No description provided for @bookingCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get bookingCancel;

  /// No description provided for @bookingAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get bookingAccept;

  /// No description provided for @bookingReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get bookingReject;

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineTitle;

  /// No description provided for @timelineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet. Add your own or use suggested tasks.'**
  String get timelineEmpty;

  /// No description provided for @timelineUseSuggested.
  ///
  /// In en, this message translates to:
  /// **'Use suggested tasks'**
  String get timelineUseSuggested;

  /// No description provided for @timelineSeeded.
  ///
  /// In en, this message translates to:
  /// **'Suggested tasks added'**
  String get timelineSeeded;

  /// No description provided for @timelineLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load timeline.'**
  String get timelineLoadError;

  /// No description provided for @timelineProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} tasks done'**
  String timelineProgress(int done, int total);

  /// No description provided for @taskAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get taskAdd;

  /// No description provided for @taskTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get taskTitle;

  /// No description provided for @taskDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get taskDescription;

  /// No description provided for @taskCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get taskCategory;

  /// No description provided for @taskPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get taskPriority;

  /// No description provided for @taskDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get taskDueDate;

  /// No description provided for @taskNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get taskNoDueDate;

  /// No description provided for @taskSave.
  ///
  /// In en, this message translates to:
  /// **'Save task'**
  String get taskSave;

  /// No description provided for @taskAdded.
  ///
  /// In en, this message translates to:
  /// **'Task added'**
  String get taskAdded;

  /// No description provided for @taskDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get taskDelete;

  /// No description provided for @taskStatusTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get taskStatusTodo;

  /// No description provided for @taskStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get taskStatusInProgress;

  /// No description provided for @taskStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskStatusDone;

  /// No description provided for @taskPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get taskPriorityLow;

  /// No description provided for @taskPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get taskPriorityMedium;

  /// No description provided for @taskPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get taskPriorityHigh;

  /// No description provided for @taskCatVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get taskCatVenue;

  /// No description provided for @taskCatDecorations.
  ///
  /// In en, this message translates to:
  /// **'Decorations'**
  String get taskCatDecorations;

  /// No description provided for @taskCatPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get taskCatPhotography;

  /// No description provided for @taskCatClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get taskCatClothing;

  /// No description provided for @taskCatMakeup.
  ///
  /// In en, this message translates to:
  /// **'Makeup'**
  String get taskCatMakeup;

  /// No description provided for @taskCatInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get taskCatInvitations;

  /// No description provided for @taskCatGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get taskCatGuests;

  /// No description provided for @taskCatPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get taskCatPayments;

  /// No description provided for @taskCatCatering.
  ///
  /// In en, this message translates to:
  /// **'Catering'**
  String get taskCatCatering;

  /// No description provided for @taskCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get taskCatOther;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get notificationsLoadError;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsUpcomingDeadlines.
  ///
  /// In en, this message translates to:
  /// **'Upcoming task deadlines'**
  String get notificationsUpcomingDeadlines;

  /// No description provided for @notificationsInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get notificationsInbox;

  /// No description provided for @notificationTypeBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get notificationTypeBooking;

  /// No description provided for @notificationTypePayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get notificationTypePayment;

  /// No description provided for @notificationTypeTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get notificationTypeTask;

  /// No description provided for @notificationTypeRsvp.
  ///
  /// In en, this message translates to:
  /// **'RSVP'**
  String get notificationTypeRsvp;

  /// No description provided for @notificationTypeVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get notificationTypeVendor;

  /// No description provided for @notificationTypeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get notificationTypeSystem;

  /// No description provided for @guestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get guestsTitle;

  /// No description provided for @guestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No guests yet. Add your first guest.'**
  String get guestsEmpty;

  /// No description provided for @guestsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load guests.'**
  String get guestsLoadError;

  /// No description provided for @guestAdd.
  ///
  /// In en, this message translates to:
  /// **'Add guest'**
  String get guestAdd;

  /// No description provided for @guestEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit guest'**
  String get guestEdit;

  /// No description provided for @guestDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get guestDelete;

  /// No description provided for @guestSave.
  ///
  /// In en, this message translates to:
  /// **'Save guest'**
  String get guestSave;

  /// No description provided for @guestAdded.
  ///
  /// In en, this message translates to:
  /// **'Guest added'**
  String get guestAdded;

  /// No description provided for @guestUpdated.
  ///
  /// In en, this message translates to:
  /// **'Guest updated'**
  String get guestUpdated;

  /// No description provided for @guestName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get guestName;

  /// No description provided for @guestSide.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get guestSide;

  /// No description provided for @guestSideBride.
  ///
  /// In en, this message translates to:
  /// **'Bride'**
  String get guestSideBride;

  /// No description provided for @guestSideGroom.
  ///
  /// In en, this message translates to:
  /// **'Groom'**
  String get guestSideGroom;

  /// No description provided for @guestSideBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get guestSideBoth;

  /// No description provided for @guestRsvpStatus.
  ///
  /// In en, this message translates to:
  /// **'RSVP status'**
  String get guestRsvpStatus;

  /// No description provided for @guestRsvpPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get guestRsvpPending;

  /// No description provided for @guestRsvpAttending.
  ///
  /// In en, this message translates to:
  /// **'Attending'**
  String get guestRsvpAttending;

  /// No description provided for @guestRsvpDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get guestRsvpDeclined;

  /// No description provided for @guestRsvpMaybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get guestRsvpMaybe;

  /// No description provided for @guestPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get guestPhone;

  /// No description provided for @guestEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get guestEmail;

  /// No description provided for @guestPlusOnes.
  ///
  /// In en, this message translates to:
  /// **'Plus ones'**
  String get guestPlusOnes;

  /// No description provided for @guestNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get guestNotes;

  /// No description provided for @guestFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get guestFilterAll;

  /// No description provided for @guestStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get guestStatTotal;

  /// No description provided for @guestStatAttending.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get guestStatAttending;

  /// No description provided for @guestStatPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get guestStatPending;

  /// No description provided for @guestStatHeadcount.
  ///
  /// In en, this message translates to:
  /// **'Headcount'**
  String get guestStatHeadcount;

  /// No description provided for @invitationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get invitationsTitle;

  /// No description provided for @invitationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No invitations yet. Create one to share an RSVP code.'**
  String get invitationsEmpty;

  /// No description provided for @invitationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load invitations.'**
  String get invitationsLoadError;

  /// No description provided for @invitationCreate.
  ///
  /// In en, this message translates to:
  /// **'Create invitation'**
  String get invitationCreate;

  /// No description provided for @invitationCreateGeneral.
  ///
  /// In en, this message translates to:
  /// **'General invitation'**
  String get invitationCreateGeneral;

  /// No description provided for @invitationCreateForGuest.
  ///
  /// In en, this message translates to:
  /// **'Create invitation for this guest'**
  String get invitationCreateForGuest;

  /// No description provided for @invitationCreated.
  ///
  /// In en, this message translates to:
  /// **'Invitation created'**
  String get invitationCreated;

  /// No description provided for @invitationGeneral.
  ///
  /// In en, this message translates to:
  /// **'General invitation'**
  String get invitationGeneral;

  /// No description provided for @invitationCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get invitationCode;

  /// No description provided for @invitationCopyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy invite message'**
  String get invitationCopyMessage;

  /// No description provided for @invitationCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite message copied'**
  String get invitationCopied;

  /// No description provided for @invitationMarkSent.
  ///
  /// In en, this message translates to:
  /// **'Mark as sent'**
  String get invitationMarkSent;

  /// No description provided for @invitationOpenRsvp.
  ///
  /// In en, this message translates to:
  /// **'Open RSVP form'**
  String get invitationOpenRsvp;

  /// No description provided for @invitationStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get invitationStatusDraft;

  /// No description provided for @invitationStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get invitationStatusSent;

  /// No description provided for @invitationStatusOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get invitationStatusOpened;

  /// No description provided for @invitationStatusResponded.
  ///
  /// In en, this message translates to:
  /// **'Responded'**
  String get invitationStatusResponded;

  /// No description provided for @invitationShareTemplate.
  ///
  /// In en, this message translates to:
  /// **'You are invited to the wedding of {bride} & {groom}. RSVP code: {code}. Open the app and go to RSVP, then enter this code.'**
  String invitationShareTemplate(String bride, String groom, String code);

  /// No description provided for @rsvpTitle.
  ///
  /// In en, this message translates to:
  /// **'RSVP'**
  String get rsvpTitle;

  /// No description provided for @rsvpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your invitation code and let us know if you can attend.'**
  String get rsvpSubtitle;

  /// No description provided for @rsvpCode.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get rsvpCode;

  /// No description provided for @rsvpCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an invitation code'**
  String get rsvpCodeRequired;

  /// No description provided for @rsvpCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invitation code not found'**
  String get rsvpCodeInvalid;

  /// No description provided for @rsvpYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name (optional)'**
  String get rsvpYourName;

  /// No description provided for @rsvpSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit RSVP'**
  String get rsvpSubmit;

  /// No description provided for @rsvpSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Could not submit RSVP. Please try again.'**
  String get rsvpSubmitError;

  /// No description provided for @rsvpThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your response was recorded.'**
  String get rsvpThankYou;

  /// No description provided for @invitationQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation QR'**
  String get invitationQrTitle;

  /// No description provided for @invitationCardHeading.
  ///
  /// In en, this message translates to:
  /// **'You are invited'**
  String get invitationCardHeading;

  /// No description provided for @invitationForGuest.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get invitationForGuest;

  /// No description provided for @invitationScanHint.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code to open the RSVP link'**
  String get invitationScanHint;

  /// No description provided for @invitationLink.
  ///
  /// In en, this message translates to:
  /// **'Invitation link'**
  String get invitationLink;

  /// No description provided for @invitationCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get invitationCopyLink;

  /// No description provided for @invitationLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get invitationLinkCopied;

  /// No description provided for @invitationShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show QR & link'**
  String get invitationShowQr;

  /// No description provided for @rsvpDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'RSVP overview'**
  String get rsvpDashboardTitle;

  /// No description provided for @rsvpFromInvitations.
  ///
  /// In en, this message translates to:
  /// **'From invitations'**
  String get rsvpFromInvitations;

  /// No description provided for @rsvpFromGuests.
  ///
  /// In en, this message translates to:
  /// **'From guest list'**
  String get rsvpFromGuests;

  /// No description provided for @rsvpStatTotalInvites.
  ///
  /// In en, this message translates to:
  /// **'Invites'**
  String get rsvpStatTotalInvites;

  /// No description provided for @rsvpStatResponded.
  ///
  /// In en, this message translates to:
  /// **'Responded'**
  String get rsvpStatResponded;

  /// No description provided for @rsvpStatOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get rsvpStatOpened;

  /// No description provided for @rsvpStatPendingInvites.
  ///
  /// In en, this message translates to:
  /// **'Awaiting'**
  String get rsvpStatPendingInvites;

  /// No description provided for @rsvpResponses.
  ///
  /// In en, this message translates to:
  /// **'Responses'**
  String get rsvpResponses;

  /// No description provided for @rsvpNoResponses.
  ///
  /// In en, this message translates to:
  /// **'No RSVP responses yet.'**
  String get rsvpNoResponses;

  /// No description provided for @rsvpInvitationFound.
  ///
  /// In en, this message translates to:
  /// **'Invitation found'**
  String get rsvpInvitationFound;

  /// No description provided for @paymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsTitle;

  /// No description provided for @paymentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get paymentsEmpty;

  /// No description provided for @paymentsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load payments.'**
  String get paymentsLoadError;

  /// No description provided for @paymentAdd.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get paymentAdd;

  /// No description provided for @paymentSave.
  ///
  /// In en, this message translates to:
  /// **'Save payment'**
  String get paymentSave;

  /// No description provided for @paymentCreated.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get paymentCreated;

  /// No description provided for @paymentVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get paymentVendor;

  /// No description provided for @paymentBaseAmount.
  ///
  /// In en, this message translates to:
  /// **'Service amount'**
  String get paymentBaseAmount;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @paymentMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentMethodCash;

  /// No description provided for @paymentMethodBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get paymentMethodBank;

  /// No description provided for @paymentMethodTelebirr.
  ///
  /// In en, this message translates to:
  /// **'Telebirr'**
  String get paymentMethodTelebirr;

  /// No description provided for @paymentMethodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get paymentMethodOther;

  /// No description provided for @paymentNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get paymentNote;

  /// No description provided for @paymentMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get paymentMarkCompleted;

  /// No description provided for @paymentCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get paymentCancel;

  /// No description provided for @paymentBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Commission breakdown'**
  String get paymentBreakdown;

  /// No description provided for @paymentCoupleCommission.
  ///
  /// In en, this message translates to:
  /// **'Couple commission'**
  String get paymentCoupleCommission;

  /// No description provided for @paymentVendorCommission.
  ///
  /// In en, this message translates to:
  /// **'Vendor commission'**
  String get paymentVendorCommission;

  /// No description provided for @paymentCouplePays.
  ///
  /// In en, this message translates to:
  /// **'Couple pays'**
  String get paymentCouplePays;

  /// No description provided for @paymentVendorReceives.
  ///
  /// In en, this message translates to:
  /// **'Vendor receives'**
  String get paymentVendorReceives;

  /// No description provided for @paymentPlatformEarning.
  ///
  /// In en, this message translates to:
  /// **'Platform earning'**
  String get paymentPlatformEarning;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get paymentHistory;

  /// No description provided for @paymentStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get paymentStatusPending;

  /// No description provided for @paymentStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get paymentStatusCompleted;

  /// No description provided for @paymentStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get paymentStatusFailed;

  /// No description provided for @paymentStatusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get paymentStatusRefunded;

  /// No description provided for @paymentStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get paymentStatusCancelled;

  /// No description provided for @paymentTotalBase.
  ///
  /// In en, this message translates to:
  /// **'Base total'**
  String get paymentTotalBase;

  /// No description provided for @paymentTotalCouplePaid.
  ///
  /// In en, this message translates to:
  /// **'Couple paid'**
  String get paymentTotalCouplePaid;

  /// No description provided for @paymentTotalPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform earned'**
  String get paymentTotalPlatform;

  /// No description provided for @paymentCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get paymentCompletedCount;

  /// No description provided for @paymentPendingCount.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get paymentPendingCount;

  /// No description provided for @paymentCommissionInfo.
  ///
  /// In en, this message translates to:
  /// **'Platform fee: {couplePercent}% from couple + {vendorPercent}% from vendor on each payment.'**
  String paymentCommissionInfo(String couplePercent, String vendorPercent);

  /// No description provided for @vendorDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Vendor dashboard'**
  String get vendorDashboardTitle;

  /// No description provided for @vendorDashboardVendorsOnly.
  ///
  /// In en, this message translates to:
  /// **'This area is for vendor accounts.'**
  String get vendorDashboardVendorsOnly;

  /// No description provided for @vendorDashboardOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get vendorDashboardOverview;

  /// No description provided for @vendorDashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get vendorDashboardQuickActions;

  /// No description provided for @vendorMyProfiles.
  ///
  /// In en, this message translates to:
  /// **'My business profiles'**
  String get vendorMyProfiles;

  /// No description provided for @vendorNoProfiles.
  ///
  /// In en, this message translates to:
  /// **'No business profile yet. Create one to appear in the marketplace.'**
  String get vendorNoProfiles;

  /// No description provided for @vendorCreateProfile.
  ///
  /// In en, this message translates to:
  /// **'Create profile'**
  String get vendorCreateProfile;

  /// No description provided for @vendorSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get vendorSaveProfile;

  /// No description provided for @vendorProfileCreated.
  ///
  /// In en, this message translates to:
  /// **'Business profile created'**
  String get vendorProfileCreated;

  /// No description provided for @vendorEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get vendorEditProfile;

  /// No description provided for @vendorProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Business profile updated'**
  String get vendorProfileUpdated;

  /// No description provided for @vendorBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get vendorBusinessName;

  /// No description provided for @vendorMinPrice.
  ///
  /// In en, this message translates to:
  /// **'Min price'**
  String get vendorMinPrice;

  /// No description provided for @vendorMaxPrice.
  ///
  /// In en, this message translates to:
  /// **'Max price'**
  String get vendorMaxPrice;

  /// No description provided for @vendorStatPendingBookings.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get vendorStatPendingBookings;

  /// No description provided for @vendorStatAcceptedBookings.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get vendorStatAcceptedBookings;

  /// No description provided for @vendorStatPaymentsReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get vendorStatPaymentsReceived;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin dashboard'**
  String get adminDashboardTitle;

  /// No description provided for @adminOnly.
  ///
  /// In en, this message translates to:
  /// **'This area is for administrators only.'**
  String get adminOnly;

  /// No description provided for @adminPlatformStats.
  ///
  /// In en, this message translates to:
  /// **'Platform statistics'**
  String get adminPlatformStats;

  /// No description provided for @adminStatsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load statistics.'**
  String get adminStatsError;

  /// No description provided for @adminStatUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminStatUsers;

  /// No description provided for @adminStatCouples.
  ///
  /// In en, this message translates to:
  /// **'Couples'**
  String get adminStatCouples;

  /// No description provided for @adminStatVendorUsers.
  ///
  /// In en, this message translates to:
  /// **'Vendor accounts'**
  String get adminStatVendorUsers;

  /// No description provided for @adminStatVendorProfiles.
  ///
  /// In en, this message translates to:
  /// **'Vendor profiles'**
  String get adminStatVendorProfiles;

  /// No description provided for @adminStatVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get adminStatVerified;

  /// No description provided for @adminStatBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get adminStatBookings;

  /// No description provided for @adminStatPendingBookings.
  ///
  /// In en, this message translates to:
  /// **'Pending bookings'**
  String get adminStatPendingBookings;

  /// No description provided for @adminStatPayments.
  ///
  /// In en, this message translates to:
  /// **'Completed payments'**
  String get adminStatPayments;

  /// No description provided for @adminStatEarnings.
  ///
  /// In en, this message translates to:
  /// **'Platform earnings'**
  String get adminStatEarnings;

  /// No description provided for @adminCommissionConfig.
  ///
  /// In en, this message translates to:
  /// **'Commission configuration'**
  String get adminCommissionConfig;

  /// No description provided for @adminCommissionHint.
  ///
  /// In en, this message translates to:
  /// **'Rates are defined in CommissionConfig.standard (code). Admin UI edit can be added later.'**
  String get adminCommissionHint;

  /// No description provided for @adminVendorsSection.
  ///
  /// In en, this message translates to:
  /// **'Vendor profiles'**
  String get adminVendorsSection;

  /// No description provided for @adminNoVendors.
  ///
  /// In en, this message translates to:
  /// **'No vendor profiles yet.'**
  String get adminNoVendors;

  /// No description provided for @adminUsersSection.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminUsersSection;

  /// No description provided for @adminNoUsers.
  ///
  /// In en, this message translates to:
  /// **'No users in Firestore yet. They appear after sign-in or registration.'**
  String get adminNoUsers;

  /// No description provided for @adminUsersError.
  ///
  /// In en, this message translates to:
  /// **'Could not load users.'**
  String get adminUsersError;

  /// No description provided for @adminVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get adminVerified;

  /// No description provided for @adminUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get adminUnverified;

  /// No description provided for @adminVerifyVendor.
  ///
  /// In en, this message translates to:
  /// **'Verify vendor'**
  String get adminVerifyVendor;

  /// No description provided for @adminUnverifyVendor.
  ///
  /// In en, this message translates to:
  /// **'Remove verification'**
  String get adminUnverifyVendor;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @adminCoupleCommissionPercent.
  ///
  /// In en, this message translates to:
  /// **'Couple commission %'**
  String get adminCoupleCommissionPercent;

  /// No description provided for @adminVendorCommissionPercent.
  ///
  /// In en, this message translates to:
  /// **'Vendor commission %'**
  String get adminVendorCommissionPercent;

  /// No description provided for @adminSaveCommission.
  ///
  /// In en, this message translates to:
  /// **'Save rates'**
  String get adminSaveCommission;

  /// No description provided for @adminCommissionSaved.
  ///
  /// In en, this message translates to:
  /// **'Commission rates saved'**
  String get adminCommissionSaved;

  /// No description provided for @adminTemplatesSection.
  ///
  /// In en, this message translates to:
  /// **'Invitation templates'**
  String get adminTemplatesSection;

  /// No description provided for @adminAddTemplate.
  ///
  /// In en, this message translates to:
  /// **'Add template'**
  String get adminAddTemplate;

  /// No description provided for @adminSaveTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save template'**
  String get adminSaveTemplate;

  /// No description provided for @adminTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get adminTemplateTitle;

  /// No description provided for @adminTemplateBodyEn.
  ///
  /// In en, this message translates to:
  /// **'Body (English)'**
  String get adminTemplateBodyEn;

  /// No description provided for @adminTemplateBodyAm.
  ///
  /// In en, this message translates to:
  /// **'Body (Amharic)'**
  String get adminTemplateBodyAm;

  /// No description provided for @adminNoTemplates.
  ///
  /// In en, this message translates to:
  /// **'No templates yet.'**
  String get adminNoTemplates;

  /// No description provided for @adminReportsSection.
  ///
  /// In en, this message translates to:
  /// **'Reported content'**
  String get adminReportsSection;

  /// No description provided for @adminNoReports.
  ///
  /// In en, this message translates to:
  /// **'No reports.'**
  String get adminNoReports;

  /// No description provided for @adminReportReviewing.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewing'**
  String get adminReportReviewing;

  /// No description provided for @adminReportResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get adminReportResolved;

  /// No description provided for @adminReportDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get adminReportDismissed;

  /// No description provided for @reportVendor.
  ///
  /// In en, this message translates to:
  /// **'Report vendor'**
  String get reportVendor;

  /// No description provided for @reportReasonDefault.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate or misleading listing'**
  String get reportReasonDefault;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Report submitted'**
  String get reportSubmitted;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit report'**
  String get reportFailed;

  /// No description provided for @printOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Print orders'**
  String get printOrdersTitle;

  /// No description provided for @printOrdersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No print orders yet.'**
  String get printOrdersEmpty;

  /// No description provided for @printOrdersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load print orders.'**
  String get printOrdersLoadError;

  /// No description provided for @printOrderCreate.
  ///
  /// In en, this message translates to:
  /// **'Request printing'**
  String get printOrderCreate;

  /// No description provided for @printOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Order physical invitations from a registered invitation-printing vendor.'**
  String get printOrderHint;

  /// No description provided for @printSelectVendor.
  ///
  /// In en, this message translates to:
  /// **'Printing vendor'**
  String get printSelectVendor;

  /// No description provided for @printNoPrintingVendors.
  ///
  /// In en, this message translates to:
  /// **'No invitation-printing vendors registered yet.'**
  String get printNoPrintingVendors;

  /// No description provided for @printSelectTemplate.
  ///
  /// In en, this message translates to:
  /// **'Template (optional)'**
  String get printSelectTemplate;

  /// No description provided for @printQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get printQuantity;

  /// No description provided for @printOrderSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit order'**
  String get printOrderSubmit;

  /// No description provided for @printOrderCreated.
  ///
  /// In en, this message translates to:
  /// **'Print order submitted'**
  String get printOrderCreated;

  /// No description provided for @printStatusRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get printStatusRequested;

  /// No description provided for @printStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get printStatusAccepted;

  /// No description provided for @printStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get printStatusInProgress;

  /// No description provided for @printStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get printStatusCompleted;

  /// No description provided for @printStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get printStatusCancelled;

  /// No description provided for @weddingDayModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Wedding day mode'**
  String get weddingDayModeTitle;

  /// No description provided for @dashboardActionWeddingDay.
  ///
  /// In en, this message translates to:
  /// **'Wedding day'**
  String get dashboardActionWeddingDay;

  /// No description provided for @weddingDaySchedule.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get weddingDaySchedule;

  /// No description provided for @weddingDayCeremony.
  ///
  /// In en, this message translates to:
  /// **'Ceremony'**
  String get weddingDayCeremony;

  /// No description provided for @weddingDayReception.
  ///
  /// In en, this message translates to:
  /// **'Reception'**
  String get weddingDayReception;

  /// No description provided for @weddingDayVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get weddingDayVenue;

  /// No description provided for @weddingDayNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get weddingDayNotSet;

  /// No description provided for @weddingDayImportantTasks.
  ///
  /// In en, this message translates to:
  /// **'Important tasks'**
  String get weddingDayImportantTasks;

  /// No description provided for @weddingDayNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No open tasks for today.'**
  String get weddingDayNoTasks;

  /// No description provided for @weddingDayVendorContacts.
  ///
  /// In en, this message translates to:
  /// **'Vendor contacts'**
  String get weddingDayVendorContacts;

  /// No description provided for @weddingDayNoVendors.
  ///
  /// In en, this message translates to:
  /// **'No active vendor bookings.'**
  String get weddingDayNoVendors;

  /// No description provided for @weddingDayPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get weddingDayPhotography;

  /// No description provided for @weddingDayDecorations.
  ///
  /// In en, this message translates to:
  /// **'Decorations'**
  String get weddingDayDecorations;

  /// No description provided for @weddingDayPayments.
  ///
  /// In en, this message translates to:
  /// **'Payment reminders'**
  String get weddingDayPayments;

  /// No description provided for @weddingDayNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No pending payments.'**
  String get weddingDayNoPayments;

  /// No description provided for @weddingDayEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts'**
  String get weddingDayEmergency;

  /// No description provided for @weddingDayCouplePhone.
  ///
  /// In en, this message translates to:
  /// **'Couple phone'**
  String get weddingDayCouplePhone;

  /// No description provided for @weddingDayNoEmergency.
  ///
  /// In en, this message translates to:
  /// **'No emergency contact saved yet.'**
  String get weddingDayNoEmergency;

  /// No description provided for @vendorServiceImageUrl.
  ///
  /// In en, this message translates to:
  /// **'Photo / template URL'**
  String get vendorServiceImageUrl;

  /// No description provided for @vendorServiceImageUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Paste image link (optional sample photo)'**
  String get vendorServiceImageUrlHint;

  /// No description provided for @vendorPickPortfolioPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add previous work photos'**
  String get vendorPickPortfolioPhotos;

  /// No description provided for @vendorPortfolioHint.
  ///
  /// In en, this message translates to:
  /// **'Upload photos of your past work so couples can see quality.'**
  String get vendorPortfolioHint;

  /// No description provided for @imageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload image. Check Storage rules and network.'**
  String get imageUploadFailed;

  /// No description provided for @imagesSelected.
  ///
  /// In en, this message translates to:
  /// **'photos selected'**
  String get imagesSelected;

  /// No description provided for @invitationAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo on card (optional)'**
  String get invitationAddPhoto;

  /// No description provided for @invitationTextOnly.
  ///
  /// In en, this message translates to:
  /// **'Text only (no photo)'**
  String get invitationTextOnly;

  /// No description provided for @vendorCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get vendorCategory;

  /// No description provided for @vendorDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get vendorDescription;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @subscriptionPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription payment'**
  String get subscriptionPayTitle;

  /// No description provided for @subscriptionPayLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the vendor profile.'**
  String get subscriptionPayLoadError;

  /// No description provided for @subscriptionVendorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Vendor not found'**
  String get subscriptionVendorNotFound;

  /// No description provided for @subscriptionOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner of this vendor profile can pay its subscription.'**
  String get subscriptionOwnerOnly;

  /// No description provided for @subscriptionListed.
  ///
  /// In en, this message translates to:
  /// **'Listed for couples'**
  String get subscriptionListed;

  /// No description provided for @subscriptionNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not listed right now'**
  String get subscriptionNotListed;

  /// No description provided for @subscriptionVisibilityNote.
  ///
  /// In en, this message translates to:
  /// **'Your payment keeps your business visible to couples. After your free trial and grace days, your profile is hidden until you pay.'**
  String get subscriptionVisibilityNote;

  /// No description provided for @subscriptionPaidUntil.
  ///
  /// In en, this message translates to:
  /// **'Paid until: {date}'**
  String subscriptionPaidUntil(String date);

  /// No description provided for @subscriptionPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment waiting for approval'**
  String get subscriptionPendingTitle;

  /// No description provided for @subscriptionPendingTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction: {id}'**
  String subscriptionPendingTransaction(String id);

  /// No description provided for @subscriptionPendingWait.
  ///
  /// In en, this message translates to:
  /// **'An admin will check it. Please wait — you cannot submit another payment until this one is decided.'**
  String get subscriptionPendingWait;

  /// No description provided for @subscriptionRejected.
  ///
  /// In en, this message translates to:
  /// **'Your last payment was rejected.{reasonPart} You can submit a new payment below.'**
  String subscriptionRejected(String reasonPart);

  /// No description provided for @subscriptionChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get subscriptionChoosePlan;

  /// No description provided for @subscriptionPlanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly — {fee}'**
  String subscriptionPlanMonthly(String fee);

  /// No description provided for @subscriptionPlanMonthlyCovers.
  ///
  /// In en, this message translates to:
  /// **'Covers 30 days'**
  String get subscriptionPlanMonthlyCovers;

  /// No description provided for @subscriptionPlanAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual — {fee}'**
  String subscriptionPlanAnnual(String fee);

  /// No description provided for @subscriptionPlanAnnualCovers.
  ///
  /// In en, this message translates to:
  /// **'Covers 12 months (2 months free)'**
  String get subscriptionPlanAnnualCovers;

  /// No description provided for @subscriptionPayErkabHere.
  ///
  /// In en, this message translates to:
  /// **'Pay Erkab here'**
  String get subscriptionPayErkabHere;

  /// No description provided for @subscriptionDetailsNotSet.
  ///
  /// In en, this message translates to:
  /// **'Payment details are not set yet. Ask Erkab to set them before you pay.'**
  String get subscriptionDetailsNotSet;

  /// No description provided for @subscriptionHowDidYouPay.
  ///
  /// In en, this message translates to:
  /// **'How did you pay?'**
  String get subscriptionHowDidYouPay;

  /// No description provided for @subscriptionMethodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer (CBE / BOA)'**
  String get subscriptionMethodBankTransfer;

  /// No description provided for @subscriptionTransactionIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get subscriptionTransactionIdLabel;

  /// No description provided for @subscriptionTransactionIdHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the transaction ID here'**
  String get subscriptionTransactionIdHint;

  /// No description provided for @subscriptionAddReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add receipt screenshot (optional)'**
  String get subscriptionAddReceipt;

  /// No description provided for @subscriptionReceiptUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Receipt upload failed. Try again.'**
  String get subscriptionReceiptUploadFailed;

  /// No description provided for @subscriptionReceiptAdded.
  ///
  /// In en, this message translates to:
  /// **'Receipt added'**
  String get subscriptionReceiptAdded;

  /// No description provided for @subscriptionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get subscriptionRemove;

  /// No description provided for @subscriptionEnterTransactionId.
  ///
  /// In en, this message translates to:
  /// **'Enter the transaction ID first.'**
  String get subscriptionEnterTransactionId;

  /// No description provided for @subscriptionSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Payment submitted. Waiting for admin approval.'**
  String get subscriptionSubmitted;

  /// No description provided for @subscriptionSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit. Please try again.'**
  String get subscriptionSubmitFailed;

  /// No description provided for @subscriptionSubmitPayment.
  ///
  /// In en, this message translates to:
  /// **'Submit {fee} payment'**
  String subscriptionSubmitPayment(String fee);

  /// No description provided for @subscriptionCopyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get subscriptionCopyNumber;

  /// No description provided for @subscriptionNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'{label} number copied'**
  String subscriptionNumberCopied(String label);

  /// No description provided for @subscriptionLoadPricesError.
  ///
  /// In en, this message translates to:
  /// **'Could not load prices. Please try again.'**
  String get subscriptionLoadPricesError;

  /// No description provided for @vendorContactAfterBooking.
  ///
  /// In en, this message translates to:
  /// **'Phone number and email are shown after you request a booking.'**
  String get vendorContactAfterBooking;

  /// No description provided for @bookingBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get bookingBooked;

  /// No description provided for @bookingRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get bookingRequestSent;

  /// No description provided for @bookingPaymentSummary.
  ///
  /// In en, this message translates to:
  /// **'Received {received} of {price} · Remaining {remaining}'**
  String bookingPaymentSummary(String received, String price, String remaining);

  /// No description provided for @bookingPaymentPaidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get bookingPaymentPaidInFull;

  /// No description provided for @paymentStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get paymentStatusRejected;

  /// No description provided for @paymentAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get paymentAccept;

  /// No description provided for @paymentReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get paymentReject;

  /// No description provided for @paymentWaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get paymentWaitingConfirmation;

  /// No description provided for @paymentReceiptOptional.
  ///
  /// In en, this message translates to:
  /// **'Receipt photo (optional)'**
  String get paymentReceiptOptional;

  /// No description provided for @paymentDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get paymentDate;

  /// No description provided for @paymentChooseBooking.
  ///
  /// In en, this message translates to:
  /// **'Choose booking'**
  String get paymentChooseBooking;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get paymentStatus;

  /// No description provided for @paymentDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete payment'**
  String get paymentDelete;

  /// No description provided for @paymentDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment record? This cannot be undone.'**
  String get paymentDeleteConfirm;

  /// No description provided for @paymentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Payment updated'**
  String get paymentUpdated;

  /// No description provided for @paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get paymentDeleted;

  /// No description provided for @bookingAgreedPrice.
  ///
  /// In en, this message translates to:
  /// **'Agreed price (ETB)'**
  String get bookingAgreedPrice;

  /// No description provided for @bookingAgreed.
  ///
  /// In en, this message translates to:
  /// **'Agreed'**
  String get bookingAgreed;

  /// No description provided for @bookingNotAgreed.
  ///
  /// In en, this message translates to:
  /// **'Not Agreed'**
  String get bookingNotAgreed;

  /// No description provided for @bookingAgreementHint.
  ///
  /// In en, this message translates to:
  /// **'Did you agree with the vendor after your visit?'**
  String get bookingAgreementHint;

  /// No description provided for @bookingPayNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay now or later'**
  String get bookingPayNowTitle;

  /// No description provided for @bookingPayNowBody.
  ///
  /// In en, this message translates to:
  /// **'Do ypu want to record the payment now, or later?'**
  String get bookingPayNowBody;

  /// No description provided for @bookingPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get bookingPayNow;

  /// No description provided for @bookingPayLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get bookingPayLater;

  /// No description provided for @taskCatVideography.
  ///
  /// In en, this message translates to:
  /// **'Videography'**
  String get taskCatVideography;

  /// No description provided for @taskCatTransportation.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get taskCatTransportation;

  /// No description provided for @taskCatCake.
  ///
  /// In en, this message translates to:
  /// **'Cake'**
  String get taskCatCake;

  /// No description provided for @taskCatMusic.
  ///
  /// In en, this message translates to:
  /// **'Music / DJ'**
  String get taskCatMusic;

  /// No description provided for @agreedPriceNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment saved, but the agreed price did not save. Make sure the Firestore rules are published.'**
  String get agreedPriceNotSaved;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support chat'**
  String get supportTitle;

  /// No description provided for @supportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask anything on Telegram'**
  String get supportSubtitle;

  /// No description provided for @serviceFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get serviceFree;

  /// No description provided for @serviceFreeOption.
  ///
  /// In en, this message translates to:
  /// **'Free service'**
  String get serviceFreeOption;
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
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ta'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In ta, this message translates to:
  /// **'வசூல் PRO'**
  String get appTitle;

  /// No description provided for @splashTagline.
  ///
  /// In ta, this message translates to:
  /// **'தமிழ்நாடு நிதி வசூல் மேலாண்மை'**
  String get splashTagline;

  /// No description provided for @login.
  ///
  /// In ta, this message translates to:
  /// **'உள்நுழை'**
  String get login;

  /// No description provided for @username.
  ///
  /// In ta, this message translates to:
  /// **'பயனர் பெயர்'**
  String get username;

  /// No description provided for @password.
  ///
  /// In ta, this message translates to:
  /// **'கடவுச்சொல்'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In ta, this message translates to:
  /// **'கடவுச்சொல் மறந்துவிட்டதா?'**
  String get forgotPassword;

  /// No description provided for @rememberLogin.
  ///
  /// In ta, this message translates to:
  /// **'உள்நுழைவை நினைவில் வை'**
  String get rememberLogin;

  /// No description provided for @pinLogin.
  ///
  /// In ta, this message translates to:
  /// **'PIN உள்நுழைவு'**
  String get pinLogin;

  /// No description provided for @fingerprintLogin.
  ///
  /// In ta, this message translates to:
  /// **'கைரேகை உள்நுழைவு'**
  String get fingerprintLogin;

  /// No description provided for @otpLogin.
  ///
  /// In ta, this message translates to:
  /// **'OTP உள்நுழைவு'**
  String get otpLogin;

  /// No description provided for @navCollection.
  ///
  /// In ta, this message translates to:
  /// **'வசூல்'**
  String get navCollection;

  /// No description provided for @navExpense.
  ///
  /// In ta, this message translates to:
  /// **'செலவு'**
  String get navExpense;

  /// No description provided for @navCustomers.
  ///
  /// In ta, this message translates to:
  /// **'வாடிக்கையாளர்கள்'**
  String get navCustomers;

  /// No description provided for @navReports.
  ///
  /// In ta, this message translates to:
  /// **'அறிக்கைகள்'**
  String get navReports;

  /// No description provided for @navSettings.
  ///
  /// In ta, this message translates to:
  /// **'அமைப்புகள்'**
  String get navSettings;

  /// No description provided for @dashboard.
  ///
  /// In ta, this message translates to:
  /// **'முகப்பு'**
  String get dashboard;

  /// No description provided for @totalCustomers.
  ///
  /// In ta, this message translates to:
  /// **'மொத்த வாடிக்கையாளர்கள்'**
  String get totalCustomers;

  /// No description provided for @activeLoans.
  ///
  /// In ta, this message translates to:
  /// **'செயலில் உள்ள கடன்கள்'**
  String get activeLoans;

  /// No description provided for @todayCollection.
  ///
  /// In ta, this message translates to:
  /// **'இன்றைய வசூல்'**
  String get todayCollection;

  /// No description provided for @weekCollection.
  ///
  /// In ta, this message translates to:
  /// **'இந்த வார வசூல்'**
  String get weekCollection;

  /// No description provided for @monthCollection.
  ///
  /// In ta, this message translates to:
  /// **'இந்த மாத வசூல்'**
  String get monthCollection;

  /// No description provided for @outstandingAmount.
  ///
  /// In ta, this message translates to:
  /// **'நிலுவை தொகை'**
  String get outstandingAmount;

  /// No description provided for @overdueInstallments.
  ///
  /// In ta, this message translates to:
  /// **'தாமத தவணைகள்'**
  String get overdueInstallments;

  /// No description provided for @completedLoans.
  ///
  /// In ta, this message translates to:
  /// **'முடிக்கப்பட்ட கடன்கள்'**
  String get completedLoans;

  /// No description provided for @collectionGrowth.
  ///
  /// In ta, this message translates to:
  /// **'வசூல் வளர்ச்சி'**
  String get collectionGrowth;

  /// No description provided for @areaPerformance.
  ///
  /// In ta, this message translates to:
  /// **'ஊர் வாரியான செயல்திறன்'**
  String get areaPerformance;

  /// No description provided for @collectorPerformance.
  ///
  /// In ta, this message translates to:
  /// **'வசூலிப்பாளர் செயல்திறன்'**
  String get collectorPerformance;

  /// No description provided for @customer.
  ///
  /// In ta, this message translates to:
  /// **'வாடிக்கையாளர்'**
  String get customer;

  /// No description provided for @customers.
  ///
  /// In ta, this message translates to:
  /// **'வாடிக்கையாளர்கள்'**
  String get customers;

  /// No description provided for @newCustomer.
  ///
  /// In ta, this message translates to:
  /// **'புதிய வாடிக்கையாளர்'**
  String get newCustomer;

  /// No description provided for @customerName.
  ///
  /// In ta, this message translates to:
  /// **'வாடிக்கையாளர் பெயர்'**
  String get customerName;

  /// No description provided for @fatherName.
  ///
  /// In ta, this message translates to:
  /// **'தந்தை பெயர்'**
  String get fatherName;

  /// No description provided for @phone.
  ///
  /// In ta, this message translates to:
  /// **'கைபேசி எண்'**
  String get phone;

  /// No description provided for @altPhone.
  ///
  /// In ta, this message translates to:
  /// **'மாற்று கைபேசி எண்'**
  String get altPhone;

  /// No description provided for @address.
  ///
  /// In ta, this message translates to:
  /// **'முகவரி'**
  String get address;

  /// No description provided for @aadhar.
  ///
  /// In ta, this message translates to:
  /// **'ஆதார் எண்'**
  String get aadhar;

  /// No description provided for @area.
  ///
  /// In ta, this message translates to:
  /// **'ஊர்'**
  String get area;

  /// No description provided for @collector.
  ///
  /// In ta, this message translates to:
  /// **'வசூலிப்பாளர்'**
  String get collector;

  /// No description provided for @notes.
  ///
  /// In ta, this message translates to:
  /// **'குறிப்புகள்'**
  String get notes;

  /// No description provided for @photo.
  ///
  /// In ta, this message translates to:
  /// **'புகைப்படம்'**
  String get photo;

  /// No description provided for @search.
  ///
  /// In ta, this message translates to:
  /// **'தேடுக'**
  String get search;

  /// No description provided for @save.
  ///
  /// In ta, this message translates to:
  /// **'சேமி'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ta, this message translates to:
  /// **'ரத்து செய்'**
  String get cancel;

  /// No description provided for @submit.
  ///
  /// In ta, this message translates to:
  /// **'சமர்ப்பி'**
  String get submit;

  /// No description provided for @delete.
  ///
  /// In ta, this message translates to:
  /// **'நீக்கு'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In ta, this message translates to:
  /// **'திருத்து'**
  String get edit;

  /// No description provided for @loan.
  ///
  /// In ta, this message translates to:
  /// **'கடன்'**
  String get loan;

  /// No description provided for @newLoan.
  ///
  /// In ta, this message translates to:
  /// **'புதிய கடன்'**
  String get newLoan;

  /// No description provided for @loanAmount.
  ///
  /// In ta, this message translates to:
  /// **'கடன் தொகை'**
  String get loanAmount;

  /// No description provided for @interestRate.
  ///
  /// In ta, this message translates to:
  /// **'வட்டி சதவீதம்'**
  String get interestRate;

  /// No description provided for @durationWeeks.
  ///
  /// In ta, this message translates to:
  /// **'காலம் (வாரங்கள்)'**
  String get durationWeeks;

  /// No description provided for @processingFee.
  ///
  /// In ta, this message translates to:
  /// **'செயலாக்க கட்டணம்'**
  String get processingFee;

  /// No description provided for @loanDate.
  ///
  /// In ta, this message translates to:
  /// **'கடன் தேதி'**
  String get loanDate;

  /// No description provided for @interestAmount.
  ///
  /// In ta, this message translates to:
  /// **'வட்டி தொகை'**
  String get interestAmount;

  /// No description provided for @totalRepayment.
  ///
  /// In ta, this message translates to:
  /// **'மொத்த திருப்பிச் செலுத்த வேண்டிய தொகை'**
  String get totalRepayment;

  /// No description provided for @weeklyInstallment.
  ///
  /// In ta, this message translates to:
  /// **'வார தவணை'**
  String get weeklyInstallment;

  /// No description provided for @weeks.
  ///
  /// In ta, this message translates to:
  /// **'வாரங்கள்'**
  String get weeks;

  /// No description provided for @total.
  ///
  /// In ta, this message translates to:
  /// **'மொத்தம்'**
  String get total;

  /// No description provided for @collection.
  ///
  /// In ta, this message translates to:
  /// **'வசூல்'**
  String get collection;

  /// No description provided for @todayCollectionTitle.
  ///
  /// In ta, this message translates to:
  /// **'இன்றைய வசூல்'**
  String get todayCollectionTitle;

  /// No description provided for @date.
  ///
  /// In ta, this message translates to:
  /// **'தேதி'**
  String get date;

  /// No description provided for @amount.
  ///
  /// In ta, this message translates to:
  /// **'தொகை'**
  String get amount;

  /// No description provided for @quickPay.
  ///
  /// In ta, this message translates to:
  /// **'விரைவு வசூல்'**
  String get quickPay;

  /// No description provided for @partialPayment.
  ///
  /// In ta, this message translates to:
  /// **'பகுதி செலுத்துதல்'**
  String get partialPayment;

  /// No description provided for @advancePayment.
  ///
  /// In ta, this message translates to:
  /// **'முன்கூட்டிய செலுத்துதல்'**
  String get advancePayment;

  /// No description provided for @penaltyCollection.
  ///
  /// In ta, this message translates to:
  /// **'அபராத வசூல்'**
  String get penaltyCollection;

  /// No description provided for @collectionHistory.
  ///
  /// In ta, this message translates to:
  /// **'வசூல் வரலாறு'**
  String get collectionHistory;

  /// No description provided for @paid.
  ///
  /// In ta, this message translates to:
  /// **'செலுத்தப்பட்டது'**
  String get paid;

  /// No description provided for @pending.
  ///
  /// In ta, this message translates to:
  /// **'நிலுவை'**
  String get pending;

  /// No description provided for @partialPaid.
  ///
  /// In ta, this message translates to:
  /// **'பகுதி செலுத்தப்பட்டது'**
  String get partialPaid;

  /// No description provided for @overdue.
  ///
  /// In ta, this message translates to:
  /// **'தாமதமானது'**
  String get overdue;

  /// No description provided for @outstanding.
  ///
  /// In ta, this message translates to:
  /// **'நிலுவை'**
  String get outstanding;

  /// No description provided for @expense.
  ///
  /// In ta, this message translates to:
  /// **'செலவு'**
  String get expense;

  /// No description provided for @newExpense.
  ///
  /// In ta, this message translates to:
  /// **'புதிய செலவு'**
  String get newExpense;

  /// No description provided for @expenseCategoryFuel.
  ///
  /// In ta, this message translates to:
  /// **'எரிபொருள்'**
  String get expenseCategoryFuel;

  /// No description provided for @expenseCategoryTravel.
  ///
  /// In ta, this message translates to:
  /// **'பயணம்'**
  String get expenseCategoryTravel;

  /// No description provided for @expenseCategorySalary.
  ///
  /// In ta, this message translates to:
  /// **'சம்பளம்'**
  String get expenseCategorySalary;

  /// No description provided for @expenseCategoryOffice.
  ///
  /// In ta, this message translates to:
  /// **'அலுவலக செலவு'**
  String get expenseCategoryOffice;

  /// No description provided for @expenseCategoryOther.
  ///
  /// In ta, this message translates to:
  /// **'பிற செலவுகள்'**
  String get expenseCategoryOther;

  /// No description provided for @reports.
  ///
  /// In ta, this message translates to:
  /// **'அறிக்கைகள்'**
  String get reports;

  /// No description provided for @todayReport.
  ///
  /// In ta, this message translates to:
  /// **'இன்றைய அறிக்கை'**
  String get todayReport;

  /// No description provided for @weekReport.
  ///
  /// In ta, this message translates to:
  /// **'வார அறிக்கை'**
  String get weekReport;

  /// No description provided for @monthReport.
  ///
  /// In ta, this message translates to:
  /// **'மாத அறிக்கை'**
  String get monthReport;

  /// No description provided for @yearReport.
  ///
  /// In ta, this message translates to:
  /// **'வருட அறிக்கை'**
  String get yearReport;

  /// No description provided for @collectionReport.
  ///
  /// In ta, this message translates to:
  /// **'வசூல் அறிக்கை'**
  String get collectionReport;

  /// No description provided for @outstandingReport.
  ///
  /// In ta, this message translates to:
  /// **'நிலுவை அறிக்கை'**
  String get outstandingReport;

  /// No description provided for @areaReport.
  ///
  /// In ta, this message translates to:
  /// **'ஊர் அறிக்கை'**
  String get areaReport;

  /// No description provided for @collectorReport.
  ///
  /// In ta, this message translates to:
  /// **'வசூலிப்பாளர் அறிக்கை'**
  String get collectorReport;

  /// No description provided for @financeReport.
  ///
  /// In ta, this message translates to:
  /// **'நிதி அறிக்கை'**
  String get financeReport;

  /// No description provided for @exportPdf.
  ///
  /// In ta, this message translates to:
  /// **'PDF ஏற்றுமதி'**
  String get exportPdf;

  /// No description provided for @exportExcel.
  ///
  /// In ta, this message translates to:
  /// **'Excel ஏற்றுமதி'**
  String get exportExcel;

  /// No description provided for @exportCsv.
  ///
  /// In ta, this message translates to:
  /// **'CSV ஏற்றுமதி'**
  String get exportCsv;

  /// No description provided for @settings.
  ///
  /// In ta, this message translates to:
  /// **'அமைப்புகள்'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In ta, this message translates to:
  /// **'மொழி'**
  String get language;

  /// No description provided for @tamil.
  ///
  /// In ta, this message translates to:
  /// **'தமிழ்'**
  String get tamil;

  /// No description provided for @english.
  ///
  /// In ta, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @theme.
  ///
  /// In ta, this message translates to:
  /// **'தீம்'**
  String get theme;

  /// No description provided for @lightTheme.
  ///
  /// In ta, this message translates to:
  /// **'வெளிச்சம்'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In ta, this message translates to:
  /// **'இருள்'**
  String get darkTheme;

  /// No description provided for @security.
  ///
  /// In ta, this message translates to:
  /// **'பாதுகாப்பு'**
  String get security;

  /// No description provided for @pinLock.
  ///
  /// In ta, this message translates to:
  /// **'PIN பூட்டு'**
  String get pinLock;

  /// No description provided for @fingerprintLock.
  ///
  /// In ta, this message translates to:
  /// **'கைரேகை பூட்டு'**
  String get fingerprintLock;

  /// No description provided for @backup.
  ///
  /// In ta, this message translates to:
  /// **'காப்புப்பிரதி'**
  String get backup;

  /// No description provided for @restore.
  ///
  /// In ta, this message translates to:
  /// **'மீட்டமை'**
  String get restore;

  /// No description provided for @importData.
  ///
  /// In ta, this message translates to:
  /// **'தரவு இறக்குமதி'**
  String get importData;

  /// No description provided for @exportData.
  ///
  /// In ta, this message translates to:
  /// **'தரவு ஏற்றுமதி'**
  String get exportData;

  /// No description provided for @aboutApp.
  ///
  /// In ta, this message translates to:
  /// **'பயன்பாடு பற்றி'**
  String get aboutApp;

  /// No description provided for @version.
  ///
  /// In ta, this message translates to:
  /// **'பதிப்பு'**
  String get version;

  /// No description provided for @areaManagement.
  ///
  /// In ta, this message translates to:
  /// **'ஊர் நிர்வாகம்'**
  String get areaManagement;

  /// No description provided for @newArea.
  ///
  /// In ta, this message translates to:
  /// **'புதிய ஊர்'**
  String get newArea;

  /// No description provided for @areaName.
  ///
  /// In ta, this message translates to:
  /// **'ஊர் பெயர்'**
  String get areaName;

  /// No description provided for @description.
  ///
  /// In ta, this message translates to:
  /// **'விளக்வம்'**
  String get description;

  /// No description provided for @overview.
  ///
  /// In ta, this message translates to:
  /// **'மேலோட்டம்'**
  String get overview;

  /// No description provided for @loans.
  ///
  /// In ta, this message translates to:
  /// **'கடன்கள்'**
  String get loans;

  /// No description provided for @collections.
  ///
  /// In ta, this message translates to:
  /// **'வசூல்கள்'**
  String get collections;

  /// No description provided for @documents.
  ///
  /// In ta, this message translates to:
  /// **'ஆவணங்கள்'**
  String get documents;

  /// No description provided for @loanHistory.
  ///
  /// In ta, this message translates to:
  /// **'கடன் வரலாறு'**
  String get loanHistory;

  /// No description provided for @nextDueDate.
  ///
  /// In ta, this message translates to:
  /// **'அடுத்த தவணை தேதி'**
  String get nextDueDate;

  /// No description provided for @totalPaid.
  ///
  /// In ta, this message translates to:
  /// **'மொத்தம் செலுத்தியது'**
  String get totalPaid;

  /// No description provided for @remainingAmount.
  ///
  /// In ta, this message translates to:
  /// **'மீதமுள்ள தொகை'**
  String get remainingAmount;

  /// No description provided for @receipt.
  ///
  /// In ta, this message translates to:
  /// **'ரசீது'**
  String get receipt;

  /// No description provided for @receiptNumber.
  ///
  /// In ta, this message translates to:
  /// **'ரசீது எண்'**
  String get receiptNumber;

  /// No description provided for @loanNumber.
  ///
  /// In ta, this message translates to:
  /// **'கடன் எண்'**
  String get loanNumber;

  /// No description provided for @balanceAmount.
  ///
  /// In ta, this message translates to:
  /// **'மீத தொகை'**
  String get balanceAmount;

  /// No description provided for @print.
  ///
  /// In ta, this message translates to:
  /// **'அச்சிடு'**
  String get print;

  /// No description provided for @download.
  ///
  /// In ta, this message translates to:
  /// **'பதிவிறக்கம்'**
  String get download;

  /// No description provided for @shareWhatsApp.
  ///
  /// In ta, this message translates to:
  /// **'WhatsApp பகிர்'**
  String get shareWhatsApp;

  /// No description provided for @callCustomer.
  ///
  /// In ta, this message translates to:
  /// **'அழை'**
  String get callCustomer;

  /// No description provided for @whatsappCustomer.
  ///
  /// In ta, this message translates to:
  /// **'WhatsApp'**
  String get whatsappCustomer;

  /// No description provided for @routePlanning.
  ///
  /// In ta, this message translates to:
  /// **'வழி திட்டமிடல்'**
  String get routePlanning;

  /// No description provided for @nearestCustomer.
  ///
  /// In ta, this message translates to:
  /// **'அருகிலுள்ள வாடிக்கையாளர்'**
  String get nearestCustomer;

  /// No description provided for @globalSearch.
  ///
  /// In ta, this message translates to:
  /// **'உலகளாவிய தேடல்'**
  String get globalSearch;

  /// No description provided for @loanClosure.
  ///
  /// In ta, this message translates to:
  /// **'கடன் மூடுதல்'**
  String get loanClosure;

  /// No description provided for @activityLogs.
  ///
  /// In ta, this message translates to:
  /// **'செயல்பாட்டு பதிவுகள்'**
  String get activityLogs;

  /// No description provided for @auditLogs.
  ///
  /// In ta, this message translates to:
  /// **'தணிக்கை பதிவுகள்'**
  String get auditLogs;

  /// No description provided for @noData.
  ///
  /// In ta, this message translates to:
  /// **'தரவு இல்லை'**
  String get noData;

  /// No description provided for @loading.
  ///
  /// In ta, this message translates to:
  /// **'ஏற்றுகிறது...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In ta, this message translates to:
  /// **'பிழை'**
  String get error;

  /// No description provided for @success.
  ///
  /// In ta, this message translates to:
  /// **'வெற்றி'**
  String get success;

  /// No description provided for @confirmDelete.
  ///
  /// In ta, this message translates to:
  /// **'நீக்க உறுதியா?'**
  String get confirmDelete;

  /// No description provided for @offlineMode.
  ///
  /// In ta, this message translates to:
  /// **'ஆஃப்லைன் பயன்முறை'**
  String get offlineMode;

  /// No description provided for @syncing.
  ///
  /// In ta, this message translates to:
  /// **'ஒத்திசைக்கிறது...'**
  String get syncing;

  /// No description provided for @syncComplete.
  ///
  /// In ta, this message translates to:
  /// **'ஒத்திசைவு முடிந்தது'**
  String get syncComplete;

  /// No description provided for @filters.
  ///
  /// In ta, this message translates to:
  /// **'வடிகட்டிகள்'**
  String get filters;

  /// No description provided for @dateRange.
  ///
  /// In ta, this message translates to:
  /// **'தேதி வரம்பு'**
  String get dateRange;

  /// No description provided for @fromDate.
  ///
  /// In ta, this message translates to:
  /// **'தொடக்க தேதி'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In ta, this message translates to:
  /// **'முடிவு தேதி'**
  String get toDate;

  /// No description provided for @selectCustomer.
  ///
  /// In ta, this message translates to:
  /// **'வாடிக்கையாளரைத் தேர்ந்தெடு'**
  String get selectCustomer;

  /// No description provided for @selectArea.
  ///
  /// In ta, this message translates to:
  /// **'ஊரைத் தேர்ந்தெடு'**
  String get selectArea;

  /// No description provided for @selectCollector.
  ///
  /// In ta, this message translates to:
  /// **'வசூலிப்பாளரைத் தேர்ந்தெடு'**
  String get selectCollector;

  /// No description provided for @createUser.
  ///
  /// In ta, this message translates to:
  /// **'பயனர் உருவாக்கு'**
  String get createUser;

  /// No description provided for @createCollector.
  ///
  /// In ta, this message translates to:
  /// **'வசூலிப்பாளர் உருவாக்கு'**
  String get createCollector;

  /// No description provided for @admin.
  ///
  /// In ta, this message translates to:
  /// **'நிர்வாகி'**
  String get admin;

  /// No description provided for @role.
  ///
  /// In ta, this message translates to:
  /// **'பங்கு'**
  String get role;

  /// No description provided for @logout.
  ///
  /// In ta, this message translates to:
  /// **'வெளியேறு'**
  String get logout;

  /// No description provided for @welcomeBack.
  ///
  /// In ta, this message translates to:
  /// **'மீண்டும் வரவேற்கிறோம்'**
  String get welcomeBack;

  /// No description provided for @invalidCredentials.
  ///
  /// In ta, this message translates to:
  /// **'தவறான பயனர் பெயர் அல்லது கடவுச்சொல்'**
  String get invalidCredentials;

  /// No description provided for @enterPin.
  ///
  /// In ta, this message translates to:
  /// **'PIN உள்ளிடவும்'**
  String get enterPin;

  /// No description provided for @setPin.
  ///
  /// In ta, this message translates to:
  /// **'PIN அமைக்கவும்'**
  String get setPin;

  /// No description provided for @confirmPin.
  ///
  /// In ta, this message translates to:
  /// **'PIN உறுதிப்படுத்தவும்'**
  String get confirmPin;

  /// No description provided for @camera.
  ///
  /// In ta, this message translates to:
  /// **'கேமரா'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In ta, this message translates to:
  /// **'கேலரி'**
  String get gallery;

  /// No description provided for @weekLabel.
  ///
  /// In ta, this message translates to:
  /// **'வாரம் {number}'**
  String weekLabel(int number);

  /// No description provided for @currencyFormat.
  ///
  /// In ta, this message translates to:
  /// **'₹{amount}'**
  String currencyFormat(String amount);

  /// No description provided for @paymentConfirmation.
  ///
  /// In ta, this message translates to:
  /// **'உங்கள் ₹{amount} கட்டணம் {date} அன்று பதிவு செய்யப்பட்டது. நன்றி!'**
  String paymentConfirmation(String amount, String date);

  /// No description provided for @dueReminder.
  ///
  /// In ta, this message translates to:
  /// **'அன்புள்ள {name}, உங்கள் ₹{amount} வார தவணை {date} அன்று செலுத்த வேண்டும்.'**
  String dueReminder(String name, String amount, String date);

  /// No description provided for @loanClosedMessage.
  ///
  /// In ta, this message translates to:
  /// **'அன்புள்ள {name}, உங்கள் கடன் #{loanNumber} வெற்றிகரமாக மூடப்பட்டது. நன்றி!'**
  String loanClosedMessage(String name, String loanNumber);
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
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

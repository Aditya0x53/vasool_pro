import 'package:flutter/material.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';

/// Tamil-first localization with optional English via settings.
class AppStrings {
  AppStrings(this.locale);

  final Locale locale;

  bool get isTamil => locale.languageCode == 'ta';

  String get appTitle => _s('appTitle');
  String get splashTagline => _s('splashTagline');
  String get login => _s('login');
  String get username => _s('username');
  String get password => _s('password');
  String get forgotPassword => _s('forgotPassword');
  String get rememberLogin => _s('rememberLogin');
  String get pinLogin => _s('pinLogin');
  String get fingerprintLogin => _s('fingerprintLogin');
  String get navCollection => _s('navCollection');
  String get navExpense => _s('navExpense');
  String get navCustomers => _s('navCustomers');
  String get navReports => _s('navReports');
  String get navSettings => _s('navSettings');
  String get dashboard => _s('dashboard');
  String get totalCustomers => _s('totalCustomers');
  String get activeLoans => _s('activeLoans');
  String get todayCollection => _s('todayCollection');
  String get weekCollection => _s('weekCollection');
  String get monthCollection => _s('monthCollection');
  String get outstandingAmount => _s('outstandingAmount');
  String get overdueInstallments => _s('overdueInstallments');
  String get completedLoans => _s('completedLoans');
  String get collectionGrowth => _s('collectionGrowth');
  String get areaPerformance => _s('areaPerformance');
  String get collectorPerformance => _s('collectorPerformance');
  String get customer => _s('customer');
  String get customers => _s('customers');
  String get newCustomer => _s('newCustomer');
  String get customerName => _s('customerName');
  String get fatherName => _s('fatherName');
  String get phone => _s('phone');
  String get altPhone => _s('altPhone');
  String get address => _s('address');
  String get aadhar => _s('aadhar');
  String get area => _s('area');
  String get collector => _s('collector');
  String get notes => _s('notes');
  String get photo => _s('photo');
  String get search => _s('search');
  String get save => _s('save');
  String get cancel => _s('cancel');
  String get submit => _s('submit');
  String get delete => _s('delete');
  String get edit => _s('edit');
  String get loan => _s('loan');
  String get newLoan => _s('newLoan');
  String get loanAmount => _s('loanAmount');
  String get interestRate => _s('interestRate');
  String get durationWeeks => _s('durationWeeks');
  String get processingFee => _s('processingFee');
  String get loanDate => _s('loanDate');
  String get interestAmount => _s('interestAmount');
  String get totalRepayment => _s('totalRepayment');
  String get weeklyInstallment => _s('weeklyInstallment');
  String get weeks => _s('weeks');
  String get total => _s('total');
  String get collection => _s('collection');
  String get todayCollectionTitle => _s('todayCollectionTitle');
  String get date => _s('date');
  String get amount => _s('amount');
  String get quickPay => _s('quickPay');
  String get partialPayment => _s('partialPayment');
  String get advancePayment => _s('advancePayment');
  String get penaltyCollection => _s('penaltyCollection');
  String get collectionHistory => _s('collectionHistory');
  String get paid => _s('paid');
  String get pending => _s('pending');
  String get partialPaid => _s('partialPaid');
  String get overdue => _s('overdue');
  String get outstanding => _s('outstanding');
  String get expense => _s('expense');
  String get newExpense => _s('newExpense');
  String get reports => _s('reports');
  String get settings => _s('settings');
  String get language => _s('language');
  String get tamil => _s('tamil');
  String get english => _s('english');
  String get theme => _s('theme');
  String get lightTheme => _s('lightTheme');
  String get darkTheme => _s('darkTheme');
  String get security => _s('security');
  String get pinLock => _s('pinLock');
  String get fingerprintLock => _s('fingerprintLock');
  String get backup => _s('backup');
  String get restore => _s('restore');
  String get importData => _s('importData');
  String get exportData => _s('exportData');
  String get aboutApp => _s('aboutApp');
  String get version => _s('version');
  String get areaManagement => _s('areaManagement');
  String get newArea => _s('newArea');
  String get areaName => _s('areaName');
  String get description => _s('description');
  String get overview => _s('overview');
  String get loans => _s('loans');
  String get collections => _s('collections');
  String get documents => _s('documents');
  String get nextDueDate => _s('nextDueDate');
  String get totalPaid => _s('totalPaid');
  String get remainingAmount => _s('remainingAmount');
  String get receipt => _s('receipt');
  String get receiptNumber => _s('receiptNumber');
  String get loanNumber => _s('loanNumber');
  String get balanceAmount => _s('balanceAmount');
  String get print => _s('print');
  String get download => _s('download');
  String get shareWhatsApp => _s('shareWhatsApp');
  String get callCustomer => _s('callCustomer');
  String get whatsappCustomer => _s('whatsappCustomer');
  String get routePlanning => _s('routePlanning');
  String get nearestCustomer => _s('nearestCustomer');
  String get globalSearch => _s('globalSearch');
  String get loanClosure => _s('loanClosure');
  String get activityLogs => _s('activityLogs');
  String get auditLogs => _s('auditLogs');
  String get noData => _s('noData');
  String get loading => _s('loading');
  String get confirmDelete => _s('confirmDelete');
  String get offlineMode => _s('offlineMode');
  String get syncing => _s('syncing');
  String get syncComplete => _s('syncComplete');
  String get filters => _s('filters');
  String get fromDate => _s('fromDate');
  String get toDate => _s('toDate');
  String get selectCustomer => _s('selectCustomer');
  String get selectArea => _s('selectArea');
  String get selectCollector => _s('selectCollector');
  String get createUser => _s('createUser');
  String get createCollector => _s('createCollector');
  String get admin => _s('admin');
  String get role => _s('role');
  String get logout => _s('logout');
  String get welcomeBack => _s('welcomeBack');
  String get invalidCredentials => _s('invalidCredentials');
  String get enterPin => _s('enterPin');
  String get setPin => _s('setPin');
  String get adminSignupTitle => _s('adminSignupTitle');
  String get adminSignupSubtitle => _s('adminSignupSubtitle');
  String get createAccount => _s('createAccount');
  String get alreadyHaveAccount => _s('alreadyHaveAccount');
  String get camera => _s('camera');
  String get gallery => _s('gallery');
  String get todayReport => _s('todayReport');
  String get weekReport => _s('weekReport');
  String get monthReport => _s('monthReport');
  String get yearReport => _s('yearReport');
  String get collectionReport => _s('collectionReport');
  String get outstandingReport => _s('outstandingReport');
  String get areaReport => _s('areaReport');
  String get collectorReport => _s('collectorReport');
  String get financeReport => _s('financeReport');
  String get exportPdf => _s('exportPdf');
  String get exportExcel => _s('exportExcel');
  String get exportCsv => _s('exportCsv');

  String expenseCategory(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.fuel:
        return _s('expenseCategoryFuel');
      case ExpenseCategory.travel:
        return _s('expenseCategoryTravel');
      case ExpenseCategory.salary:
        return _s('expenseCategorySalary');
      case ExpenseCategory.office:
        return _s('expenseCategoryOffice');
      case ExpenseCategory.other:
        return _s('expenseCategoryOther');
    }
  }

  String installmentStatus(String status) {
    switch (status) {
      case 'paid':
        return paid;
      case 'partial':
        return partialPaid;
      case 'overdue':
        return overdue;
      default:
        return pending;
    }
  }

  String weekLabel(int number) => isTamil ? 'வாரம் $number' : 'Week $number';

  String _s(String key) {
    final lang = locale.languageCode == 'en' ? _en : _ta;
    return lang[key] ?? _ta[key] ?? key;
  }

  static const _ta = {
    'appTitle': 'வசூல் PRO',
    'splashTagline': 'தமிழ்நாடு நிதி வசூல் மேலாண்மை',
    'login': 'உள்நுழை',
    'username': 'பயனர் பெயர்',
    'password': 'கடவுச்சொல்',
    'forgotPassword': 'கடவுச்சொல் மறந்துவிட்டதா?',
    'rememberLogin': 'உள்நுழைவை நினைவில் வை',
    'pinLogin': 'PIN உள்நுழைவு',
    'fingerprintLogin': 'கைரேகை உள்நுழைவு',
    'navCollection': 'வசூல்',
    'navExpense': 'செலவு',
    'navCustomers': 'வாடிக்கையாளர்கள்',
    'navReports': 'அறிக்கைகள்',
    'navSettings': 'அமைப்புகள்',
    'dashboard': 'முகப்பு',
    'totalCustomers': 'மொத்த வாடிக்கையாளர்கள்',
    'activeLoans': 'செயலில் உள்ள கடன்கள்',
    'todayCollection': 'இன்றைய வசூல்',
    'weekCollection': 'இந்த வார வசூல்',
    'monthCollection': 'இந்த மாத வசூல்',
    'outstandingAmount': 'நிலுவை தொகை',
    'overdueInstallments': 'தாமத தவணைகள்',
    'completedLoans': 'முடிக்கப்பட்ட கடன்கள்',
    'collectionGrowth': 'வசூல் வளர்ச்சி',
    'areaPerformance': 'ஊர் வாரியான செயல்திறன்',
    'collectorPerformance': 'வசூலிப்பாளர் செயல்திறன்',
    'customer': 'வாடிக்கையாளர்',
    'customers': 'வாடிக்கையாளர்கள்',
    'newCustomer': 'புதிய வாடிக்கையாளர்',
    'customerName': 'வாடிக்கையாளர் பெயர்',
    'fatherName': 'தந்தை பெயர்',
    'phone': 'கைபேசி எண்',
    'altPhone': 'மாற்று கைபேசி எண்',
    'address': 'முகவரி',
    'aadhar': 'ஆதார் எண்',
    'area': 'ஊர்',
    'collector': 'வசூலிப்பாளர்',
    'notes': 'குறிப்புகள்',
    'photo': 'புகைப்படம்',
    'search': 'தேடுக',
    'save': 'சேமி',
    'cancel': 'ரத்து செய்',
    'submit': 'சமர்ப்பி',
    'delete': 'நீக்கு',
    'edit': 'திருத்து',
    'loan': 'கடன்',
    'newLoan': 'புதிய கடன்',
    'loanAmount': 'கடன் தொகை',
    'interestRate': 'வட்டி சதவீதம்',
    'durationWeeks': 'காலம் (வாரங்கள்)',
    'processingFee': 'செயலாக்க கட்டணம்',
    'loanDate': 'கடன் தேதி',
    'interestAmount': 'வட்டி தொகை',
    'totalRepayment': 'மொத்த திருப்பிச் செலுத்த வேண்டிய தொகை',
    'weeklyInstallment': 'வார தவணை',
    'weeks': 'வாரங்கள்',
    'total': 'மொத்தம்',
    'collection': 'வசூல்',
    'todayCollectionTitle': 'இன்றைய vehículo',
    'date': 'தேதி',
    'amount': 'தொகை',
    'quickPay': 'விரைவு வசூல்',
    'partialPayment': 'பகுதி செலுத்துதல்',
    'advancePayment': 'முன்கூட்டிய செலுத்துதல்',
    'penaltyCollection': 'அபராத வசூல்',
    'collectionHistory': 'வசூல் வரலாறு',
    'paid': 'செலுத்தப்பட்டது',
    'pending': 'நிலுவை',
    'partialPaid': 'பகுதி செலுத்தப்பட்டது',
    'overdue': 'தாமதமானது',
    'outstanding': 'நிலுவை',
    'expense': 'செலவு',
    'newExpense': 'புதிய செலவு',
    'expenseCategoryFuel': 'எரிபொருள்',
    'expenseCategoryTravel': 'பயணம்',
    'expenseCategorySalary': 'சம்பளம்',
    'expenseCategoryOffice': 'அலுவலக செலவு',
    'expenseCategoryOther': 'பிற செலவுகள்',
    'reports': 'அறிக்கைகள்',
    'todayReport': 'இன்றைய அறிக்கை',
    'weekReport': 'வார அறிக்கை',
    'monthReport': 'மாத அறிக்கை',
    'yearReport': 'வருட அறிக்கை',
    'collectionReport': 'வசூல் அறிக்கை',
    'outstandingReport': 'நிலுவை அறிக்கை',
    'areaReport': 'ஊர் அறிக்கை',
    'collectorReport': 'வசூலிப்பாளர் அறிக்கை',
    'financeReport': 'நிதி அறிக்கை',
    'exportPdf': 'PDF ஏற்றுமதி',
    'exportExcel': 'Excel ஏற்றுமதி',
    'exportCsv': 'CSV ஏற்றுமதி',
    'settings': 'அமைப்புகள்',
    'language': 'மொழி',
    'tamil': 'தமிழ்',
    'english': 'English',
    'theme': 'தீம்',
    'lightTheme': 'வெளிச்சம்',
    'darkTheme': 'இருள்',
    'security': 'பாதுகாப்பு',
    'pinLock': 'PIN பூட்டு',
    'fingerprintLock': 'கைரேகை பூட்டு',
    'backup': 'காப்புப்பிரதி',
    'restore': 'மீட்டமை',
    'importData': 'தரவு இறக்குமதி',
    'exportData': 'தரவு ஏற்றுமதி',
    'aboutApp': 'பயன்பாடு பற்றி',
    'version': 'பதிப்பு',
    'areaManagement': 'ஊர் நிர்வாகம்',
    'newArea': 'புதிய ஊர்',
    'areaName': 'ஊர் பெயர்',
    'description': 'விளக்கம்',
    'overview': 'மேலோட்டம்',
    'loans': 'கடன்கள்',
    'collections': 'வசூல்கள்',
    'documents': 'ஆவணங்கள்',
    'nextDueDate': 'அடுத்த தவணை தேதி',
    'totalPaid': 'மொத்தம் solvent',
    'remainingAmount': 'மீதமுள்ள தொகை',
    'receipt': 'ரசீது',
    'receiptNumber': 'ரசீது எண்',
    'loanNumber': 'கடன் எண்',
    'balanceAmount': 'மீத தொகை',
    'print': 'அச்சிடு',
    'download': 'பதிவிறக்கம்',
    'shareWhatsApp': 'WhatsApp பகிர்',
    'callCustomer': 'அழை',
    'whatsappCustomer': 'WhatsApp',
    'routePlanning': 'வழி திட்டமிடல்',
    'nearestCustomer': 'அருகிலுள்ள வாடிக்கையாளர்',
    'globalSearch': 'உலகளாவிய தேடல்',
    'loanClosure': 'கடன் மூடுதல்',
    'activityLogs': 'செயல்பாட்டு பதிவுகள்',
    'auditLogs': 'தணிக்கை பதிவுகள்',
    'noData': 'தரவு இல்லை',
    'loading': 'ஏற்றுகிறது...',
    'confirmDelete': 'நீக்க உறுதியா?',
    'offlineMode': 'ஆஃப்லைன் பயன்முறை',
    'syncing': 'ஒத்திசைக்கிறது...',
    'syncComplete': 'ஒத்திசைவு முடிந்தது',
    'filters': 'வடிகட்டிகள்',
    'fromDate': 'தொடக்க தேதி',
    'toDate': 'முடிவு தேதி',
    'selectCustomer': 'வாடிக்கையாளரைத் தேர்ந்தெடு',
    'selectArea': 'ஊரைத் தேர்ந்தெடு',
    'selectCollector': 'வசூலிப்பாளரைத் தேர்ந்தெடு',
    'createUser': 'பயனர் உருவாக்கு',
    'createCollector': 'வசூலிப்பாளர் உருவாக்கு',
    'admin': 'நிர்வாகி',
    'role': 'பங்கு',
    'logout': 'வெலியேறு',
    'welcomeBack': 'மீண்டும் வரவேற்கிறோம்',
    'invalidCredentials': 'தவறான பயனர் பெயர் அல்லது கடவுச்சொல்',
    'enterPin': 'PIN உள்ளிடவும்',
    'setPin': 'PIN அமைக்கவும்',
    'adminSignupTitle': 'அட்மின்公司注册',
    'adminSignupSubtitle': 'வசூல் PRO கสิksam între sinhala ń ප්‍රතිඵල',
    'createAccount': ' கணக்கு உருவாக்கு',
    'alreadyHaveAccount': 'ഐ siège پہلے kř accounting مع وجود',
    'camera': 'கேமரா',
    'gallery': 'கேலரி',
  };

  static const _en = {
    'appTitle': 'VASOOL PRO',
    'splashTagline': 'Tamil Nadu Finance Collection Management',
    'login': 'Login',
    'username': 'Username',
    'password': 'Password',
    'forgotPassword': 'Forgot Password?',
    'rememberLogin': 'Remember Login',
    'pinLogin': 'PIN Login',
    'fingerprintLogin': 'Fingerprint Login',
    'navCollection': 'Collection',
    'navExpense': 'Expense',
    'navCustomers': 'Customers',
    'navReports': 'Reports',
    'navSettings': 'Settings',
    'dashboard': 'Dashboard',
    'totalCustomers': 'Total Customers',
    'activeLoans': 'Active Loans',
    'todayCollection': "Today's Collection",
    'weekCollection': "This Week's Collection",
    'monthCollection': "This Month's Collection",
    'outstandingAmount': 'Outstanding Amount',
    'overdueInstallments': 'Overdue Installments',
    'completedLoans': 'Completed Loans',
    'collectionGrowth': 'Collection Growth',
    'areaPerformance': 'Area Performance',
    'collectorPerformance': 'Collector Performance',
    'customer': 'Customer',
    'customers': 'Customers',
    'newCustomer': 'New Customer',
    'customerName': 'Customer Name',
    'fatherName': "Father's Name",
    'phone': 'Phone Number',
    'altPhone': 'Alternate Phone',
    'address': 'Address',
    'aadhar': 'Aadhar Number',
    'area': 'Area',
    'collector': 'Collector',
    'notes': 'Notes',
    'photo': 'Photo',
    'search': 'Search',
    'save': 'Save',
    'cancel': 'Cancel',
    'submit': 'Submit',
    'delete': 'Delete',
    'edit': 'Edit',
    'loan': 'Loan',
    'newLoan': 'New Loan',
    'loanAmount': 'Loan Amount',
    'interestRate': 'Interest Rate',
    'durationWeeks': 'Duration (Weeks)',
    'processingFee': 'Processing Fee',
    'loanDate': 'Loan Date',
    'interestAmount': 'Interest Amount',
    'totalRepayment': 'Total Repayment',
    'weeklyInstallment': 'Weekly Installment',
    'weeks': 'Weeks',
    'total': 'Total',
    'collection': 'Collection',
    'todayCollectionTitle': "Today's Collection",
    'date': 'Date',
    'amount': 'Amount',
    'quickPay': 'Quick Pay',
    'partialPayment': 'Partial Payment',
    'advancePayment': 'Advance Payment',
    'penaltyCollection': 'Penalty Collection',
    'collectionHistory': 'Collection History',
    'paid': 'Paid',
    'pending': 'Pending',
    'partialPaid': 'Partially Paid',
    'overdue': 'Overdue',
    'outstanding': 'Outstanding',
    'expense': 'Expense',
    'newExpense': 'New Expense',
    'expenseCategoryFuel': 'Fuel',
    'expenseCategoryTravel': 'Travel',
    'expenseCategorySalary': 'Salary',
    'expenseCategoryOffice': 'Office Expense',
    'expenseCategoryOther': 'Other Expenses',
    'reports': 'Reports',
    'todayReport': "Today's Report",
    'weekReport': 'Weekly Report',
    'monthReport': 'Monthly Report',
    'yearReport': 'Yearly Report',
    'collectionReport': 'Collection Report',
    'outstandingReport': 'Outstanding Report',
    'areaReport': 'Area Report',
    'collectorReport': 'Collector Report',
    'financeReport': 'Finance Report',
    'exportPdf': 'Export PDF',
    'exportExcel': 'Export Excel',
    'exportCsv': 'Export CSV',
    'settings': 'Settings',
    'language': 'Language',
    'tamil': 'Tamil',
    'english': 'English',
    'theme': 'Theme',
    'lightTheme': 'Light',
    'darkTheme': 'Dark',
    'security': 'Security',
    'pinLock': 'PIN Lock',
    'fingerprintLock': 'Fingerprint Lock',
    'backup': 'Backup',
    'restore': 'Restore',
    'importData': 'Import Data',
    'exportData': 'Export Data',
    'aboutApp': 'About App',
    'version': 'Version',
    'areaManagement': 'Area Management',
    'newArea': 'New Area',
    'areaName': 'Area Name',
    'description': 'Description',
    'overview': 'Overview',
    'loans': 'Loans',
    'collections': 'Collections',
    'documents': 'Documents',
    'nextDueDate': 'Next Due Date',
    'totalPaid': 'Total Paid',
    'remainingAmount': 'Remaining Amount',
    'receipt': 'Receipt',
    'receiptNumber': 'Receipt Number',
    'loanNumber': 'Loan Number',
    'balanceAmount': 'Balance Amount',
    'print': 'Print',
    'download': 'Download',
    'shareWhatsApp': 'Share via WhatsApp',
    'callCustomer': 'Call',
    'whatsappCustomer': 'WhatsApp',
    'routePlanning': 'Route Planning',
    'nearestCustomer': 'Nearest Customer',
    'globalSearch': 'Global Search',
    'loanClosure': 'Loan Closure',
    'activityLogs': 'Activity Logs',
    'auditLogs': 'Audit Logs',
    'noData': 'No Data',
    'loading': 'Loading...',
    'confirmDelete': 'Confirm delete?',
    'offlineMode': 'Offline Mode',
    'syncing': 'Syncing...',
    'syncComplete': 'Sync Complete',
    'filters': 'Filters',
    'fromDate': 'From Date',
    'toDate': 'To Date',
    'selectCustomer': 'Select Customer',
    'selectArea': 'Select Area',
    'selectCollector': 'Select Collector',
    'createUser': 'Create User',
    'createCollector': 'Create Collector',
    'admin': 'Admin',
    'role': 'Role',
    'logout': 'Logout',
    'welcomeBack': 'Welcome Back',
    'invalidCredentials': 'Invalid username or password',
    'enterPin': 'Enter PIN',
    'setPin': 'Set PIN',
    'adminSignupTitle': 'Admin Sign Up',
    'adminSignupSubtitle': 'Create your admin account to get started',
    'createAccount': 'Create Account',
    'alreadyHaveAccount': 'Already have an account?',
    'camera': 'Camera',
    'gallery': 'Gallery',
  };
}
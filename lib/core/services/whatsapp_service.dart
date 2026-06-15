import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';

/// Sends Tamil WhatsApp messages via `whatsapp://` deep links.
class WhatsAppService {
  WhatsAppService();

  Future<bool> shareReceipt({
    required CustomerModel customer,
    required CollectionModel collection,
    LoanModel? loan,
  }) async {
    final total = collection.amount + collection.penalty;
    final message = '''
🧾 *${AppConstants.appName} — ரசீது*

வணக்கம் ${customer.name},

உங்கள் கட்டணம் பதிவு செய்யப்பட்டுள்ளது.

📋 ரசீது எண்: ${collection.receiptNumber}
💰 தொகை: ${CurrencyFormatter.formatDecimal(total)}
📅 தேதி: ${DateFormatter.displayWithTime(collection.collectionDate)}
${loan != null ? '📌 கடன் எண்: ${loan.loanNumber}\n' : ''}${collection.notes?.isNotEmpty == true ? '📝 குறிப்பு: ${collection.notes}\n' : ''}
நன்றி!
''';

    return _launchWhatsApp(customer.phone, message);
  }

  Future<bool> sendDueReminder({
    required CustomerModel customer,
    required double amount,
    required DateTime dueDate,
    LoanModel? loan,
  }) async {
    final message = '''
⏰ *${AppConstants.appName} — கட்டண நினைவூட்டல்*

வணக்கம் ${customer.name},

உங்கள் வாராந்திர கட்டணம் விரைவில் வரவுள்ளது.

💰 தொகை: ${CurrencyFormatter.format(amount)}
📅 கடைசி தேதி: ${DateFormatter.display(dueDate)}
${loan != null ? '📌 கடன் எண்: ${loan.loanNumber}\n' : ''}
தயவுசெய்து சரியான தேதியில் கட்டணம் செலுத்தவும்.

நன்றி!
''';

    return _launchWhatsApp(customer.phone, message);
  }

  Future<bool> sendPaymentConfirmation({
    required CustomerModel customer,
    required CollectionModel collection,
    LoanModel? loan,
    double? remainingBalance,
  }) async {
    final total = collection.amount + collection.penalty;
    final message = '''
✅ *${AppConstants.appName} — கட்டண உறுதிப்படுத்தல்*

வணக்கம் ${customer.name},

உங்கள் கட்டணம் வெற்றிகரமாக பதிவு செய்யப்பட்டது.

💰 செலுத்திய தொகை: ${CurrencyFormatter.formatDecimal(total)}
📋 ரசீது: ${collection.receiptNumber}
📅 தேதி: ${DateFormatter.display(collection.collectionDate)}
${loan != null ? '📌 கடன் எண்: ${loan.loanNumber}\n' : ''}${remainingBalance != null ? '📊 மீதம்: ${CurrencyFormatter.format(remainingBalance)}\n' : ''}
நன்றி!
''';

    return _launchWhatsApp(customer.phone, message);
  }

  Future<bool> sendLoanClosure({
    required CustomerModel customer,
    required LoanModel loan,
  }) async {
    final message = '''
🎉 *${AppConstants.appName} — கடன் முடிவு*

வணக்கம் ${customer.name},

உங்கள் கடன் முழுமையாக முடிக்கப்பட்டுள்ளது.

📌 கடன் எண்: ${loan.loanNumber}
💰 மொத்த திருப்பிச் செலுத்துதல்: ${CurrencyFormatter.format(loan.totalRepayment)}
📅 முடிவு தேதி: ${DateFormatter.display(DateTime.now())}

${AppConstants.appName} பயன்படுத்தியதற்கு நன்றி!
''';

    return _launchWhatsApp(customer.phone, message);
  }

  Future<bool> _launchWhatsApp(String phone, String message) async {
    final normalizedPhone = _normalizePhone(phone);
    final uri = Uri.parse(
      'whatsapp://send?phone=$normalizedPhone&text=${Uri.encodeComponent(message)}',
    );

    try {
      if (await canLaunchUrl(uri)) {
        return launchUrl(uri, mode: LaunchMode.externalApplication);
      }

      // Fallback to web WhatsApp when app scheme is unavailable.
      final webUri = Uri.parse(
        'https://wa.me/$normalizedPhone?text=${Uri.encodeComponent(message)}',
      );
      if (await canLaunchUrl(webUri)) {
        return launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[WhatsAppService] Launch failed: $e');
      }
    }
    return false;
  }

  String _normalizePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '91$digits';
    if (digits.startsWith('91') && digits.length == 12) return digits;
    return digits;
  }
}

final whatsAppServiceProvider = Provider<WhatsAppService>((ref) {
  return WhatsAppService();
});

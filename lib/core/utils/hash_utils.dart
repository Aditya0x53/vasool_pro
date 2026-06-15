import 'dart:convert';
import 'package:crypto/crypto.dart';

class HashUtils {
  HashUtils._();

  static String hashPassword(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }
}

class IdGenerator {
  IdGenerator._();

  static int _counter = 0;

  static String uuid() {
    _counter++;
    final now = DateTime.now().microsecondsSinceEpoch;
    return '$now-$_counter';
  }

  static String receiptNumber() {
    final now = DateTime.now();
    return 'VP${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.millisecondsSinceEpoch.toString().substring(7)}';
  }

  static String loanNumber(int sequence) {
    return 'LN${sequence.toString().padLeft(6, '0')}';
  }
}

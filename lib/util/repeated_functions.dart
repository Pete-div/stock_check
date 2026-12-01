import 'dart:math' hide log;
import 'package:intl/intl.dart';
import 'package:stock_check/_lib.dart';

extension ListExtensions<T> on List<T> {
  void moveToFirst(T item) {
    if (contains(item)) {
      remove(item); // Remove from current position
      insert(0, item); // Insert at the beginning
    }
  }
}

String getDaysLeft({required String dateString}) {
  int daysLeft = 0;
  try {
    daysLeft = DateTime.parse(dateString).difference(DateTime.now()).inDays;
    daysLeft = daysLeft < 0 ? 0 : daysLeft;
  } catch (e) {
    return 'Nil';
  }
  return daysLeft.toString();
}

int getRandomNumber({int? min, required int max}) {
  final random = Random();
  return (min ?? 0) + random.nextInt(max - (min ?? 0) + 1);
}

String getDaysToSecsLeft({required String dateString}) {
  String daysLeft = "Nil";
  try {
    Duration difference = DateTime.parse(dateString).difference(DateTime.now());
    if (difference < Duration.zero) {
      daysLeft = "0:00";
    } else {
      var days = difference.inDays;
      var hours = difference.inHours % 24;
      var minutes = difference.inMinutes % 60;
      var seconds = difference.inSeconds % 60;
      daysLeft = '${days}d:${hours}h:${minutes}m:${seconds}s';
    }
  } catch (e) {
    daysLeft = 'Nil';
  }
  return daysLeft;
}

double getLastFourDigits({required String valueString}) {
  if (valueString.contains('.')) {
    List<String> parts = valueString.split('.');
    String decimalPart = parts[1];
    if (decimalPart.length < 4) {
      decimalPart = decimalPart.padRight(4, '0');
    }
    // Return the last 4 digits (or the entire decimal part if it's shorter)
    return double.parse('${parts.first}.${decimalPart.substring(0, 4)}');
  } else {
    return double.parse(valueString);
  }
}

double getLastNumberDigits({
  required String valueString,
  required int noOfDecimals,
}) {
  if (valueString.contains('.')) {
    List<String> parts = valueString.split('.');
    String decimalPart = parts[1];
    if (valueString.contains('e')) {
      return 0.0;
    }
    if (decimalPart.length < noOfDecimals) {
      decimalPart = decimalPart.padRight(noOfDecimals, '0');
    }
    return double.parse(
      '${parts.first}.${decimalPart.substring(0, noOfDecimals)}',
    );
  } else {
    return double.parse(valueString);
  }
}

extension StringExtension on String {
  String capitalizeFirst() {
    if (isEmpty) return this; // If the string is empty, return it as is
    return this[0].toUpperCase() + substring(1);
  }
}

String formatNumber<T>(T num) {
  var format = NumberFormat('#,###.######');
  return format.format(num);
}

String formatNumberToUsd<T>(T digit) {
  return NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: num.parse(digit.toString()) > 0.001 ? 2 : 0,
  ).format(digit);
}

String formatMaxNum(num formatNum, int fractionDigits) {
  String result;
  if (formatNum > -1 && formatNum < 1) {
    result = formatNum.toStringAsPrecision(fractionDigits);
  } else {
    result = formatNum.toStringAsFixed(fractionDigits);
  }
  if (result.indexOf(".") > 0) {
    return result
        .replaceAll(RegExp(r"0+?$"), "")
        .replaceAll(RegExp(r"[.]$"), "");
  }
  return result;
}

Future<DeviceInfoModel?> platformInfo(TargetPlatform targetPlatform) async {
  DeviceInfoModel? deviceInfoModel;
  DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  late AndroidDeviceInfo androidInfo;
  late IosDeviceInfo iosInfo;
  try {
    if (targetPlatform == TargetPlatform.android) {
      androidInfo = await deviceInfo.androidInfo;

      deviceInfoModel = DeviceInfoModel(
        deviceId: androidInfo.id,
        name: androidInfo.device,
        model: androidInfo.model,
        os: 'android',
      );
    } else if (targetPlatform == TargetPlatform.iOS) {
      iosInfo = await deviceInfo.iosInfo;

      deviceInfoModel = DeviceInfoModel(
        deviceId: iosInfo.identifierForVendor ?? '',
        name: iosInfo.name,
        model: iosInfo.model,
        os: 'ios',
      );
    }
  } catch (e) {
    log('Failed to get platform version: $e');
    deviceInfoModel = null;
  }
  return deviceInfoModel;
}

T? getFirstOrNull<T>(
  List<T> elements,
  bool Function(T element) condition,
  T Function(T element) result,
) {
  for (var element in elements) {
    if (condition(element)) {
      return result(element);
    }
  }
  return null;
}

String getNetworkImage(String? network) {
  if (network == null) return 'assets/images/easyflip_app_icon.svg';

  switch (network.toLowerCase()) {
    case 'mtn':
      return 'assets/svg/mtn-new-logo.svg';
    case 'glo':
      return 'assets/svg/glo-icon-s.svg';
    case 'airtel':
      return 'assets/svg/Airtel_logo-01.svg';
    case '9mobile':
    case 'etisalat':
      return 'assets/svg/9mobile-icon.svg';

    default:
      return 'assets/images/easyflip_app_icon.svg';
  }
}

class ExternalApps {
  static Future<void> openWhatsApp({
    required String phoneNumber,
    String? message,
  }) async {
    final encodedMessage = Uri.encodeComponent(message ?? '');
    final whatsappAppUri = Uri.parse(
      'whatsapp://send?phone=$phoneNumber&text=$encodedMessage',
    );
    final whatsappWebUri = Uri.parse(
      'https://wa.me/$phoneNumber?text=$encodedMessage',
    );

    try {
      if (await canLaunchUrl(whatsappAppUri)) {
        await launchUrl(whatsappAppUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(whatsappWebUri)) {
        await launchUrl(whatsappWebUri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch WhatsApp';
      }
    } catch (e) {
      debugPrint('Error opening WhatsApp: $e');
    }
  }
}

// Future<void> openExternalApp({required Uri appUri, required Uri webUri}) async {
//   try {
//     if (await canLaunchUrl(appUri)) {
//       await launchUrl(appUri, mode: LaunchMode.externalApplication);
//       return;
//     }

//     if (await canLaunchUrl(webUri)) {
//       await launchUrl(webUri, mode: LaunchMode.externalApplication);
//       return;
//     }

//     NotificationUtil.toast('Could not open link', type: ToastType.error);
//   } catch (e) {
//     NotificationUtil.toast('Error: $e', type: ToastType.error);
//   }
// }

Future<void> launchURL(Uri uri) async {
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    throw 'Could not open $uri';
  }
}

// bool statusContainItem({
//   required String item,
//   required List<String> statusList,
//   required List<VerifyStatusResponse> verificationList,
// }) {
//   bool statusContains = false;
//   VerifyStatusResponse? itemVerifyData =
//       verificationList
//           .where((element) => element.type.toLowerCase() == item)
//           .firstOrNull;
//   if (itemVerifyData != null) {
//     statusContains = statusList.contains(itemVerifyData.status.toLowerCase());
//   } else {
//     statusContains = false;
//   }
//   return statusContains;
// }

String newIdempotencyKey() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// 12500 -> "₦12,500"
String formatNaira(num amount, {int decimalDigits = 0}) {
  return NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: decimalDigits,
  ).format(amount);
}

/// "Good morning" / "Good afternoon" / "Good evening" for the current time.
String timeGreeting([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

/// "Victoria Oluwaseun" -> "VO"
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
  return parts.take(2).map((e) => e[0].toUpperCase()).join();
}

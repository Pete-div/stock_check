import 'package:stock_check/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AppLoaderUtil {
  static void showSecondaryLoading(String msg) {
    EasyLoading.instance
      ..indicatorType = EasyLoadingIndicatorType.threeBounce
      ..loadingStyle = EasyLoadingStyle.custom
      ..indicatorSize = 20.0
      ..progressColor = Colors.white
      ..backgroundColor = AppColors.brand
      ..indicatorColor = Colors.white
      ..textColor = Colors.white
      ..userInteractions = false
      ..dismissOnTap = false;

    EasyLoading.show(status: msg, maskType: EasyLoadingMaskType.none);
  }

  static void dismiss() {
    EasyLoading.dismiss();
  }
}

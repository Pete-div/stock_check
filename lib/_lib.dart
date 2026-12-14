// App-wide barrel: `import 'package:stock_check/_lib.dart';` gives a file
// Flutter, Riverpod, the shared utils/common code and every feature.
export 'package:flutter/material.dart';
export 'package:flutter/cupertino.dart' hide RefreshCallback;
export 'package:flutter_riverpod/flutter_riverpod.dart';
export 'package:flutter_riverpod/legacy.dart';
export 'package:go_router/go_router.dart';
export 'package:flutter_svg/svg.dart';
export 'package:url_launcher/url_launcher.dart';
export 'package:device_info_plus/device_info_plus.dart';
export 'package:overlay_support/overlay_support.dart';
export 'package:logging/logging.dart';
export 'package:flutter_easyloading/flutter_easyloading.dart';
export 'package:image_picker/image_picker.dart';
export 'dart:async' hide AsyncError;
export 'dart:convert';
export 'dart:developer' hide Flow;

export 'package:stock_check/theme/app_theme.dart';
export 'package:stock_check/route/routes.dart';
export 'package:stock_check/util/_utils.dart';
export 'package:stock_check/common/_common.dart';

// Features
export 'package:stock_check/auth/_auth.dart';
export 'package:stock_check/splash/_splash.dart';
export 'package:stock_check/dashboard/_dashboard.dart';
export 'package:stock_check/home/_home.dart';
export 'package:stock_check/dividends/_dividends.dart';
export 'package:stock_check/companies/_companies.dart';
export 'package:stock_check/calendar/_calendar.dart';
export 'package:stock_check/learn/_learn.dart';
export 'package:stock_check/search/_search.dart';

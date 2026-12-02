import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';

import 'modules/lunara_data/lunara_catalog.dart';
import 'modules/lunara_data/lunara_content.dart';
import 'modules/lunara_data/lunara_user_cubit.dart';

class Initializer {
  Initializer._();
  static final Initializer instance = Initializer._();

  static SharedPreferences? sharedPreferences;

  void init(VoidCallback runApp) {
    runZonedGuarded<Future<void>>(
      () async {
        WidgetsFlutterBinding.ensureInitialized();
        final catalog = rootBundle.loadString(catalogAsset);
        sharedPreferences = await SharedPreferences.getInstance();
        await LunaraUserCubit.migrateLegacy(sharedPreferences!);
        LunaraCatalog.load(jsonDecode(await catalog) as JsonObject);
        await SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
        ]);
        await ScreenUtil.ensureScreenSize();
        SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.edgeToEdge,
          overlays: SystemUiOverlay.values,
        );
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: const Color(0xFF07060F),
            systemNavigationBarIconBrightness: Brightness.light,
          ),
        );
        ErrorWidget.builder = (details) => Material(
          color: Colors.transparent,
          child: Center(
            child: Text(
              kDebugMode ? details.exceptionAsString() : 'Đã xảy ra lỗi',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        );
        runApp();
      },
      (Object error, StackTrace stack) {
        FlutterError.dumpErrorToConsole(
          FlutterErrorDetails(exception: error, stack: stack),
        );
      },
    );
  }
}

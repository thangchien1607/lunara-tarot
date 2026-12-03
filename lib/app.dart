import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';

import 'common/constants/constants.dart';
import 'core/app/app_router.dart';
import 'initializer.dart';
import 'modules/astrology/horoscope_cubit.dart';
import 'modules/lunara_data/lunara_api.dart';
import 'modules/lunara_data/lunara_catalog.dart';
import 'modules/lunara_data/lunara_user_cubit.dart';
import 'shared/lunara/glass_quality_cubit.dart';
import 'shared/themes/dark_mode.dart';

class App extends StatefulWidget {
  final SharedPreferences? prefs;
  const App({super.key, this.prefs});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _router = AppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storage = widget.prefs ?? Initializer.sharedPreferences;
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, _) => MultiBlocProvider(
        providers: [
          RepositoryProvider<LunaraApi>(
            create: (_) => LunaraApi.forAi(),
            dispose: (api) => api.close(),
          ),
          BlocProvider(create: (_) => GlassQualityCubit(prefs: storage)),
          BlocProvider(create: (_) => LunaraUserCubit(prefs: storage)),
          BlocProvider(
            create: (_) =>
                HoroscopeCubit(LunaraApi(), LunaraCatalog.horoscopes, storage),
          ),
        ],
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => primaryFocus?.unfocus(),
          child: MaterialApp.router(
            theme: darkMode,
            darkTheme: darkMode,
            themeMode: ThemeMode.dark,
            title: AppConstants.nameApp,
            debugShowCheckedModeBanner: false,
            locale: const Locale('vi'),
            supportedLocales: const [Locale('vi'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _router.config(
              navigatorObservers: () => [AutoRouteObserver()],
            ),
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              final clamped = mq.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.30,
              );
              return MediaQuery(
                data: mq.copyWith(textScaler: clamped),
                child: child ?? const SizedBox.shrink(),
              );
            },
          ),
        ),
      ),
    );
  }
}

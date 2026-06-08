import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';
import 'theme/locale_provider.dart';

import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/reset_password_screen.dart';
import 'features/auth/otp_screen.dart';

import 'features/home/home_screen.dart';

import 'features/map/map_screen.dart';

import 'features/report/new_report_screen.dart';
import 'features/report/select_location_screen.dart';
import 'features/report/review_report_screen.dart';
import 'features/report/success_screen.dart';
import 'features/report/failed_screen.dart';

import 'features/track_report/track_report_screen.dart';
import 'features/track_report/track_report_detail_screen.dart';

import 'features/profile/profile_screen.dart';
import 'features/profile/edit_personal_info_screen.dart';
import 'features/profile/change_password_screen.dart';
import 'features/profile/theme_settings_screen.dart';
import 'features/profile/language_settings_screen.dart';

import 'features/legal/privacy_policy_screen.dart';
import 'features/legal/terms_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: MyApp(isLoggedIn: token != null),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Madinaty',
      themeMode: themeProvider.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      locale: localeProvider.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // RTL support for Arabic
      // builder: (context, child) {
      //   return Directionality(
      //     textDirection: localeProvider.locale.languageCode == 'ar'
      //         ? TextDirection.rtl
      //         : TextDirection.ltr,
      //     child: child!,
      //   );
      // },
      initialRoute: isLoggedIn ? HomeScreen.routeName : LoginScreen.routeName,
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
        ResetPasswordScreen.routeName: (_) => const ResetPasswordScreen(),

        HomeScreen.routeName: (_) => const HomeScreen(),

        MapScreen.routeName: (_) => const MapScreen(),

        NewReportScreen.routeName: (_) => const NewReportScreen(),
        SelectLocationScreen.routeName: (_) => const SelectLocationScreen(),
        ReviewReportScreen.routeName: (_) => const ReviewReportScreen(),
        SuccessScreen.routeName: (_) => const SuccessScreen(),
        FailedScreen.routeName: (_) => const FailedScreen(),

        TrackReportScreen.routeName: (_) => const TrackReportScreen(),
        TrackReportDetailScreen.routeName: (_) => const TrackReportDetailScreen(),

        ProfileScreen.routeName: (_) => const ProfileScreen(),
        EditPersonalInfoScreen.routeName: (_) => const EditPersonalInfoScreen(),
        ChangePasswordScreen.routeName: (_) => const ChangePasswordScreen(),
        ThemeSettingsScreen.routeName: (_) => const ThemeSettingsScreen(),
        LanguageSettingsScreen.routeName: (_) => const LanguageSettingsScreen(),

        PrivacyPolicyScreen.routeName: (_) => const PrivacyPolicyScreen(),
        TermsScreen.routeName: (_) => const TermsScreen(),
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:grad_project/home/home_screen.dart';
import 'package:grad_project/auth/login_screen.dart';
import 'package:grad_project/auth/register_screen.dart';
import 'package:grad_project/auth/forgot_password_screen.dart';
import 'package:grad_project/auth/otp_screen.dart';
import 'package:grad_project/auth/reset_password_screen.dart';
import 'package:grad_project/profile/change_password.dart';
import 'package:grad_project/profile/edit_personal_information_screen.dart';
import 'package:grad_project/profile/notification.dart';
import 'package:grad_project/profile/profile_screen.dart';
import 'package:grad_project/review_report.dart';
import 'package:grad_project/success.dart';
import 'package:grad_project/track_report/track_report.dart';
import 'package:grad_project/track_report/track_report2.dart';
import 'package:grad_project/failed_screen.dart';
import 'package:grad_project/map_screen.dart';
import 'package:grad_project/new_report/new_report_screen.dart';

import 'SelectLocationScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  // رجع التوكن
  final token = prefs.getString('token');

  print("TOKEN AT START: $token");

  runApp(MyApp(isLoggedIn: token != null));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Grad Project',
      
      theme: ThemeData(
        fontFamily: "PTSerif",
        useMaterial3: true,
        primaryColor: const Color(0xFF245FF6),
      ),

      initialRoute:
      isLoggedIn ? HomeScreen.routeName : LoginScreen.routeName,
      routes: {
        LoginScreen.routeName: (context) => const LoginScreen(),
        RegisterScreen.routeName: (context) => const RegisterScreen(),
        ForgotPasswordScreen.routeName: (context) => const ForgotPasswordScreen(),
        ResetPasswordScreen.routeName: (context) => const ResetPasswordScreen(),
        
        HomeScreen.routeName: (context) => const HomeScreen(),
        MapScreen.routeName: (context) => const MapScreen(),
        SelectLocationScreen.routeName: (context) => const SelectLocationScreen(),
        NewReportScreen.routeName: (context) => const NewReportScreen(),
        
        ReviewSubmitScreen.routeName: (context) => const ReviewSubmitScreen(),
        ReportsubmittedScreen.routeName: (context) => const ReportsubmittedScreen(),
        ReportUnsubmittedScreen.routeName: (context) => const ReportUnsubmittedScreen(),
        
        ProfileScreen.routeName: (context) => const ProfileScreen(),
        EditPersonalInformationScreen.routeName: (context) => const EditPersonalInformationScreen(),
        ChangePasswordScreen.routeName: (context) => const ChangePasswordScreen(),
        NotificationScreen.routeName: (context) => const NotificationScreen(),
        
        TrackReportScreen.routeName: (context) => const TrackReportScreen(),
        TrackReporttScreen.routeName: (context) => const TrackReporttScreen(),
      },
    );
  }
}
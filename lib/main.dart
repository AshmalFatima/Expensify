import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/expense_list_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/reciept_screen.dart';
import 'package:expensify/screens/aboutus_screen.dart';
import 'package:expensify/screens/conatctus_screen.dart';
import 'package:firebase_core/firebase_core.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expensify',

      // GLOBAL THEME
      theme: ThemeData(
        //  BACKGROUND
        scaffoldBackgroundColor: Color(0xFFF2F4F8),

        // PRIMARY COLOR
        primaryColor: Color(0xFF0D47A1),

        // COLOR SCHEME
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF0D47A1),
          primary: Color(0xFF0D47A1),
          secondary: Color(0xFF26C6DA),
          background: Color(0xFFF2F4F8),
          onPrimary: Colors.white,
          onSecondary: Colors.black87,
        ),

        // APP BAR
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF0D47A1),
          elevation: 2,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            // AppBar font
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0D47A1),
          ),
        ),

        // ELEVATED BUTTON
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF0D47A1),
            foregroundColor: Colors.white,
            textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            padding: EdgeInsets.symmetric(vertical: 14),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // OUTLINED BUTTON
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Color(0xFF0D47A1),
            textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            side: BorderSide(color: Color(0xFF26C6DA), width: 1.5),
            padding: EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // INPUT FIELDS
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          prefixIconColor: Color(0xFF0D47A1),
          contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Color(0xFF0D47A1), width: 2),
          ),
        ),

        // TEXT THEME
        textTheme: GoogleFonts.playfairDisplayTextTheme().copyWith(
          titleLarge: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
          titleMedium: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          bodyMedium: TextStyle(fontSize: 15, color: Colors.grey[800]),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/login':(context)=> LoginScreen(),
        '/register':(context)=> RegisterScreen(),
        '/home': (context) => DashboardScreen(),
        '/expenses': (context) {
          final userEmail =
              ModalRoute.of(context)!.settings.arguments as String;
          return ExpenseListScreen(userEmail: userEmail);
        },
        '/receipt': (context) {
          final userEmail =
              ModalRoute.of(context)!.settings.arguments as String;
          return ReceiptScanScreen(email: userEmail);
        },
        '/add': (context) {
          final userEmail =
              ModalRoute.of(context)!.settings.arguments as String;
          return AddExpenseScreen(userEmail: userEmail);
        },
        '/faq': (context) {
          final userEmail =
              ModalRoute.of(context)!.settings.arguments as String;
          return FaqScreen(userEmail: userEmail);
        },
        '/contact': (context) {
          final userEmail =
              ModalRoute.of(context)!.settings.arguments as String;
          return ContactUsScreen(userEmail: userEmail);
        },
        '/about': (context) {
          final userEmail =
              ModalRoute.of(context)!.settings.arguments as String;
          return AboutUsScreen(userEmail: userEmail);
        },

      },
    );
  }
}

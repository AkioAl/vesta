import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/models/transaction_model.dart';
import 'data/models/request_model.dart';
import 'data/services/hive_service.dart';
import 'data/providers/transaction_provider.dart';
import 'features/auth/splash_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/otp_screen.dart';
import 'features/auth/create_password_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/transaction/add_transaction_screen.dart';
import 'features/request/request_screen.dart';
import 'features/history/history_screen.dart';
import 'features/statistics/statistics_screen.dart';

import 'data/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  
  // Register generic adapters
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(RequestAdapter());
  
  // Initialize Auth Service
  await AuthService.init();
  
  // If logged in, initialize user specific boxes
  final user = AuthService.getCurrentUser();
  if (user != null) {
    await HiveService.initForUser(user.id);
  }
  
  runApp(const VestaApp());
}

class VestaApp extends StatelessWidget {
  const VestaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider = TransactionProvider();
        if (AuthService.isLoggedIn()) {
          provider.loadAll();
        }
        return provider;
      },
      child: MaterialApp(
        title: 'VESTA',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/verify-otp': (context) => const OtpScreen(),
          '/create-password': (context) => const CreatePasswordScreen(),
          '/home': (context) => const DashboardScreen(),
          '/add-transaction': (context) => const AddTransactionScreen(),
          '/request': (context) => const RequestScreen(),
          '/history': (context) => const HistoryScreen(),
          '/statistics': (context) => const StatisticsScreen(),
        },
      ),
    );
  }
}

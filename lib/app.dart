import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/main/screens/main_shell.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/splash/screens/splash_screen.dart';
import 'features/tickets/screens/create_ticket_screen.dart';
import 'features/tickets/screens/ticket_detail_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/ticket_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/dashboard_repository.dart';
import 'repositories/notification_repository.dart';
import 'repositories/ticket_repository.dart';
import 'repositories/admin_repository.dart';

class HelpdeskApp extends StatelessWidget {
  const HelpdeskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => TicketProvider(TicketRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => DashboardProvider(DashboardRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(NotificationRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminProvider(AdminRepository()),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Helpdesk',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeProvider.themeMode,
            initialRoute: '/splash',
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/splash':
                  return MaterialPageRoute(
                    builder: (_) => const SplashScreen(),
                  );
                case '/login':
                  return MaterialPageRoute(
                    builder: (_) => const LoginScreen(),
                  );
                case '/register':
                  return MaterialPageRoute(
                    builder: (_) => const RegisterScreen(),
                  );
                case '/forgot-password':
                  return MaterialPageRoute(
                    builder: (_) => const ForgotPasswordScreen(),
                  );
                case '/main':
                  return MaterialPageRoute(
                    builder: (_) => const MainShell(),
                  );
                case '/tickets/create':
                  return MaterialPageRoute(
                    builder: (_) => const CreateTicketScreen(),
                  );
                case '/tickets/detail':
                  final ticketId = switch (settings.arguments) {
                    String s => s,
                    _ => '',
                  };
                  if (ticketId.isEmpty) {
                    return MaterialPageRoute(builder: (_) => const MainShell());
                  }
                  return MaterialPageRoute(
                    builder: (_) => TicketDetailScreen(ticketId: ticketId),
                  );
                case '/settings':
                  return MaterialPageRoute(
                    builder: (_) => const SettingsScreen(),
                  );
                default:
                  return MaterialPageRoute(
                    builder: (_) => const SplashScreen(),
                  );
              }
            },
          );
        },
      ),
    );
  }
}

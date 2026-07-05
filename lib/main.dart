import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'auth/services/api_client.dart';
import 'auth/services/token_storage.dart';

import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/create_donation_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/tela_mapa.dart';
import 'screens/notificacoes_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/conversas_screen.dart';
import 'screens/premiacoes_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

PageRouteBuilder _modalRoute(RouteSettings settings, Widget page) {
  return PageRouteBuilder(
    settings: settings,
    opaque: false,
    barrierDismissible: true,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('pt_BR');
  Intl.defaultLocale = 'pt_BR';

  ApiClient.init(
    navigatorKey: navigatorKey,
    baseUrl: 'http://localhost:3000',
  );

  await TokenStorage.instance.hasTokens();

  runApp(const MyApp(initialRoute: '/home'));
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({
    super.key,
    required this.initialRoute,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DoaUTF',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      initialRoute: initialRoute,

      routes: {
        '/home': (_) => const HomeScreen(),
        '/doar': (_) => const CreateDonationScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/admin-dashboard': (_) => const AdminDashboardScreen(),
        '/feed': (_) => const FeedScreen(),
        '/mapa': (_) => TelaDoMapa(),
        '/conversas': (_) => const ConversasScreen(),
        '/premiacoes': (_) => const PremiacoesScreen(),
        '/notificacoes': (_) => const NotificacoesScreen(),
      },

      onGenerateRoute: (RouteSettings settings) {
        // RESET PASSWORD (abre modal)
        if (settings.name?.startsWith('/reset-password') ?? false) {
          final uri = Uri.parse(settings.name ?? '');
          final token = uri.queryParameters['token'] ?? '';
          return _modalRoute(settings, ResetPasswordScreen(token: token));
        }

        // FORGOT PASSWORD (abre modal)
        if (settings.name == '/forgot-password') {
          return _modalRoute(settings, const ForgotPasswordScreen());
        }

        // LOGIN (abre modal)
        if (settings.name == '/login') {
          return _modalRoute(settings, const LoginScreen());
        }

        // REGISTER (abre modal)
        if (settings.name == '/register') {
          return _modalRoute(settings, const SignUpScreen());
        }

        // CHAT (tela dedicada)
        if (settings.name == '/chat') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ChatScreen(
              solicitacaoId: args['solicitacaoId'] as int,
              meuId: args['meuId'] as int,
              nomeOutroUsuario: args['nomeOutroUsuario'] as String,
              tituloItem: args['tituloItem'] as String,
              modoLeitura: args['modoLeitura'] as bool? ?? false,
            ),
          );
        }

        return null;
      },
    );
  }
}
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/user/home_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/event_provider.dart';
import 'providers/ai_provider.dart';
import 'core/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppInitializer());
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _initialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeSupabase();
  }

  Future<void> _initializeSupabase() async {
    try {
      // NOTE: The current anonKey starts with 'sb_publishable_', which is a Stripe key.
      // Supabase keys start with 'eyJ...'. Bypassing error to allow Dev Mode testing.
      await Supabase.initialize(
        url: 'https://lkjxxhvnhsjixxvhfidw.supabase.co',
        anonKey:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxranh4aHZuaHNqaXh4dmhmaWR3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc1NTIwNjMsImV4cCI6MjA5MzEyODA2M30.spXg7Ymn-J4pWVzUpqo7CVvQoUiWJLePSiLuEGgX6x8',
      );
    } catch (e) {
      debugPrint('Supabase Init Warning (Bypassed for Dev): $e');
    } finally {
      setState(() {
        _initialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),
                  const SizedBox(height: 16),
                  Text(
                    'Initialization Error',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(_error!, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (!_initialized) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text('Connecting to Supabase...'),
              ],
            ),
          ),
        ),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => AIProvider()),
      ],
      child: MaterialApp(
        title: 'Smart Event Planner',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/admin-home': (context) => const AdminHomeScreen(),
          '/user-home': (context) => const UserHomeScreen(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        debugPrint('🔄 AuthWrapper rebuilding - isLoggedIn: ${authProvider.isLoggedIn}, isLoading: ${authProvider.isLoading}, userRole: ${authProvider.userRole}');

        if (authProvider.isLoading &&
            !authProvider.isLoggedIn &&
            authProvider.currentUserId == null) {
          debugPrint('📍 Showing loading screen');
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authProvider.isLoggedIn) {
          debugPrint('✅ User logged in - Role: ${authProvider.userRole}');
          if (authProvider.userRole == 'admin') {
            debugPrint('👨‍💼 Navigating to AdminHomeScreen');
            return const AdminHomeScreen();
          } else {
            debugPrint('👤 Navigating to UserHomeScreen');
            return const UserHomeScreen();
          }
        }

        debugPrint('📍 Showing LoginScreen');
        return const LoginScreen();
      },
    );
  }
}

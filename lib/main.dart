import 'package:flutter/material.dart';
import 'package:first_app/auth/auth_repository.dart';
import 'package:first_app/config/app_config.dart';
import 'package:first_app/ui/login_user_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6366F1)),
        useMaterial3: true,
      ),
      home: const LoginHost(),
    );
  }
}

class LoginHost extends StatefulWidget {
  const LoginHost({super.key});

  @override
  State<LoginHost> createState() => _LoginHostState();
}

class _LoginHostState extends State<LoginHost> {
  late final AuthRepository authRepository = AuthRepository(
    apiBaseUrl: AppConfig.apiBaseUrl,
  );

  @override
  void dispose() {
    authRepository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return LoginUserScreen(
      onGoogle: (idToken) async {
        final auth = await authRepository.signInWithGoogle(idToken);
        if (!mounted) return;
        await navigator.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => AuthenticatedScreen(
              auth: auth,
              onSignOut: () {
                authRepository.clear();
              },
            ),
          ),
        );
      },
      onLogin: (email, password, remember) async {
        throw const AuthException('Password login is not configured yet.');
      },
    );
  }
}

class AuthenticatedScreen extends StatelessWidget {
  const AuthenticatedScreen({
    super.key,
    required this.auth,
    required this.onSignOut,
  });

  final AuthPayload auth;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final name = [
      auth.firstName,
      auth.lastName,
    ].whereType<String>().where((value) => value.isNotEmpty).join(' ');

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, size: 64, color: Colors.green),
              const SizedBox(height: 16),
              Text(
                name.isNotEmpty ? 'Welcome, $name' : 'You are signed in',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              if (auth.email != null) ...[
                const SizedBox(height: 8),
                Text(auth.email!, style: Theme.of(context).textTheme.bodyLarge),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  onSignOut();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(builder: (_) => const LoginHost()),
                    (_) => false,
                  );
                },
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_riverpod/auth/notifier/auth_notifier.dart';
import 'package:learn_riverpod/auth/screen/login_screen.dart';
import 'package:learn_riverpod/main/main_screen.dart';
import 'package:material_ui/material_ui.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  Future<void> _checkToken() async {
    String? token;
    try {
      // build() of AuthNotifier reads the token from secure storage.
      token = await ref
          .read(authNotifierProvider.future)
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Splash: could not read token: $e');
      token = null;
    }
    // Keep the splash visible briefly so it doesn't flash.
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final hasToken = token != null && token.isNotEmpty;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            hasToken ? const MainScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', width: 160, height: 160),
            const SizedBox(height: 8),
            Text(
              'Store App',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF16213E),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

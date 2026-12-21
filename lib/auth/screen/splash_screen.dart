import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_riverpod/auth/notifier/auth_notifier.dart';
import 'package:learn_riverpod/auth/screen/login_screen.dart';
import 'package:learn_riverpod/lesson7/screen/fetch_product_screen.dart';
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
            hasToken ? const FetchProductScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: colorScheme.onPrimary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.storefront_rounded,
                size: 64,
                color: colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Store App',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: colorScheme.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

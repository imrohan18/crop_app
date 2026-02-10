import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../widgets/big_button.dart';
import '../widgets/agri_card.dart';
import '../widgets/agri_scaffold.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  void _handleLogin() {
    final email = _emailCtrl.text.trim();
    if (email.isNotEmpty) {
      Provider.of<UserProvider>(context, listen: false).login(email, 'password');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  void _handleGuest() {
    Provider.of<UserProvider>(context, listen: false).loginAsGuest();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AgriScaffold(
      title: "Login",
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AgriCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Icon(Icons.lock_rounded, size: 44, color: theme.colorScheme.primary),
                const SizedBox(height: 10),
                Text(
                  "Welcome Back",
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  "Log in or continue as guest to start soil analysis.",
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AgriCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: theme.textTheme.bodyLarge,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  style: theme.textTheme.bodyLarge,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 18),
                BigButton(
                  text: "Login",
                  onPressed: _handleLogin,
                ),
                const SizedBox(height: 12),
                BigButton(
                  text: "Continue as Guest",
                  isSecondary: true,
                  onPressed: _handleGuest,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

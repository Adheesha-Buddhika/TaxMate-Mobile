
import 'dart:async';

import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/set_new_password_screen.dart';
import 'services/browser_tab_channel.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  String? resetToken;

  try {
    final fragment = Uri.base.fragment;

    if (fragment.isNotEmpty) {
      final values = Uri.splitQueryString(fragment);
      resetToken = values['reset'];
    }
  } catch (_) {
    resetToken = null;
  }

  runApp(TaxMateApp(resetToken: resetToken));
}

class TaxMateApp extends StatefulWidget {
  final String? resetToken;

  const TaxMateApp({super.key, this.resetToken});

  @override
  State<TaxMateApp> createState() => _TaxMateAppState();
}

class _TaxMateAppState extends State<TaxMateApp> {
  final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>();

  late final BrowserTabChannel _channel;
  StreamSubscription<String>? _tokenSubscription;

  bool _isHandoffTab = false;

  @override
  void initState() {
    super.initState();

    _channel = BrowserTabChannel();

    _tokenSubscription = _channel.tokens.listen((token) {
      if (!mounted || token.isEmpty) return;

      print('TAXMATE: Navigating to new password screen');

      _navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => SetNewPasswordScreen(token: token),
        ),
        (route) => false,
      );
    });

    final token = widget.resetToken;

    if (token != null && token.isNotEmpty) {
      _isHandoffTab = true;
      _channel.send(token);
    }
  }

  @override
  void dispose() {
    _tokenSubscription?.cancel();
    _channel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'TaxMate',
      debugShowCheckedModeBanner: false,
      theme: buildTaxMateTheme(),
      home: _isHandoffTab
          ? const ResetLinkSentScreen()
          : const LoginScreen(),
    );
  }
}

class ResetLinkSentScreen extends StatelessWidget {
  const ResetLinkSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 85,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Reset Link Sent Successfully!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your reset link has been sent to your '
                    'original TaxMate tab.\n\n'
                    'Please return to your already-open TaxMate '
                    'tab to enter your new password.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'You can close this tab after returning '
                    'to the original tab.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import '../services/backend_service.dart';
import '../widgets/site_copy_text.dart';
import '../widgets/pact_auth_surface.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    this.onAuthenticated,
    this.compact = false,
    this.returnModule,
  });
  final VoidCallback? onAuthenticated;
  final bool compact;
  final String? returnModule;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  StreamSubscription<dynamic>? _auth;
  bool _loading = false;
  bool _finished = false;
  String? _message;
  @override
  void initState() {
    super.initState();
    _auth = BackendService.authChanges?.listen((_) {
      if (!mounted || _finished || !BackendService.hasGoogleAccount) return;
      _finished = true;
      if (widget.onAuthenticated case final callback?) {
        callback();
      } else if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() {
    _auth?.cancel();
    super.dispose();
  }

  Future<void> _google() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await BackendService.signInWithGoogle(returnModule: widget.returnModule);
    } catch (_) {
      if (mounted)
        setState(
          () => _message = 'Google sign-in could not start. Please try again.',
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => PactAuthSurface(
    compact: widget.compact,
    title: const SiteCopyText(
      'copy.auth_page.m1.c27e9c98',
      'Welcome back.',
      style: TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w600,
        letterSpacing: -1.5,
        height: 1.1,
      ),
    ),
    subtitle: const SiteCopyText(
      'copy.auth_page.m2.190e153',
      'Use your Google account to sign in or join Pactus, and pick up where you left off.',
      style: TextStyle(color: Color(0xFF393740), fontSize: 20, height: 1.6),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('google-sign-in'),
          onPressed: _loading ? null : _google,
          icon: _loading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text(
                  'G',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                ),
          label: const SiteCopyText(
            'copy.auth_page.m5.1ef2c91b',
            'Continue with Google',
            style: TextStyle(fontSize: 21),
          ),
        ),
        const SizedBox(height: 28),
        if (_message != null)
          Semantics(
            liveRegion: true,
            child: Text(
              _message!,
              style: const TextStyle(color: Color(0xFF6255DC), fontSize: 16),
            ),
          ),
        const SizedBox(height: 24),
      ],
    ),
  );
}

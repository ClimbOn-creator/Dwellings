import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/webinar_admin_page.dart';
import '../services/webinar_admin_service.dart';

/// Hidden from public visitors. Server authorization still guards every action.
class WebinarAdminLink extends StatefulWidget {
  const WebinarAdminLink({super.key});
  @override
  State<WebinarAdminLink> createState() => _WebinarAdminLinkState();
}

class _WebinarAdminLinkState extends State<WebinarAdminLink> {
  final _repo = const SupabaseWebinarAdminRepository();
  bool _allowed = false;
  int _generation = 0;
  StreamSubscription<void>? _auth;
  @override
  void initState() {
    super.initState();
    _check();
    _auth = _repo.authChanges?.listen((_) {
      if (!mounted) return;
      setState(() => _allowed = false);
      _check();
    });
  }

  Future<void> _check() async {
    final generation = ++_generation, user = _repo.userId;
    final allowed = await _repo.allowed();
    if (mounted && generation == _generation && user == _repo.userId) {
      setState(() => _allowed = allowed);
    }
  }

  @override
  void dispose() {
    ++_generation;
    _auth?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => !_allowed
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  settings: const RouteSettings(name: 'webinar-admin'),
                  builder: (_) => const WebinarAdminPage(),
                ),
              ),
              icon: const Icon(Icons.event_note_outlined),
              label: const Text('Manage webinars · admin'),
            ),
          ),
        );
}

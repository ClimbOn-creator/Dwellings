import 'package:flutter/material.dart';
import '../services/backend_service.dart';
import '../screens/auth_page.dart';

/// The protected subtree exists only while a Google account is signed in.
class GoogleAccountGate extends StatelessWidget {
  const GoogleAccountGate({
    super.key,
    required this.builder,
    this.returnModule,
    this.readAccess,
    this.accessChanges,
  });
  final WidgetBuilder builder;
  final String? returnModule;
  final bool Function()? readAccess;
  final Stream<dynamic>? accessChanges;
  @override
  Widget build(BuildContext context) => StreamBuilder<dynamic>(
    stream: accessChanges ?? BackendService.authChanges,
    builder: (context, _) =>
        (readAccess?.call() ?? BackendService.hasGoogleAccount)
        ? KeyedSubtree(
            key: ValueKey(BackendService.user?.id),
            child: builder(context),
          )
        : AuthPage(returnModule: returnModule, onAuthenticated: () {}),
  );
}

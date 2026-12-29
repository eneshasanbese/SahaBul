import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../repositories/account_repository.dart';
import '../services/api_client.dart';
import 'account/splash_view.dart';
import 'states/error_view.dart';

/// Oturum belli olana kadar [child]'ı ağaca koymaz; Giriş bir an görünüp kaybolmaz.
class SessionGate extends StatefulWidget {
  const SessionGate({super.key, required this.child});

  final Widget child;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() =>
      context.read<SessionProvider>().start(AccountRepository(context.read<ApiClient>()).get);

  @override
  Widget build(BuildContext context) =>
      switch (context.select((SessionProvider session) => session.startState)) {
        Starting() => const SplashView(),
        StartFailed(:final error) => Scaffold(body: ErrorView(error, _start)),
        Started() => widget.child,
      };
}

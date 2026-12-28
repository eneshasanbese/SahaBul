import 'package:flutter/material.dart';

/// Kendi prompt'u henüz uygulanmamış ekranın yerinde durur.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text(name)));
}

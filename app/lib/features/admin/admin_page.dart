import 'package:flutter/material.dart';

/// Guarded by Caddy Basic Auth on `/admin*` — not by app code.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ADMIN')),
      body: Center(
        child: Text('ADMIN', style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}

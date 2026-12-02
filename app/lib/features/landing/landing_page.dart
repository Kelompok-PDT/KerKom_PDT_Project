import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('HELLO MONDAY')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('LANDING', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.go('/katalog'),
              child: const Text('KATALOG'),
            ),
          ],
        ),
      ),
    );
  }
}

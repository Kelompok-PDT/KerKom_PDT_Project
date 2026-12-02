import 'package:flutter/material.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KATALOG')),
      body: Center(
        child: Text(
          'KATALOG',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}

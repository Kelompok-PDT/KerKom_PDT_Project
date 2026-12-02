import 'package:flutter/material.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PRODUK')),
      body: Center(
        child: Text(slug, style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}

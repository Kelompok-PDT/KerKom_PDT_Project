import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_error.dart';
import '../../core/auth/auth_controller.dart';

// Struktur dan tampilan mengikuti contoh code_login_page (LoginPage),
// bedanya: login dicek ke backend lewat AuthController, bukan pindah halaman.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool isHidden = true;
  bool isLoading = false;
  String? errorMessage;

  TextEditingController emailC = TextEditingController();
  TextEditingController passC = TextEditingController();

  @override
  void dispose() {
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }

  // Border bulat (radius 50) seperti di contoh. Ditulis untuk semua keadaan
  // field karena tema aplikasi punya border sendiri untuk enabled/focused.
  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(50),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Future<void> login() async {
    final email = emailC.text.trim();
    final password = passC.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => errorMessage = "Email dan password wajib diisi.");
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Kalau berhasil, router otomatis pindah ke dashboard.
      await ref.read(authControllerProvider.notifier).login(email, password);
    } on ApiException catch (e) {
      if (mounted) setState(() => errorMessage = e.message);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        centerTitle: true,
        title: const Text(
          "LOGIN ADMIN",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(30),
        children: [
          TextField(
            controller: emailC,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 30,
                vertical: 20,
              ),
              label: const Text("Email Address"),
              border: _border(Colors.grey),
              enabledBorder: _border(Colors.grey),
              focusedBorder: _border(Colors.cyan, width: 2),
              prefixIcon: const Icon(Icons.email),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: passC,
            obscureText: isHidden,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => login(),
            decoration: InputDecoration(
              label: const Text("Password"),
              border: _border(Colors.grey),
              enabledBorder: _border(Colors.grey),
              focusedBorder: _border(Colors.cyan, width: 2),
              prefixIcon: const Icon(Icons.key),
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    isHidden = !isHidden;
                  });
                },
                icon: Icon(
                  isHidden ? Icons.remove_red_eye : Icons.visibility_off,
                ),
              ),
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 20),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ],
          const SizedBox(height: 60),
          ElevatedButton(
            onPressed: isLoading ? null : login,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text("LOGIN"),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text("Kembali ke toko"),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const authGreen = Color(0xFF087F5B);

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool isRegister = false;
  bool loading = false;

  final supabase = Supabase.instance.client;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      message('Email dan password wajib diisi.');
      return;
    }

    if (isRegister &&
        (name.text.trim().isEmpty || phone.text.trim().isEmpty)) {
      message('Nama lengkap dan nomor HP wajib diisi.');
      return;
    }

    setState(() => loading = true);

    try {
      if (isRegister) {
        final result = await supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {
            'full_name': name.text.trim(),
            'phone': phone.text.trim(),
          },
          emailRedirectTo: 'ojolminangkabau://login-callback',
        );

        if (!mounted) return;

        if (result.session == null) {
          message('Pendaftaran berhasil. Silakan cek email untuk konfirmasi.');
        } else {
          message('Akun berhasil dibuat!');
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );

        if (!mounted) return;
        message('Login berhasil!');
      }
    } on AuthException catch (e) {
      if (mounted) message(e.message);
    } catch (e) {
      if (mounted) message('Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget field(
    String label,
    TextEditingController controller, {
    bool obscure = false,
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.two_wheeler, size: 75, color: authGreen),
                const SizedBox(height: 12),
                const Text(
                  'OJOL MINANGKABAU',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: authGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isRegister ? 'Buat akun baru' : 'Selamat datang kembali',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 28),
                if (isRegister) ...[
                  field('Nama lengkap', name),
                  field(
                    'Nomor HP',
                    phone,
                    keyboard: TextInputType.phone,
                  ),
                ],
                field('Email', email, keyboard: TextInputType.emailAddress),
                field('Password', password, obscure: true),
                const SizedBox(height: 8),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: authGreen,
                    ),
                    onPressed: loading ? null : submit,
                    child: Text(
                      loading
                          ? 'Memproses...'
                          : isRegister
                              ? 'Daftar Sekarang'
                              : 'Login',
                    ),
                  ),
                ),
                TextButton(
                  onPressed: loading
                      ? null
                      : () => setState(() => isRegister = !isRegister),
                  child: Text(
                    isRegister
                        ? 'Sudah punya akun? Login'
                        : 'Belum punya akun? Daftar',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Akun Saya'),
        backgroundColor: authGreen,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CircleAvatar(
              radius: 38,
              backgroundColor: Color(0xFFE4F3EC),
              child: Icon(Icons.person, size: 45, color: authGreen),
            ),
            const SizedBox(height: 18),
            Text(
              user?.userMetadata?['full_name']?.toString() ?? 'Pengguna',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              user?.email ?? '-',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 30),
            OutlinedButton.icon(
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

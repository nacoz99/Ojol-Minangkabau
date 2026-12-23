
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';
import 'auth_pages.dart';
import 'update_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const OjolMinangkabauApp());
}

const green = Color(0xFF087F5B);

class OjolMinangkabauApp extends StatelessWidget {
  const OjolMinangkabauApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ojol Minangkabau',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: green,
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
      ),
      home: const AuthGate(),
    );
  }
}


class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (Supabase.instance.client.auth.currentSession != null) {
          return const MainPage();
        }
        return const AuthPage();
      },
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedTab = 0;

  final pages = const [
    HomePage(),
    SimplePage(title: 'Pesanan', icon: Icons.receipt_long,
        description: 'Riwayat dan status pesanan kamu akan tampil di sini.'),
    SimplePage(title: 'Chat', icon: Icons.chat_bubble_outline,
        description: 'Percakapan dengan driver dan pelanggan.'),
    AccountPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        indicatorColor: green.withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.receipt_long),
              label: 'Pesanan'),
          NavigationDestination(icon: Icon(Icons.chat_outlined),
              label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.person_outline),
              label: 'Akun'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  final services = const [
    {'name': 'Ojol', 'icon': Icons.two_wheeler},
    {'name': 'Mobil', 'icon': Icons.directions_car},
    {'name': 'Makanan', 'icon': Icons.restaurant},
    {'name': 'Kurir', 'icon': Icons.local_shipping},
    {'name': 'Belanja', 'icon': Icons.shopping_bag},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: const Text('OJOL MINANGKABAU',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        actions: [
          IconButton(
            tooltip: 'Periksa pembaruan',
            icon: const Icon(Icons.system_update_alt),
            onPressed: () => checkAppUpdate(context),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const SimplePage(
                  title: 'Notifikasi',
                  icon: Icons.notifications_none,
                  description: 'Notifikasi kamu akan tampil di sini.',
                ),
              ));
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: green,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Salam, Urang Minang!',
                    style: TextStyle(color: Colors.white70)),
                SizedBox(height: 8),
                Text('Mau pergi ke mana hari ini?',
                    style: TextStyle(color: Colors.white,
                        fontSize: 21, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                Row(children: [
                  Icon(Icons.location_on, color: Colors.white),
                  SizedBox(width: 6),
                  Text('Padang, Sumatera Barat',
                      style: TextStyle(color: Colors.white)),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const Text('Layanan Kami',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: services.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              final service = services[index];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ServicePage(
                      title: service['name'] as String,
                      icon: service['icon'] as IconData,
                    ),
                  ));
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(service['icon'] as IconData,
                          size: 34, color: green),
                      const SizedBox(height: 10),
                      Text(service['name'] as String,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          const Text('Promo Hari Ini',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE4F3EC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(children: [
              Icon(Icons.local_offer, color: green, size: 35),
              SizedBox(width: 14),
              Expanded(child: Text(
                'Nikmati kemudahan transportasi dan layanan lokal Minangkabau.',
                style: TextStyle(color: Color(0xFF145A42),
                    fontWeight: FontWeight.w600),
              )),
            ]),
          ),
        ],
      ),
    );
  }
}



Future<void> checkAppUpdate(BuildContext context) async {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Memeriksa pembaruan...')),
  );

  final update = await UpdateService.checkUpdate();

  if (!context.mounted) return;

  if (update == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Aplikasi sudah menggunakan versi terbaru.'),
      ),
    );
    return;
  }

  final version = update['version']?.toString() ?? '';
  final notes = update['notes']?.toString() ?? '';
  final url = update['url']?.toString() ?? '';

  if (url.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Link APK tidak ditemukan.')),
    );
    return;
  }

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Pembaruan tersedia'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Versi terbaru: $version'),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(notes),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Nanti'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            _downloadUpdate(context, url);
          },
          child: const Text('Update'),
        ),
      ],
    ),
  );
}

Future<void> _downloadUpdate(BuildContext context, String url) async {
  double progress = 0;
  bool started = false;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          if (!started) {
            started = true;

            Future.microtask(() async {
              try {
                await UpdateService.downloadAndInstall(url, (value) {
                  if (dialogContext.mounted) {
                    setDialogState(() => progress = value);
                  }
                });

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Update gagal: $e')),
                  );
                }
              }
            });
          }

          return AlertDialog(
            title: const Text('Mengunduh pembaruan'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 12),
                Text('${(progress * 100).toStringAsFixed(0)}%'),
              ],
            ),
          );
        },
      );
    },
  );
}

class ServicePage extends StatefulWidget {
  final String title;
  final IconData icon;

  const ServicePage({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();
  final noteController = TextEditingController();

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    noteController.dispose();
    super.dispose();
  }

  int get estimatedPrice {
    return widget.title == 'Mobil' ? 15000 : 10000;
  }

  Future<void> submitOrder() async {
    if (pickupController.text.trim().isEmpty ||
        destinationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi lokasi jemput dan tujuan terlebih dahulu.'),
        ),
      );
      return;
    }

    final client = Supabase.instance.client;
    final user = client.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu.')),
      );
      return;
    }

    try {
      await client.from('orders').insert({
        'customer_id': user.id,
        'service_type': widget.title.toLowerCase(),
        'pickup_address': pickupController.text.trim(),
        'destination_address': destinationController.text.trim(),
        'note': noteController.text.trim(),
        'estimated_price': estimatedPrice,
      });

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pesanan Berhasil Dibuat'),
          content: Text(
            'Layanan: ${widget.title}\n'
            'Jemput: ${pickupController.text}\n'
            'Tujuan: ${destinationController.text}\n'
            'Estimasi tarif: Rp$estimatedPrice\n\n'
            'Pesanan tersimpan dan menunggu driver.',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('Selesai'),
            ),
          ],
        ),
      );
    } on PostgrestException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: ${e.message}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e')),
        );
      }
    }
  }

  Widget buildField(
    String label,
    String hint,
    IconData icon,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: green),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pesan ${widget.title}'),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Icon(widget.icon, size: 65, color: green),
          ),
          const SizedBox(height: 20),
          const Text(
            'Mau dijemput dari mana?',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          buildField(
            'Lokasi penjemputan',
            'Contoh: Padang Barat',
            Icons.my_location,
            pickupController,
          ),
          buildField(
            'Lokasi tujuan',
            'Masukkan alamat tujuan',
            Icons.location_on,
            destinationController,
          ),
          buildField(
            'Catatan untuk driver',
            'Opsional',
            Icons.notes,
            noteController,
          ),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE4F3EC),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimasi tarif awal',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 6),
                Text(
                  'Rp${estimatedPrice.toString()}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
                const Text(
                  'Tarif simulasi, belum berdasarkan jarak.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
              onPressed: submitOrder,
              child: const Text(
                'Lanjutkan Pesanan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class SimplePage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const SimplePage({
    super.key,
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 70, color: green),
              const SizedBox(height: 18),
              Text(title, style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(description, textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}

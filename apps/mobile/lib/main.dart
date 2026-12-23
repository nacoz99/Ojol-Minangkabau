
import 'package:flutter/material.dart';

void main() {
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
      home: const MainPage(),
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
    SimplePage(title: 'Akun', icon: Icons.person_outline,
        description: 'Pengaturan profil dan akun kamu.'),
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

class ServicePage extends StatelessWidget {
  final String title;
  final IconData icon;

  const ServicePage({super.key, required this.title, required this.icon});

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
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 75, color: green),
              const SizedBox(height: 20),
              Text('Layanan $title',
                  style: const TextStyle(fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(
                'Halaman pemesanan $title sedang disiapkan. '
                'Fitur pemesanan akan kita bangun pada tahap berikutnya.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Colors.black54),
              ),
            ],
          ),
        ),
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

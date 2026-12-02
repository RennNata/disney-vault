import 'package:flutter/material.dart';
import 'package:disney_vault/services/auth_service.dart';
import 'package:disney_vault/routes/app_routes.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  // Pengecekan token login secara otomatis dengan jeda waktu singkat (splash effect)
  Future<void> _checkLoginStatus() async {
    // Berikan jeda 2 detik untuk menampilkan logo/splash screen
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Cek apakah token tersimpan di local storage/secure storage
    final token = await _authService.getToken();

    if (token != null && token.isNotEmpty) {
      // Jika sudah login, arahkan ke Home
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      // Jika belum login, arahkan ke Login / Landing Page
      Navigator.pushReplacementNamed(context, AppRoutes.register); // Sesuaikan rute login kamu
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1B4B), // Warna tema khas Disney Vault
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo atau Ikon Aplikasi
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF6B4EFF).withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 55,
                backgroundColor: Colors.white,
                backgroundImage: const NetworkImage(
                  'https://static.vecteezy.com/system/resources/thumbnails/073/495/217/small/disney-plus-logo-circular-glossy-icon-with-transparent-background-free-png.png',
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Disney Vault',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your Personal Disney Character Collection',
              style: TextStyle(
                fontSize: 13,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 48),
            // Indikator loading halus di bawah logo
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: Color(0xFF6B4EFF),
                strokeWidth: 2.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import '../routes/app_routes.dart';

// class SplashPage extends StatelessWidget {
//   const SplashPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Background Gambar Karakter/Film Disney dengan Overlay Gelap
//           Positioned.fill(
//             child: Image.network(
//               'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=800', // Ganti URL dengan gambar bertema disney/magic jika ada
//               fit: BoxFit.cover,
//               errorBuilder: (context, error, stackTrace) {
//                 // Fallback jika gambar diblokir CORS atau link mati (404/403)
//                 return Container(
//                   width: 60,
//                   height: 60,
//                   color: Colors.grey[200],
//                   child: const Icon(Icons.person, color: Colors.grey, size: 30),
//                 );
//               },
//             ),
//           ),
//           Positioned.fill(
//             child: Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     const Color(0xFF1E1B4B).withOpacity(0.6),
//                     const Color(0xFF1E1B4B).withOpacity(0.95),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // Konten Utama (Logo & Tombol)
//           SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Spacer(),
                  
//                   // Logo Melingkar Disney
//                   Container(
//                     padding: const EdgeInsets.all(4),
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: const Color(0xFF6B4EFF).withOpacity(0.5),
//                           blurRadius: 20,
//                           spreadRadius: 5,
//                         ),
//                       ],
//                     ),
//                     child: CircleAvatar(
//                       radius: 55,
//                       backgroundColor: Colors.white,
//                       backgroundImage: const NetworkImage(
//                         'https://static.vecteezy.com/system/resources/thumbnails/073/495/217/small/disney-plus-logo-circular-glossy-icon-with-transparent-background-free-png.png',
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   // Judul & Deskripsi Aplikasi
//                   const Text(
//                     'Disney Vault',
//                     style: TextStyle(
//                       fontSize: 32,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                       letterSpacing: 1.2,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   const Text(
//                     'Simpan dan jelajahi seluruh koleksi karakter magismu di sini.',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.white70,
//                     ),
//                   ),
//                   const Spacer(),

//                   // Tombol Login (Elevated Button)
//                   SizedBox(
//                     width: double.infinity,
//                     height: 52,
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF6B4EFF),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         elevation: 5,
//                       ),
//                       onPressed: () {
//                         Navigator.pushNamed(context, AppRoutes.login);
//                       },
//                       child: const Text(
//                         'Login',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),

//                   // Tombol Register (Outlined Button)
//                   SizedBox(
//                     width: double.infinity,
//                     height: 52,
//                     child: OutlinedButton(
//                       style: OutlinedButton.styleFrom(
//                         side: const BorderSide(color: Colors.white, width: 1.5),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                       ),
//                       onPressed: () {
//                         Navigator.pushNamed(context, AppRoutes.register);
//                       },
//                       child: const Text(
//                         'Register Akun Baru',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
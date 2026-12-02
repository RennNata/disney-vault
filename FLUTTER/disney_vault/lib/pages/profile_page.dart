import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:disney_vault/constant/api_constant.dart';
import 'package:disney_vault/services/auth_service.dart';
import 'package:disney_vault/routes/app_routes.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  int _currentIndex = 3; // Index 3 untuk Profile di Bottom Navigation

  bool _isLoading = true;
  String _userName = 'Disney Collector';
  String _userEmail = 'collector@disneyvault.com';
  int _totalCollection = 0;
  int _totalFranchises = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserProfileAndStats();
  }

  // Mengambil data profil dan statistik jumlah koleksi user dari backend Laravel
  Future<void> _fetchUserProfileAndStats() async {
    try {
      final token = await _authService.getToken();

      // 1. Ambil data user yang sedang login (jika endpoint /user tersedia)
      final userResponse = await http.get(
        Uri.parse('${ApiConstant.baseUrl}/user'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (userResponse.statusCode == 200) {
        final userData = jsonDecode(userResponse.body);
        setState(() {
          _userName = userData['name'] ?? 'Disney Collector';
          _userEmail = userData['email'] ?? 'collector@disneyvault.com';
        });
      }

      // 2. Ambil total karakter di koleksi user
      final charsResponse = await http.get(
        Uri.parse('${ApiConstant.baseUrl}/disney-chars'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (charsResponse.statusCode == 200) {
        final decodedChars = jsonDecode(charsResponse.body);
        List<dynamic> allChars = [];
        if (decodedChars is List) {
          allChars = decodedChars;
        } else if (decodedChars is Map && decodedChars.containsKey('data') && decodedChars['data'] is List) {
          allChars = decodedChars['data'];
        }
        _totalCollection = allChars.length;
      }

      // 3. Ambil total franchise milik user
      final franchiseResponse = await http.get(
        Uri.parse('${ApiConstant.baseUrl}/franchises'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (franchiseResponse.statusCode == 200) {
        final decodedFranchise = jsonDecode(franchiseResponse.body);
        List<dynamic> allFranchises = [];
        if (decodedFranchise is List) {
          allFranchises = decodedFranchise;
        } else if (decodedFranchise is Map && decodedFranchise.containsKey('data') && decodedFranchise['data'] is List) {
          allFranchises = decodedFranchise['data'];
        }
        _totalFranchises = allFranchises.length;
      }

      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint('Error fetching profile data: $e');
    }
  }

  // Fungsi Logout
  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
  }

  void _onItemTapped(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.home);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, AppRoutes.explore);
        break;
      case 2:
        Navigator.pushReplacementNamed(context, AppRoutes.collection);
        break;
      case 3:
        // Sedang di halaman profile
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6B4EFF)))
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Header Biru / Ungu Melengkung (Meniru Desain Referensi)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 60, bottom: 30, left: 20, right: 20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E1B4B),
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                    ),
                    child: Column(
                      children: [
                        // Bar Atas (Judul & Tombol Pengaturan)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(width: 24), // Penyeimbang alignment
                            const Text(
                              'Profile',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            // IconButton(
                            //   icon: const Icon(Icons.settings_rounded, color: Colors.white, size: 22),
                            //   onPressed: () {
                            //     ScaffoldMessenger.of(context).showSnackBar(
                            //       const SnackBar(content: Text('Pengaturan akun belum tersedia.')),
                            //     );
                            //   },
                            // ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Foto Profil Bulat
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white24, width: 2),
                          ),
                          child: const CircleAvatar(
                            radius: 45,
                            backgroundColor: Color(0xFF6B4EFF),
                            child: Icon(Icons.person_rounded, size: 50, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Nama User
                        Text(
                          _userName,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Official Disney Vault Collector',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 24),

                        // Statistik Kotak (Total Koleksi & Franchise)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildStatItem(_totalCollection.toString(), 'Characters Saved'),
                              Container(height: 30, width: 1, color: Colors.white24),
                              _buildStatItem(_totalFranchises.toString(), 'Collections'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Informasi Detail Akun (Email & Info Lainnya)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      children: [
                        _buildInfoCard(Icons.email_rounded, 'Email', _userEmail),
                        const SizedBox(height: 30),

                        // Tombol Logout
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _logout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade50,
                              foregroundColor: Colors.red.shade600,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: Colors.red.shade200),
                              ),
                            ),
                            icon: const Icon(Icons.logout_rounded),
                            label: const Text(
                              'Log Out from Vault',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1B4B),
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home_rounded, 'Home', 0),
            _buildNavItem(Icons.explore_rounded, 'Explore', 1),
            _buildNavItem(Icons.lock_rounded, 'My Collection', 2),
            _buildNavItem(Icons.person_rounded, 'Profile', 3),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF6B4EFF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF6B4EFF), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF1E1B4B), fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6B4EFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.white60, size: 20),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
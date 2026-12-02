import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:disney_vault/constant/api_constant.dart';
import 'package:disney_vault/services/auth_service.dart';
import 'package:disney_vault/routes/app_routes.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  bool _isLoading = true;
  List<dynamic> _characters = [];
  final AuthService _authService = AuthService();

  String _userName = 'Disney Vault User';

  @override
  void initState() {
    super.initState();
    _fetchPublicApiData();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final token = await _authService.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstant.baseUrl}/user'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        setState(() {
          _userName = decoded['name'] ?? 'Disney Vault User';
        });
      }
    } catch (e) {
      debugPrint('Error fetching user data: $e');
    }
  }

  Future<void> _fetchPublicApiData() async {
    try {
      final response = await http.get(Uri.parse('https://api.disneyapi.dev/character'));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        setState(() {
          _characters = decoded['data'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error fetching public API: $e');
    }
  }

  void _saveToMyVault(Map<String, dynamic> character) {
    Navigator.pushNamed(
      context,
      AppRoutes.addChar,
      arguments: character,
    );
  }

  // Helper untuk subtitle kategori grid
  String _getCategorySubtitle(Map<String, dynamic> char) {
    if (char['films'] != null && (char['films'] as List).isNotEmpty) {
      return (char['films'] as List).join(', ');
    } else if (char['tvShows'] != null && (char['tvShows'] as List).isNotEmpty) {
      return (char['tvShows'] as List).join(', ');
    } else if (char['shortFilms'] != null && (char['shortFilms'] as List).isNotEmpty) {
      return (char['shortFilms'] as List).join(', ');
    } else if (char['videoGames'] != null && (char['videoGames'] as List).isNotEmpty) {
      return (char['videoGames'] as List).join(', ');
    }
    return 'Classic Disney';
  }

  // Helper untuk badge kategori grid
  String _getCategoryBadge(Map<String, dynamic> char) {
    if (char['films'] != null && (char['films'] as List).isNotEmpty) {
      return 'Film';
    } else if (char['tvShows'] != null && (char['tvShows'] as List).isNotEmpty) {
      return 'TV Show';
    } else if (char['shortFilms'] != null && (char['shortFilms'] as List).isNotEmpty) {
      return 'Short Film';
    } else if (char['videoGames'] != null && (char['videoGames'] as List).isNotEmpty) {
      return 'Video Game';
    }
    return 'Classic';
  }
  
  // Fungsi untuk menangani navigasi berdasarkan index Bottom Nav
  void _onItemTapped(int index) {
    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.explore,
          (route) => false,
        );
        break;
      case 2:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.collection,
          (route) => false,
        );
        break;
      case 3:
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.profilePage, (route) => false);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ambil 10 karakter teratas untuk halaman Home
    final limitedCharacters = _characters.take(10).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6B4EFF)))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, 
                  children: [
                    // Header: Profil Diperbesar (Tanpa Tombol Notifikasi)
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 32, // Diperbesar dari 24 ke 32
                          backgroundImage: NetworkImage(
                              'https://i.pinimg.com/236x/dd/f0/11/ddf0110aa19f445687b737679eec9cb2.jpg'),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome back,',
                              style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _userName,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)), // Ukuran teks diperbesar
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Banner Judul Utama
                    const Text(
                      'Explore Disney Characters\n& Save them to Your Collection',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1B4B),
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section Title dengan Tombol "See all" ke Explore Page
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Disney Characters',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.explore);
                          },
                          child: const Text(
                            'See all',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B4EFF)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Grid Karakter Besar (2 Kolom seperti Explore)
                    limitedCharacters.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: Text('Character not found', style: TextStyle(color: Colors.grey)),
                            ),
                          )
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: limitedCharacters.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2, // Sebaris 2 kotak
                              childAspectRatio: 0.68,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                            ),
                            itemBuilder: (context, index) {
                              final character = limitedCharacters[index];
                              final imageUrl = character['imageUrl'] ?? '';
                              final name = character['name'] ?? 'Disney Character';
                              final subtitle = _getCategorySubtitle(character);
                              final badge = _getCategoryBadge(character);

                              return GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.detail,
                                    arguments: character,
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    color: const Color(0xFF1E1B4B),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        // 1. Gambar Full Card
                                        imageUrl.isNotEmpty
                                            ? Image.network(
                                                imageUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return Container(
                                                    color: Colors.grey[200],
                                                    child: const Icon(Icons.person, color: Colors.grey, size: 30),
                                                  );
                                                },
                                              )
                                            : Container(
                                                color: const Color(0xFF2D2A5E),
                                                child: const Icon(Icons.person, color: Colors.white54, size: 48),
                                              ),

                                        // 2. Gradient Gelap
                                        Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.black.withOpacity(0.15),
                                                Colors.transparent,
                                                Colors.black.withOpacity(0.75),
                                                Colors.black.withOpacity(0.95),
                                              ],
                                              stops: const [0.0, 0.35, 0.72, 1.0],
                                            ),
                                          ),
                                        ),

                                        // 3. Badge Kategori
                                        Positioned(
                                          top: 10,
                                          left: 10,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(0.55),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.auto_awesome, color: Color(0xFFA78BFA), size: 12),
                                                const SizedBox(width: 4),
                                                Text(
                                                  badge,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        // 4. Tombol Plus (+) untuk menuju AddCharPage
                                        Positioned(
                                          top: 6,
                                          right: 6,
                                          child: Material(
                                            color: const Color(0xFF6B4EFF),
                                            shape: const CircleBorder(),
                                            child: InkWell(
                                              customBorder: const CircleBorder(),
                                              onTap: () => _saveToMyVault(character),
                                              child: const Padding(
                                                padding: EdgeInsets.all(6.0),
                                                child: Icon(Icons.add_rounded, color: Colors.white, size: 18),
                                              ),
                                            ),
                                          ),
                                        ),

                                        // 5. Nama Karakter & Kategori di Bawah
                                        Positioned(
                                          left: 12,
                                          right: 12,
                                          bottom: 12,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                name,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                subtitle,
                                                style: TextStyle(
                                                  color: Colors.white.withOpacity(0.8),
                                                  fontSize: 11,
                                                  height: 1.3,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),

      // Bottom Navigation Bar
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
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// import 'package:disney_vault/constant/api_constant.dart';
// import 'package:disney_vault/services/auth_service.dart';
import 'package:disney_vault/routes/app_routes.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  int _currentIndex = 1; // Index 1 karena ini halaman Explore
  bool _isLoading = true;
  List<dynamic> _characters = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  // final AuthService _authService = AuthService();

  final List<String> _categories = [
    'All',
    'Films',
    'Short Films',
    'TV Shows',
    'Video Games',
  ];

  @override
  void initState() {
    super.initState();
    _fetchAllCharacters();
  }

  // Fungsi untuk menangani navigasi berdasarkan index Bottom Nav
  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.home,
          (route) => false,
        );
        break;
      case 1:
        // Sudah di halaman Explore
        break;
      case 2:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.collection,
          (route) => false,
        );
        break;
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.profilePage);
        break;
    }
  }

  // Mengambil semua data dari Disney Public API
  Future<void> _fetchAllCharacters() async {
    try {
      final response = await http.get(Uri.parse('https://api.disneyapi.dev/character?pageSize=50'));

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
      debugPrint('Error fetching explore data: $e');
    }
  }

  // Diubah: Mengarahkan ke halaman AddCharPage dengan membawa data karakter
  void _saveToMyVault(Map<String, dynamic> character) {
    Navigator.pushNamed(
      context,
      AppRoutes.addChar, // Pastikan rute ini terdaftar di app_routes.dart
      arguments: character,
    );
  }

  // Helper untuk mendeteksi teks deskripsi dari 4 field
  String _getCategorySubtitle(Map<String, dynamic> character) {
    if (character['films'] != null && (character['films'] as List).isNotEmpty) {
      return (character['films'] as List).join(', ');
    } else if (character['shortFilms'] != null && (character['shortFilms'] as List).isNotEmpty) {
      return (character['shortFilms'] as List).join(', ');
    } else if (character['tvShows'] != null && (character['tvShows'] as List).isNotEmpty) {
      return (character['tvShows'] as List).join(', ');
    } else if (character['videoGames'] != null && (character['videoGames'] as List).isNotEmpty) {
      return (character['videoGames'] as List).join(', ');
    }
    return 'Classic Disney Character';
  }

  // Helper untuk label badge di pojok kiri atas kartu
  String _getCategoryBadge(Map<String, dynamic> character) {
    if (character['films'] != null && (character['films'] as List).isNotEmpty) return 'Films';
    if (character['tvShows'] != null && (character['tvShows'] as List).isNotEmpty) return 'TV Shows';
    if (character['shortFilms'] != null && (character['shortFilms'] as List).isNotEmpty) return 'Short Films';
    if (character['videoGames'] != null && (character['videoGames'] as List).isNotEmpty) return 'Video Games';
    return 'Disney';
  }

  @override
  Widget build(BuildContext context) {
    // Filter gabungan: Search query + Dropdown Kategori
    final filteredCharacters = _characters.where((character) {
      final name = (character['name'] ?? '').toString().toLowerCase();
      final matchesSearch = name.contains(_searchQuery.toLowerCase());

      bool matchesCategory = true;
      if (_selectedCategory == 'Films') {
        matchesCategory = character['films'] != null && (character['films'] as List).isNotEmpty;
      } else if (_selectedCategory == 'Short Films') {
        matchesCategory = character['shortFilms'] != null && (character['shortFilms'] as List).isNotEmpty;
      } else if (_selectedCategory == 'TV Shows') {
        matchesCategory = character['tvShows'] != null && (character['tvShows'] as List).isNotEmpty;
      } else if (_selectedCategory == 'Video Games') {
        matchesCategory = character['videoGames'] != null && (character['videoGames'] as List).isNotEmpty;
      }

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FD),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E1B4B), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Explore Characters',
          style: TextStyle(
            color: Color(0xFF1E1B4B),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          // BARIS ATAS: Dropdown Kategori (Kiri) + Search Bar (Kanan)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Row(
              children: [
                // 1. Dropdown Filter Kategori
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategory,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF1E1B4B), size: 20),
                      style: const TextStyle(
                        color: Color(0xFF1E1B4B),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      items: _categories.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedCategory = newValue;
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // 2. Search Bar di sebelahnya
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF6B4EFF), size: 20),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // GRID KARTU KARAKTER
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF6B4EFF)))
                : filteredCharacters.isEmpty
                    ? const Center(
                        child: Text(
                          'Character not found',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          int crossAxisCount = constraints.maxWidth > 700 ? 4 : 2;
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: 0.68,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                            ),
                            itemCount: filteredCharacters.length,
                            itemBuilder: (context, index) {
                              final character = filteredCharacters[index];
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
                                                // Fallback jika gambar diblokir CORS atau link mati (404/403)
                                                return Container(
                                                  width: 60,
                                                  height: 60,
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
                          );
                        },
                      ),
          ),
        ],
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
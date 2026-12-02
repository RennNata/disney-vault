import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:disney_vault/constant/api_constant.dart';
import 'package:disney_vault/services/auth_service.dart';
import 'package:disney_vault/routes/app_routes.dart';

class CharacterCollectionPage extends StatefulWidget {
  const CharacterCollectionPage({super.key});

  @override
  State<CharacterCollectionPage> createState() => _CharacterCollectionPageState();
}

class _CharacterCollectionPageState extends State<CharacterCollectionPage> {
  int _currentIndex = 2; // Masuk dalam kategori My Collection
  bool _isLoading = true;
  List<dynamic> _characters = [];
  final AuthService _authService = AuthService();
  
  late Map<String, dynamic> args;
  int? franchiseId;
  String franchiseName = 'Collection';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs != null && routeArgs is Map<String, dynamic>) {
      args = routeArgs;
      franchiseId = args['franchise_id'];
      franchiseName = args['franchise_name'] ?? 'Collection';
    }
    _fetchCollectionCharacters();
  }

  // Mengambil data karakter yang sudah disimpan user di franchise ini
  Future<void> _fetchCollectionCharacters() async {
    try {
      final token = await _authService.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstant.baseUrl}/disney-chars'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        // Menangani berbagai format respons Laravel (List langsung, bungkus 'data', atau objek pagination)
        List<dynamic> allChars = [];
        if (decoded is List) {
          allChars = decoded;
        } else if (decoded is Map) {
          if (decoded.containsKey('data') && decoded['data'] is List) {
            allChars = decoded['data'];
          } else {
            allChars = decoded.values.firstWhere((v) => v is List, orElse: () => []) ?? [];
          }
        }
        
        // Filter berdasarkan franchise_id jika ada
        if (franchiseId != null) {
          allChars = allChars.where((char) => char['franchise_id'].toString() == franchiseId.toString()).toList();
        }

        setState(() {
          _characters = allChars;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        debugPrint('error fetch collection: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint('Error fetching character collection: $e');
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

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
        Navigator.pushReplacementNamed(context, AppRoutes.profilePage);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1B4B),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          franchiseName,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6B4EFF)))
          : _characters.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6B4EFF).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.folder_open_rounded, size: 50, color: Color(0xFF6B4EFF)),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No Collection yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E1B4B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Add your favorite character.',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _characters.length,
                  itemBuilder: (context, index) {
                    final char = _characters[index];
                    final name = char['name'] ?? 'Character';
                    final notes = char['notes'] ?? char['origin_film'] ?? '';
                    
                    String imageUrl = char['image_url'] ?? char['image'] ?? '';
                    if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
                      imageUrl = '${ApiConstant.baseUrl.replaceAll('/api', '')}/storage/$imageUrl';
                    }
                    
                    // PERBAIKAN: Membungkus item dengan InkWell agar bisa diklik menuju DetailPage
                    return InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.detail,
                          arguments: char, // Membawa data karakter ke halaman detail
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: imageUrl.isNotEmpty
                                  ? Image.network(
                                      imageUrl,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: 60,
                                          height: 60,
                                          color: Colors.grey[200],
                                          child: const Icon(Icons.person, color: Colors.grey, size: 30),
                                        );
                                      },
                                    )
                                  : Container(width: 60, height: 60, color: Colors.grey[200], child: const Icon(Icons.person)),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E1B4B)),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    notes,
                                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      // Tombol + di pojok kanan bawah yang mengarah ke Explore
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6B4EFF),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.explore);
        },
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
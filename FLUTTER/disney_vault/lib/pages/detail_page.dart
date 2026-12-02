import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:disney_vault/constant/api_constant.dart';
import 'package:disney_vault/services/auth_service.dart';
import 'package:disney_vault/routes/app_routes.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final AuthService _authService = AuthService();

  bool _isChecking = true;
  bool _isSaved = false;
  String? _savedFranchiseName;
  int? _savedCharId;
  Map<String, dynamic>? _savedCharData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Map<String, dynamic> character =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _checkIfCharacterSaved(character['name'] ?? '');
  }

  // Mengecek apakah karakter sudah ada di vault user dan mencari nama franchisenya
  Future<void> _checkIfCharacterSaved(String characterName) async {
    try {
      final token = await _authService.getToken();
      
      // 1. Ambil daftar karakter tersimpan milik user
      final charsResponse = await http.get(
        Uri.parse('${ApiConstant.baseUrl}/disney-chars'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (!mounted) return;

      if (charsResponse.statusCode == 200) {
        final decodedChars = jsonDecode(charsResponse.body);
        List<dynamic> allChars = [];
        if (decodedChars is List) {
          allChars = decodedChars;
        } else if (decodedChars is Map && decodedChars.containsKey('data') && decodedChars['data'] is List) {
          allChars = decodedChars['data'];
        }

        // Cari apakah karakter dengan nama yang sama sudah ada di koleksi
        final matchedChar = allChars.firstWhere(
          (char) => (char['name'] ?? '').toString().toLowerCase() == characterName.toLowerCase(),
          orElse: () => null,
        );

        if (matchedChar != null) {
          final int? franchiseId = matchedChar['franchise_id'];
          _savedCharId = matchedChar['id'];
          _savedCharData = matchedChar;
          
          // 2. Ambil daftar franchise untuk mencocokkan nama franchisenya
          final franchiseResponse = await http.get(
            Uri.parse('${ApiConstant.baseUrl}/franchises'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          );

          if (!mounted) return;

          String franchiseName = 'Vault';
          if (franchiseResponse.statusCode == 200) {
            final decodedFranchises = jsonDecode(franchiseResponse.body);
            List<dynamic> allFranchises = [];
            if (decodedFranchises is List) {
              allFranchises = decodedFranchises;
            } else if (decodedFranchises is Map && decodedFranchises.containsKey('data') && decodedFranchises['data'] is List) {
              allFranchises = decodedFranchises['data'];
            }

            final matchedFranchise = allFranchises.firstWhere(
              (f) => f['id'] == franchiseId,
              orElse: () => null,
            );
            if (matchedFranchise != null) {
              franchiseName = matchedFranchise['name'] ?? 'Vault';
            }
          }

          setState(() {
            _isSaved = true;
            _savedFranchiseName = franchiseName;
            _isChecking = false;
          });
          return;
        }
      }

      setState(() {
        _isSaved = false;
        _isChecking = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaved = false;
        _isChecking = false;
      });
      debugPrint('Error checking saved status: $e');
    }
  }

  void _saveToMyVault(Map<String, dynamic> character) {
    Navigator.pushNamed(
      context,
      AppRoutes.addChar,
      arguments: character,
    );
  }

  // Fungsi untuk mengarahkan ke halaman edit
  void _editCharacter() {
    if (_savedCharData == null) return;
    Navigator.pushNamed(
      context,
      AppRoutes.editCharPage, // Pastikan rute ini sudah terdaftar di AppRoutes
      arguments: _savedCharData,
    );
  }

  // Fungsi untuk menghapus karakter dari vault
  Future<void> _deleteCharacter() async {
    if (_savedCharId == null) return;

    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Karakter'),
        content: const Text('Apakah kamu yakin ingin menghapus karakter ini dari koleksi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final token = await _authService.getToken();
      final response = await http.delete(
        Uri.parse('${ApiConstant.baseUrl}/disney-chars/$_savedCharId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berhasil menghapus karakter dari koleksi')),
        );
        Navigator.pop(context); // Kembali ke halaman sebelumnya
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: ${response.body}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> character =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final imageUrl = character['imageUrl'] ?? character['image'] ?? '';
    final name = character['name'] ?? 'Karakter Disney';
    
    final List films = character['films'] ?? [];
    final List shortFilms = character['shortFilms'] ?? [];
    final List tvShows = character['tvShows'] ?? [];
    final List videoGames = character['videoGames'] ?? [];
    final List parkAttractions = character['parkAttractions'] ?? [];
    final List allies = character['allies'] ?? [];
    final List enemies = character['enemies'] ?? [];

    final String originFilm = character['origin_film'] ?? '';
    final String notes = character['notes'] ?? '';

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
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bagian Header Foto & Background
            Container(
              height: 280,
              decoration: const BoxDecoration(
                color: Color(0xFF1E1B4B),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Center(
                child: Hero(
                  tag: imageUrl,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 90,
                      backgroundColor: Colors.white24,
                      backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                      child: imageUrl.isEmpty
                          ? const Icon(Icons.person, size: 80, color: Colors.white)
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Konten Detail Informasi Karakter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E1B4B),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6B4EFF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _buildSectionCard('Films', films, Icons.movie_rounded),
                  _buildSectionCard('TV Shows', tvShows, Icons.tv_rounded),
                  _buildSectionCard('Short Films', shortFilms, Icons.video_collection_rounded),
                  _buildSectionCard('Video Games', videoGames, Icons.games_rounded),
                  _buildSectionCard('Park Attractions', parkAttractions, Icons.attractions_rounded),
                  _buildSectionCard('Allies', allies, Icons.group_rounded),
                  _buildSectionCard('Enemies', enemies, Icons.security_rounded),

                  if (originFilm.isNotEmpty)
                    _buildSectionCard('Origin Film', [originFilm], Icons.movie_creation_rounded),
                  if (notes.isNotEmpty)
                    _buildSectionCard('Notes', [notes], Icons.note_alt_rounded),

                  const SizedBox(height: 30),

                  // Tombol Utama (Save / Already Saved)
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: _isChecking
                        ? const Center(child: CircularProgressIndicator(color: Color(0xFF6B4EFF)))
                        : ElevatedButton(
                            onPressed: _isSaved ? null : () => _saveToMyVault(character),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isSaved ? Colors.grey.shade300 : const Color(0xFF6B4EFF),
                              disabledBackgroundColor: Colors.grey.shade300,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: _isSaved ? 0 : 4,
                              shadowColor: const Color(0xFF6B4EFF).withOpacity(0.4),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isSaved ? Icons.check_circle_rounded : Icons.bookmark_add_rounded,
                                  color: _isSaved ? Colors.grey.shade600 : Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isSaved
                                      ? "Already saved into '${_savedFranchiseName ?? 'Vault'}'"
                                      : 'Save to your collection',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: _isSaved ? Colors.grey.shade700 : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),

                  // Tombol Edit dan Hapus (Hanya muncul jika karakter sudah disimpan)
                  if (_isSaved) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _editCharacter,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFF6B4EFF)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(Icons.edit_rounded, color: Color(0xFF6B4EFF), size: 18),
                              label: const Text(
                                'Edit',
                                style: TextStyle(
                                  color: Color(0xFF6B4EFF),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _deleteCharacter,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.red.shade300),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: Icon(Icons.delete_rounded, color: Colors.red.shade600, size: 18),
                              label: Text(
                                'Delete',
                                style: TextStyle(
                                  color: Colors.red.shade600,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List items, IconData icon) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1E1B4B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  items.join(', '),
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
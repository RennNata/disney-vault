import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:disney_vault/constant/api_constant.dart';
import 'package:disney_vault/services/auth_service.dart';
import 'package:disney_vault/routes/app_routes.dart';

class AddCharPage extends StatefulWidget {
  const AddCharPage({super.key});

  @override
  State<AddCharPage> createState() => _AddCharPageState();
}

class _AddCharPageState extends State<AddCharPage> {
  final AuthService _authService = AuthService();
  final TextEditingController _notesController = TextEditingController();

  bool _isLoadingFranchises = true;
  bool _isSubmitting = false;
  List<dynamic> _franchises = [];
  int? _selectedFranchiseId;

  Map<String, dynamic>? _characterData;

  @override
  void initState() {
    super.initState();
    _fetchUserFranchises();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Menerima data karakter yang dikirim dari halaman sebelumnya (Home/Explore/Detail)
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is Map<String, dynamic>) {
      _characterData = args;
    }
  }

  // PERBAIKAN: Mengambil daftar franchise milik user menggunakan GET /api/franchises
  Future<void> _fetchUserFranchises() async {
    try {
      final token = await _authService.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstant.baseUrl}/franchises'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> list = decoded['data'] ?? decoded ?? [];
        setState(() {
          _franchises = list;
          if (_franchises.isNotEmpty) {
            _selectedFranchiseId = _franchises[0]['id']; // Set default pilihan pertama
          }
          _isLoadingFranchises = false;
        });
      } else {
        setState(() => _isLoadingFranchises = false);
        debugPrint('Error fetching franchise: ${response.body}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingFranchises = false);
      debugPrint('Error fetching franchises for dropdown: $e');
    }
  }

  // Helper untuk mendeteksi origin film secara otomatis dari data API
  String _getOriginFilm(Map<String, dynamic> char) {
    if (char['films'] != null && (char['films'] as List).isNotEmpty) {
      return (char['films'] as List)[0];
    } else if (char['tvShows'] != null && (char['tvShows'] as List).isNotEmpty) {
      return (char['tvShows'] as List)[0];
    } else if (char['shortFilms'] != null && (char['shortFilms'] as List).isNotEmpty) {
      return (char['shortFilms'] as List)[0];
    } else if (char['videoGames'] != null && (char['videoGames'] as List).isNotEmpty) {
      return (char['videoGames'] as List)[0];
    }
    return 'Classic Disney';
  }

  // Fungsi Submit untuk menyimpan ke database Laravel (tabel disney_chars)
  Future<void> _submitToVault() async {
    if (_characterData == null || _selectedFranchiseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose your collection folder first!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final token = await _authService.getToken();
      final name = _characterData!['name'] ?? 'Unknown';
      final imageUrl = _characterData!['imageUrl'] ?? _characterData!['image'] ?? '';
      final originFilm = _getOriginFilm(_characterData!);
      final notes = _notesController.text.trim();

      final response = await http.post(
        Uri.parse('${ApiConstant.baseUrl}/disney-chars'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
          'image': imageUrl,
          'origin_film': originFilm,
          'notes': notes.isEmpty ? 'Favorite Character from the show' : notes,
          'franchise_id': int.parse(_selectedFranchiseId.toString()), // Pastikan integer
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Cari nama franchise yang dipilih untuk dikirim sebagai argumen judul halaman tujuan
        final selectedFranchiseObj = _franchises.firstWhere(
          (f) => f['id'] == _selectedFranchiseId,
          orElse: () => {'name': 'Collection'},
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Added to your collection!'),
            backgroundColor: Color(0xFF6B4EFF),
          ),
        );

        // Diarahkan ke dalam halaman franchise (Character Collection) untuk melihat data
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.charCollection, // Sesuaikan dengan nama rute di AppRoutes kamu
          arguments: {
            'franchise_id': _selectedFranchiseId,
            'franchise_name': selectedFranchiseObj['name'],
          },
        );
      } else {
        debugPrint('ERROR 422 / Laravel Error: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${response.body}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("There's something wrong: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_characterData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Add to Vault')),
        body: const Center(child: Text("There's no character data.")),
      );
    }

    final name = _characterData!['name'] ?? 'Disney Character';
    final imageUrl = _characterData!['imageUrl'] ?? '';
    final originFilm = _getOriginFilm(_characterData!);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1B4B),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add to My Vault',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview Kartu Otomatis (Name, Image, Origin Film)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: imageUrl.isNotEmpty
                        ? Image.network(imageUrl, width: 75, height: 75, fit: BoxFit.cover,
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
                        : Container(width: 75, height: 75, color: Colors.grey[200], child: const Icon(Icons.person)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // const Text(
                        //   'Character Data (Automatic)',
                        //   style: TextStyle(fontSize: 11, color: Color(0xFF6B4EFF), fontWeight: FontWeight.bold),
                        // ),
                        const SizedBox(height: 4),
                        Text(
                          name,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Origin: $originFilm',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Dropdown Select Franchise (Pilihan Manual)
            const Text(
              'Choose the category',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
                ],
              ),
              child: _isLoadingFranchises
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Center(child: LinearProgressIndicator(color: Color(0xFF6B4EFF))),
                    )
                  : DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _selectedFranchiseId,
                        isExpanded: true,
                        hint: const Text('Choose Category'),
                        items: _franchises.map<DropdownMenuItem<int>>((franchise) {
                          return DropdownMenuItem<int>(
                            value: franchise['id'],
                            child: Text(
                              franchise['name'],
                              style: const TextStyle(color: Color(0xFF1E1B4B), fontWeight: FontWeight.w600),
                            ),
                          );
                        }).toList(),
                        onChanged: (int? value) {
                          setState(() {
                            _selectedFranchiseId = value;
                          });
                        },
                      ),
                    ),
            ),
            const SizedBox(height: 20),

            // Inputan Notes (Manual)
            const Text(
              'Notes',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
                ],
              ),
              child: TextField(
                controller: _notesController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Add some notes...',
                  hintStyle: TextStyle(color: const Color.fromARGB(255, 3, 3, 3), fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 36),

            // Tombol Submit
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitToVault,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B4EFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  shadowColor: const Color(0xFF6B4EFF).withOpacity(0.4),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Add to your fault',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
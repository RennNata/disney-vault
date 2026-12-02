import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:disney_vault/constant/api_constant.dart';
import 'package:disney_vault/services/auth_service.dart';
import 'package:disney_vault/routes/app_routes.dart';

class EditCharPage extends StatefulWidget {
  const EditCharPage({super.key});

  @override
  State<EditCharPage> createState() => _EditCharPageState();
}

class _EditCharPageState extends State<EditCharPage> {
  final AuthService _authService = AuthService();
  final TextEditingController _notesController = TextEditingController();

  bool _isLoadingFranchises = true;
  bool _isSubmitting = false;
  List<dynamic> _franchises = [];
  int? _selectedFranchiseId;

  Map<String, dynamic>? _characterData;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Menerima data karakter yang dikirim dari DetailPage
    if (!_isInitialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        _characterData = args;
        // Mengisi nilai notes dengan data sebelumnya jika ada
        _notesController.text = _characterData!['notes'] ?? '';
        // Mengambil franchise_id yang sebelumnya sudah tersimpan
        if (_characterData!['franchise_id'] != null) {
          _selectedFranchiseId = int.tryParse(_characterData!['franchise_id'].toString());
        }
      }
      _isInitialized = true;
      _fetchUserFranchises();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  // Mengambil daftar franchise milik user menggunakan GET /api/franchises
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
          // Jika _selectedFranchiseId belum ada atau tidak valid, set default ke item pertama
          if (_selectedFranchiseId == null && _franchises.isNotEmpty) {
            _selectedFranchiseId = _franchises[0]['id'];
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

  // Fungsi Update untuk memperbarui data ke database Laravel (PUT /api/disney-chars/{id})
  Future<void> _updateVaultCharacter() async {
    if (_characterData == null || _selectedFranchiseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose your collection folder first!'), backgroundColor: Colors.red),
      );
      return;
    }

    final charId = _characterData!['id'];
    if (charId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Character ID not found!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final token = await _authService.getToken();
      final name = _characterData!['name'] ?? 'Unknown';
      final imageUrl = _characterData!['image_url'] ?? _characterData!['imageUrl'] ?? _characterData!['image'] ?? '';
      final originFilm = _characterData!['origin_film'] ?? 'Classic Disney';
      final notes = _notesController.text.trim();

      // Menggunakan method PUT untuk pembaruan data
      final response = await http.put(
        Uri.parse('${ApiConstant.baseUrl}/disney-chars/$charId'),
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
          'franchise_id': int.parse(_selectedFranchiseId.toString()),
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final selectedFranchiseObj = _franchises.firstWhere(
          (f) => f['id'] == _selectedFranchiseId,
          orElse: () => {'name': 'Collection'},
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Character updated successfully!'),
            backgroundColor: Color(0xFF6B4EFF),
          ),
        );

        // Kembali ke halaman koleksi atau pop dua kali tergantung alur navigasi
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.collection,
          (route) => false,
        );
      } else {
        debugPrint('ERROR 422 / Laravel Error: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: ${response.body}'), backgroundColor: Colors.red),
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
        appBar: AppBar(backgroundColor: const Color(0xFF1E1B4B), title: const Text('Edit Character', style: TextStyle(color: Colors.white))),
        body: const Center(child: Text("There's no character data.")),
      );
    }

    final name = _characterData!['name'] ?? 'Disney Character';
    final imageUrl = _characterData!['image_url'] ?? _characterData!['imageUrl'] ?? _characterData!['image'] ?? '';
    final originFilm = _characterData!['origin_film'] ?? 'Classic Disney';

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
          'Edit Character',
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
                              return Container(
                                width: 75,
                                height: 75,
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

            // Dropdown Select Franchise (Terpilih sesuai data sebelumnya)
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

            // Inputan Notes (Terisi teks sebelumnya)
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
                decoration: const InputDecoration(
                  hintText: 'Add some notes...',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 36),

            // Tombol Submit / Update
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _updateVaultCharacter,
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
                        'Update Character',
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
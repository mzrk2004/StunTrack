import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'register_child_page.dart'; // Import halaman registrasi anak baru
import 'child_profile_page.dart';   // Import halaman profil/riwayat anak

class ListChildrenPage extends StatefulWidget {
  const ListChildrenPage({super.key});

  @override
  State<ListChildrenPage> createState() => _ListChildrenPageState();
}

class _ListChildrenPageState extends State<ListChildrenPage> {
  List<dynamic> _children = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchChildren();
  }

  Future<void> _fetchChildren() async {
    // Sesuaikan IP Laptop
    final url = Uri.parse('http://172.31.15.196:8000/api/children');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _children = data['data'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF0097B2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Data Anak', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _children.isEmpty
          ? const Center(child: Text('Belum ada data anak.'))
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _children.length,
        itemBuilder: (context, index) {
          final child = _children[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              leading: CircleAvatar(
                backgroundColor: primaryColor.withOpacity(0.2),
                child: Icon(
                  child['jenis_kelamin'] == 'Laki-laki' ? Icons.boy : Icons.girl,
                  color: primaryColor,
                ),
              ),
              title: Text(child['nama'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Orang Tua: ${child['nama_orang_tua']}'),
              trailing: const Icon(Icons.history, color: Colors.grey),
              onTap: () {
                // Navigasi ke Halaman Profil Anak (Riwayat)
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChildProfilePage(
                      childId: child['child_id'],
                      childName: child['nama'],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        child: const Icon(Icons.person_add, color: Colors.white),
        onPressed: () async {
          final bool? isSuccess = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegisterChildPage()),
          );
          if (isSuccess == true) _fetchChildren();
        },
      ),
    );
  }
}
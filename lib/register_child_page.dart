import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterChildPage extends StatefulWidget {
  const RegisterChildPage({super.key});

  @override
  State<RegisterChildPage> createState() => _RegisterChildPageState();
}

class _RegisterChildPageState extends State<RegisterChildPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _namaOrtuController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();

  String _jenisKelamin = 'Laki-laki';
  DateTime? _selectedDate;
  bool _isLoading = false;

  // Fungsi untuk memunculkan kalender
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2015), // Batas tahun termuda
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitData() async {
    if (_namaController.text.isEmpty || _selectedDate == null || _namaOrtuController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap isi Nama, Tanggal Lahir, dan Nama Orang Tua!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // UBAH SESUAI IP LAPTOPMU!
    final url = Uri.parse('http://172.31.15.196:8000/api/children/add');

    // Format tanggal ke YYYY-MM-DD untuk MySQL
    String formattedDate = "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama': _namaController.text,
          'tanggal_lahir': formattedDate,
          'jenis_kelamin': _jenisKelamin,
          'nama_orang_tua': _namaOrtuController.text,
          'no_hp_orang_tua': _noHpController.text,
          'alamat': _alamatController.text,
          'created_by_id': 1, // Sementara di-hardcode ke akun Admin Puskesmas (id: 1)
        }),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anak berhasil didaftarkan!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true); // Kembali ke list dan kirim sinyal 'true' (sukses)
      } else {
        throw Exception('Gagal menyimpan ke database');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF0097B2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrasi Anak Baru', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama Lengkap Anak', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),

            // Input Tanggal Lahir (Tap untuk buka kalender)
            InkWell(
              onTap: () => _selectDate(context),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Tanggal Lahir', border: OutlineInputBorder()),
                child: Text(
                  _selectedDate == null
                      ? 'Pilih Tanggal Lahir'
                      : "${_selectedDate!.day}-${_selectedDate!.month}-${_selectedDate!.year}",
                ),
              ),
            ),
            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: _jenisKelamin,
              decoration: const InputDecoration(labelText: 'Jenis Kelamin', border: OutlineInputBorder()),
              items: ['Laki-laki', 'Perempuan']
                  .map((label) => DropdownMenuItem(value: label, child: Text(label)))
                  .toList(),
              onChanged: (value) => setState(() => _jenisKelamin = value!),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: _namaOrtuController,
              decoration: const InputDecoration(labelText: 'Nama Orang Tua', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: _noHpController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'No. HP Orang Tua', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: _alamatController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Alamat Lengkap', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: _isLoading ? null : _submitData,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Simpan Data', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
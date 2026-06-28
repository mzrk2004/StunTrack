import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'notification_service.dart'; // Pastikan file ini ada

class AddChildPage extends StatefulWidget {
  final int childId;
  final String childName;
  const AddChildPage({super.key, required this.childId, required this.childName});

  @override
  State<AddChildPage> createState() => _AddChildPageState();
}

class _AddChildPageState extends State<AddChildPage> {
  final _bbCtrl = TextEditingController();
  final _tbCtrl = TextEditingController();
  final _umurCtrl = TextEditingController();
  String _jk = 'Laki-laki';

  Future<void> _submitData() async {
    final url = Uri.parse('http://172.31.15.196:8000/api/measurements/classify');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'child_id': widget.childId,
        'berat_badan': double.parse(_bbCtrl.text),
        'tinggi_badan': double.parse(_tbCtrl.text),
        'lingkar_perut': 0.0,
        'umur_bulan': int.parse(_umurCtrl.text),
        'jenis_kelamin': _jk,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final status = data['result']['klasifikasi_who'];

      // Trigger Notifikasi jika terdeteksi Stunting
      if (status != 'Normal') {
        NotificationService.showNotification("Peringatan Stunting!", "Anak ${widget.childName} terdeteksi: $status");
      }

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Hasil Analisis'),
          content: Text('Status: $status\nZ-Score: ${data['result']['z_score']}'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ukur: ${widget.childName}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _umurCtrl, decoration: const InputDecoration(labelText: 'Umur (Bulan)')),
            TextField(controller: _bbCtrl, decoration: const InputDecoration(labelText: 'BB (kg)')),
            TextField(controller: _tbCtrl, decoration: const InputDecoration(labelText: 'TB (cm)')),
            DropdownButton(
              value: _jk,
              items: ['Laki-laki', 'Perempuan'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _jk = val!),
            ),
            ElevatedButton(onPressed: _submitData, child: const Text('Klasifikasi AI')),
          ],
        ),
      ),
    );
  }
}
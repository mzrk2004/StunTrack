import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<dynamic> _summary = [];
  int _totalAnak = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    final url = Uri.parse('http://172.31.15.196:8000/api/reports/standard-indonesia');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _summary = data['data'];
          _totalAnak = data['total'] ?? 0;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportPdf() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Laporan Status Gizi Anak", style: pw.TextStyle(fontSize: 25, fontWeight: pw.FontWeight.bold)),
              pw.Text("Total Pemeriksaan: $_totalAnak"),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(context: context, data: <List<String>>[
                <String>['Status Gizi', 'Jumlah'],
                ..._summary.map((item) => [item['status_who'].toString(), item['jumlah'].toString()]),
              ]),
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Standar (e-PPGBM)'), backgroundColor: const Color(0xFF0097B2)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF0097B2).withOpacity(0.1),
            child: Column(
              children: [
                const Text('Total Pemeriksaan', style: TextStyle(fontSize: 16)),
                Text('$_totalAnak', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF0097B2))),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _summary.length,
              itemBuilder: (context, index) {
                final item = _summary[index];
                return Card(
                  child: ListTile(
                    title: Text(item['status_who']),
                    trailing: Text('${item['jumlah']} Anak', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton.icon(
              onPressed: _exportPdf,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Export Laporan (PDF)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
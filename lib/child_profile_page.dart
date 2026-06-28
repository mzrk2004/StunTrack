import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'add_child_page.dart';

class ChildProfilePage extends StatefulWidget {
  final int childId;
  final String childName;
  const ChildProfilePage({super.key, required this.childId, required this.childName});

  @override
  State<ChildProfilePage> createState() => _ChildProfilePageState();
}

class _ChildProfilePageState extends State<ChildProfilePage> {
  List _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final url = Uri.parse('http://172.31.15.196:8000/api/measurements/${widget.childId}');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      setState(() {
        _history = jsonDecode(response.body)['data'];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.childName), backgroundColor: const Color(0xFF0097B2)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
          ? const Center(child: Text('Belum ada data pengukuran.'))
          : ListView.builder(
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final item = _history[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text('Tanggal: ${item['tanggal_pengukuran']}'),
              subtitle: Text('TB: ${item['tinggi_badan']} cm | Z-Score: ${item['zscore']}'),
              trailing: Chip(
                label: Text(item['status_who']),
                backgroundColor: item['status_who'] == 'Normal' ? Colors.green.shade100 : Colors.red.shade100,
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddChildPage(childId: widget.childId, childName: widget.childName)),
          ).then((_) => _fetchHistory()); // Refresh setelah tambah data baru
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ManageUsersPage extends StatefulWidget {
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  List _users = [];
  final String _baseUrl = 'http://172.31.15.196:8000'; // Sesuaikan IP

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    final response = await http.get(Uri.parse('$_baseUrl/api/users'));
    if (response.statusCode == 200) {
      setState(() => _users = jsonDecode(response.body)['data']);
    }
  }

  Future<void> _deleteUser(int id) async {
    await http.delete(Uri.parse('$_baseUrl/api/users/$id'));
    _fetchUsers();
  }

  Future<void> _resetPassword(int id) async {
    await http.put(Uri.parse('$_baseUrl/api/users/reset-password/$id'));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password berhasil direset!')));
  }

  Future<void> _addUser(String nama, String username) async {
    await http.post(
      Uri.parse('$_baseUrl/api/users/add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'nama': nama, 'username': username}),
    );
    _fetchUsers();
  }

  void _showAddUserDialog() {
    final nameCtrl = TextEditingController();
    final userCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Pegawai Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: userCtrl, decoration: const InputDecoration(labelText: 'Username')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              _addUser(nameCtrl.text, userCtrl.text);
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Akun Pegawai'), backgroundColor: const Color(0xFF0097B2)),
      body: ListView.builder(
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Text(user['nama']),
              subtitle: Text('User: ${user['username']}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.lock_reset, color: Colors.blue), onPressed: () => _resetPassword(user['id'])),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteUser(user['id'])),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddUserDialog,
        backgroundColor: const Color(0xFF0097B2),
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }
}
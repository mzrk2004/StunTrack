import 'package:flutter/material.dart';
import 'login_page.dart';
import 'add_child_page.dart';
import 'list_children_page.dart';
import 'dashboard_page.dart';
import 'manage_users_page.dart';

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF0097B2);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: Drawer(
        backgroundColor: primaryColor,
        child: ListView(
          padding: const EdgeInsets.only(top: 50, left: 20),
          children: [

            ListTile(
              title: const Text('Log-out', style: TextStyle(color: Colors.white, fontSize: 20)),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(50),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.cloud, color: Colors.green.shade600, size: 40),
                ),
                const SizedBox(width: 20),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nama Petugas', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Role Petugas (Admin)', style: TextStyle(color: Colors.white, fontSize: 16)),
                    Text('Tempat Dinas', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ],
                )
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              children: [


                _buildMenuButton('Lihat Data Anak', primaryColor, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ListChildrenPage()),
                  );
                }),

                _buildMenuButton('Lihat Laporan (Reports)', primaryColor, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const DashboardPage()),
                  );
                }),


              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMenuButton(String title, Color color, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}
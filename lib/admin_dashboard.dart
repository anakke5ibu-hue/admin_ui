          import 'package:flutter/material.dart';
          import 'login_page.dart';
          import 'user_management.dart';

          class AdminDashboard extends StatefulWidget {
            const AdminDashboard({super.key});

            @override
            State<AdminDashboard> createState() => _AdminDashboardState();
          }

          class _AdminDashboardState extends State<AdminDashboard> {
            int _selectedIndex = 0;
            bool _isExpanded = true;

            final List<Map<String, String>> activityLogs = [
              {"nama": "Ahmad Syawal", "id": "1101210001", "waktu": "2026-03-08 10:20:05", "lokasi": "Gate 1 - GKU"},
              {"nama": "Budi Santoso", "id": "1101210045", "waktu": "2026-03-08 10:22:12", "lokasi": "Gate 3 - FIT"},
              {"nama": "Siti Aminah", "id": "1202220012", "waktu": "2026-03-08 10:25:00", "lokasi": "Gate 1 - GKU"},
              {"nama": "Dedi Cahyadi", "id": "1101210099", "waktu": "2026-03-08 10:28:45", "lokasi": "Gate 2 - TULT"},
            ];

            @override
            Widget build(BuildContext context) {
              return Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    icon: Icon(_isExpanded ? Icons.menu_open : Icons.menu, color: Colors.white),
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                  ),
                  title: const Text("ADMIN PANEL - TELKOM UNIVERSITY GATE", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  backgroundColor: const Color(0xFFC32031),
                  elevation: 0,
                ),
                body: Row(
                  children: [
                    _buildSidebar(),
                    Expanded(child: _buildMainContent()),
                  ],
                ),
              );
            }

            Widget _buildSidebar() {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _isExpanded ? 220 : 60,
                color: Colors.white,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    CircleAvatar(
                      radius: _isExpanded ? 35 : 20,
                      backgroundColor: const Color(0xFFC32031),
                      child: Icon(Icons.admin_panel_settings, color: Colors.white, size: _isExpanded ? 35 : 20),
                    ),
                    if (_isExpanded) ...[
                      const SizedBox(height: 10),
                      const Text("Super Admin", style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                    const Divider(),
                    _sidebarItem(Icons.dashboard, "Dashboard", _selectedIndex == 0, onTap: () {
                      setState(() => _selectedIndex = 0);
                    }),
                    _sidebarItem(Icons.people, "Data Pengguna", _selectedIndex == 1, onTap: () {
                      setState(() => _selectedIndex = 1);
                    }),
                    _sidebarItem(Icons.history, "Riwayat Sistem", false),
                    _sidebarItem(Icons.settings, "Pengaturan", false),
                    const Spacer(),
                    _sidebarItem(Icons.logout, "Keluar", false, onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => const LoginPage()),
                      );
                    }),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }

            Widget _sidebarItem(IconData icon, String title, bool isActive, {VoidCallback? onTap}) {
              return ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: _isExpanded ? 16 : 10),
                leading: Icon(icon, color: isActive ? const Color(0xFFC32031) : Colors.grey),
                title: _isExpanded ? Text(title, style: TextStyle(
                  color: isActive ? const Color(0xFFC32031) : Colors.black87,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal
                )) : null,
                onTap: onTap,
              );
            }

            Widget _buildMainContent() {
              switch (_selectedIndex) {
                case 0:
                  return _buildDashboardHome();
                case 1:
                  return const UserManagementPage();
                default:
                  return const Center(child: Text("Halaman Belum Tersedia"));
              }
            }

            Widget _buildDashboardHome() {
              return Container(
                padding: const EdgeInsets.all(25),
                color: Colors.grey[100],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCards(),
                    const SizedBox(height: 25),
                    const Text("LOG AKTIVITAS TERBARU", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    Expanded(child: _buildLogTable()),
                  ],
                ),
              );
            }

            Widget _buildSummaryCards() {
              return Row(
                children: [
                  _statCard("TOTAL SCAN", "1,240", Colors.blue),
                  _statCard("PENGGUNA", "50,000", Colors.green),
                  _statCard("GATE AKTIF", "18", Colors.orange),
                ],
              );
            }

            Widget _statCard(String title, String value, Color color) {
              return Expanded(
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                        Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
                      ],
                    ),
                  ),
                ),
              );
            }

            Widget _buildLogTable() {
              return Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
                child: ListView.separated(
                  itemCount: activityLogs.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final log = activityLogs[index];
                    return ListTile(
                      leading: const Icon(Icons.directions_bike, color: Color(0xFFC32031)),
                      title: Text("${log['nama']} (${log['id']})", style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Lokasi: ${log['lokasi']}"),
                      trailing: Text(log['waktu']!, style: const TextStyle(color: Colors.grey)),
                    );
                  },
                ),
              );
            }
          }
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  List<FileSystemEntity> userFolders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserFolders();
  }

  Future<void> _loadUserFolders() async {
    setState(() => _isLoading = true);
    try {
      final projectPath = Directory.current.path;
      final path = "$projectPath/user_data"; 
      final userDir = Directory(path);

      if (!await userDir.exists()) {
        await userDir.create(recursive: true);
      }

      setState(() {
        userFolders = userDir.listSync().whereType<Directory>().toList();
        userFolders.sort((a, b) => p.basename(a.path).compareTo(p.basename(b.path)));
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading folders: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _createNewUser() async {
    TextEditingController nameCtrl = TextEditingController();
    TextEditingController idCtrl = TextEditingController();
    List<File> selectedImages = []; 

    // FIX BACKSPACE: Tambahkan FocusNode
    FocusNode nameFocus = FocusNode();

    await showDialog(
      context: context,
      barrierDismissible: false, // Menghindari kehilangan fokus ke background
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Tambah Pengguna Baru"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                focusNode: nameFocus,
                autofocus: true, // Paksa fokus saat muncul
                decoration: const InputDecoration(labelText: "Nama Lengkap", icon: Icon(Icons.person)),
              ),
              TextField(
                controller: idCtrl, 
                decoration: const InputDecoration(labelText: "NIM / NIP", icon: Icon(Icons.badge)),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_a_photo),
                label: Text(selectedImages.isEmpty ? "Upload Foto Wajah" : "${selectedImages.length} Foto Terpilih"),
                onPressed: () async {
                  FilePickerResult? result = await FilePicker.platform.pickFiles(
                    type: FileType.image,
                    allowMultiple: true, 
                  );
                  if (result != null) {
                    setDialogState(() {
                      selectedImages = result.paths.map((path) => File(path!)).toList();
                    });
                    // Kembalikan fokus ke textfield setelah pilih file
                    nameFocus.requestFocus();
                  }
                },
              ),
              if (selectedImages.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text("✅ ${selectedImages.length} file dipilih", 
                    style: const TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC32031)),
              onPressed: () async {
                if (nameCtrl.text.isNotEmpty && idCtrl.text.isNotEmpty && selectedImages.isNotEmpty) {
                  final projectPath = Directory.current.path;
                  final folderName = "${nameCtrl.text}_${idCtrl.text}";
                  final newPath = Directory("$projectPath/user_data/$folderName");

                  await newPath.create(recursive: true);
                  
                  for (var image in selectedImages) {
                    final fileName = p.basename(image.path);
                    await image.copy("${newPath.path}/$fileName");
                  }

                  if (!mounted) return;
                  Navigator.pop(context);
                  _loadUserFolders(); 

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Data $folderName berhasil disimpan")),
                  );
                }
              },
              child: const Text("Simpan", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
    
    // Clean up focus node
    nameFocus.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _statCard("TOTAL PENGGUNA TERDAFTAR", "${userFolders.length}", Colors.green),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("MANAGEMEN DATA PENGGUNA", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: _createNewUser,
                icon: const Icon(Icons.person_add),
                label: const Text("Registrasi Baru"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC32031), 
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : _buildUserListTable(),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500)),
              const SizedBox(height: 5),
              Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserListTable() {
    if (userFolders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 80, color: Colors.grey[300]),
            const Text("Belum ada data di folder user_data", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(10), 
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]
      ),
      child: ListView.separated(
        itemCount: userFolders.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          String folderName = p.basename(userFolders[index].path);
          List<String> parts = folderName.split('_');
          String nama = parts[0];
          String nim = parts.length > 1 ? parts[1] : "-";

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFC32031),
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(nama, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("NIM/NIP $nim"),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () async {
                bool? confirm = await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Konfirmasi Hapus"),
                    content: Text("Hapus data $nama dan fotonya?"),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus", style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true) {
                  await userFolders[index].delete(recursive: true);
                  _loadUserFolders();
                }
              },
            ),
          );
        },
      ),
    );
  }
}
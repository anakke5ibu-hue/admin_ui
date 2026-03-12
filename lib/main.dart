import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'login_page.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Kita pakai builder untuk membungkus seluruh aplikasi dengan listener keyboard
      builder: (context, child) {
        return Focus(
          onKeyEvent: (node, event) {
            // Jika ada tombol Alt yang "nyangkut", kita anggap sudah ditangani (handled)
            // supaya tidak merusak fokus ke TextField (Backspace jadi normal lagi)
            if (event.physicalKey == PhysicalKeyboardKey.altLeft || 
                event.physicalKey == PhysicalKeyboardKey.altRight) {
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: child!,
        );
      },
      debugShowCheckedModeBanner: false,
      title: 'Flutter Login Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC32031)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
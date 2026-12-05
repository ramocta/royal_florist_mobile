import 'package:flutter/material.dart';

import 'profil_style.dart';

class TombolKeluar extends StatelessWidget {
  const TombolKeluar({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: const Text('Keluar'),
        style: OutlinedButton.styleFrom(
          foregroundColor: ProfilStyle.maroon,
          backgroundColor: Colors.white.withValues(alpha: 0.6),
          side: const BorderSide(color: Color(0xFFE9B8C6), width: 1.5),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

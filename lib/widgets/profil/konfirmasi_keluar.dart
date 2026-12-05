import 'package:flutter/material.dart';

import 'profil_style.dart';

class KonfirmasiKeluar {
  static Future<bool> tampil(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(
            color: ProfilStyle.maroon,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text('Anda perlu masuk lagi untuk memakai aplikasi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: ProfilStyle.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Keluar',
              style: TextStyle(
                color: ProfilStyle.maroon,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    return yakin == true;
  }
}

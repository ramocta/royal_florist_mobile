import 'package:flutter/material.dart';

import 'profil_style.dart';

class ProfilError extends StatelessWidget {
  const ProfilError({super.key, required this.pesan, required this.onUlang});

  final String pesan;
  final VoidCallback onUlang;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: ProfilStyle.bayangan,
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, size: 44, color: Colors.red),
          const SizedBox(height: 12),
          const Text(
            'Gagal memuat profil',
            style: TextStyle(
              color: ProfilStyle.maroon,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(color: ProfilStyle.muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onUlang,
            style: FilledButton.styleFrom(
              backgroundColor: ProfilStyle.maroon,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class ProfilLoading extends StatelessWidget {
  const ProfilLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: ProfilStyle.maroon),
    );
  }
}

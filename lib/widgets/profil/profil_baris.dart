import 'package:flutter/material.dart';

import 'profil_style.dart';

class ProfilBaris extends StatelessWidget {
  const ProfilBaris({
    super.key,
    required this.label,
    required this.ikon,
    required this.nilai,
    required this.onTap,
    this.maxLines = 1,
  });

  final String label;
  final IconData ikon;
  final String? nilai;
  final VoidCallback onTap;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final kosong = nilai == null || nilai!.trim().isEmpty;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: ProfilStyle.blush,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(ikon, size: 20, color: ProfilStyle.maroon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: ProfilStyle.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    kosong ? 'Belum diisi' : nilai!,
                    maxLines: maxLines,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: kosong ? ProfilStyle.muted : ProfilStyle.teks,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontStyle: kosong ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: ProfilStyle.rose.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}

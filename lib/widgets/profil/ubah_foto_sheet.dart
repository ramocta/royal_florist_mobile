import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'profil_style.dart';
import 'sheet_dasar.dart';

class UbahFotoSheet extends StatelessWidget {
  const UbahFotoSheet({super.key});

  static Future<ImageSource?> tampil(BuildContext context) {
    return SheetDasar.tampil<ImageSource>(context, const UbahFotoSheet());
  }

  @override
  Widget build(BuildContext context) {
    return SheetDasar(
      judul: 'Ganti Foto Profil',
      child: Column(
        children: [
          _Pilihan(
            judul: 'Pilih dari Galeri',
            keterangan: 'Ambil foto yang sudah ada di HP',
            ikon: Icons.image_rounded,
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          const SizedBox(height: 10),
          _Pilihan(
            judul: 'Buka Kamera',
            keterangan: 'Foto langsung sekarang',
            ikon: Icons.photo_camera_rounded,
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
        ],
      ),
    );
  }
}

class _Pilihan extends StatelessWidget {
  const _Pilihan({
    required this.judul,
    required this.keterangan,
    required this.ikon,
    required this.onTap,
  });

  final String judul;
  final String keterangan;
  final IconData ikon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ProfilStyle.blushMuda,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(ikon, size: 22, color: ProfilStyle.maroon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: const TextStyle(
                        color: ProfilStyle.teks,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      keterangan,
                      style: const TextStyle(
                        color: ProfilStyle.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: ProfilStyle.rose.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

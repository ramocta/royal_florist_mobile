import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'profil_style.dart';

class ProfilAvatar extends StatelessWidget {
  const ProfilAvatar({
    super.key,
    required this.ukuran,
    this.bytes,
    this.url,
    this.onTap,
  });

  final double ukuran;
  final Uint8List? bytes;
  final String? url;
  final VoidCallback? onTap;

  Widget _placeholder() {
    return Container(
      color: ProfilStyle.blush,
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        size: ukuran * 0.5,
        color: ProfilStyle.maroon.withValues(alpha: 0.6),
      ),
    );
  }

  Widget _isi() {
    if (bytes != null) {
      return Image.memory(bytes!, fit: BoxFit.cover);
    }
    if (url != null && url!.startsWith('http')) {
      return Image.network(
        url!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return _placeholder();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = SizedBox(
      width: ukuran,
      height: ukuran,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: ProfilStyle.cincin, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: ProfilStyle.maroon.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipOval(child: _isi()),
            ),
          ),
          if (onTap != null)
            Positioned(
              right: 2,
              bottom: 4,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: ProfilStyle.maroon,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const Icon(
                  Icons.photo_camera_rounded,
                  size: 15,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );

    if (onTap == null) return avatar;

    return Semantics(
      button: true,
      label: 'Ganti foto profil',
      child: GestureDetector(onTap: onTap, child: avatar),
    );
  }
}

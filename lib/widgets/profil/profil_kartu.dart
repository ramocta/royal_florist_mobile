import 'package:flutter/material.dart';

import 'profil_style.dart';

class ProfilKartu extends StatelessWidget {
  const ProfilKartu({
    super.key,
    required this.judul,
    required this.ikon,
    required this.children,
  });

  final String judul;
  final IconData ikon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: ProfilStyle.bayangan,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
              child: Row(
                children: [
                  Icon(ikon, size: 18, color: ProfilStyle.rose),
                  const SizedBox(width: 8),
                  Text(
                    judul.toUpperCase(),
                    style: const TextStyle(
                      color: ProfilStyle.roseDark,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
            ),
            for (int i = 0; i < children.length; i++) ...[
              children[i],
              if (i != children.length - 1)
                const Divider(
                  height: 1,
                  indent: 72,
                  endIndent: 18,
                  color: ProfilStyle.garis,
                ),
            ],
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

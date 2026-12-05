import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/shared/app_colors.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key, required this.currentIndex, this.onTap});

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const routes = [
    '/beranda',
    '/update-stok',
    '/status-order',
    '/ringkasan',
    '/profil',
  ];

  static const _items = [
    _NavItem('Beranda', Icons.home_outlined, Icons.home_rounded),
    _NavItem(
      'Update Stok',
      Icons.inventory_2_outlined,
      Icons.inventory_2_rounded,
    ),
    _NavItem(
      'Status Order',
      Icons.receipt_long_outlined,
      Icons.receipt_long_rounded,
    ),
    _NavItem('Ringkasan', Icons.bar_chart_outlined, Icons.bar_chart_rounded),
    _NavItem('Profil', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  void _pilih(BuildContext context, int i) {
    if (i == currentIndex) return;
    HapticFeedback.selectionClick();
    if (onTap != null) {
      onTap!(i);
    } else {
      Navigator.of(context).pushReplacementNamed(routes[i]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppColors.maroon.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                child: Row(
                  children: [
                    for (int i = 0; i < _items.length; i++)
                      Expanded(
                        child: _Menu(
                          item: _items[i],
                          aktif: i == currentIndex,
                          onTap: () => _pilih(context, i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.item, required this.aktif, required this.onTap});

  final _NavItem item;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: aktif,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: aktif
                  ? AppColors.maroon.withValues(alpha: 0.10)
                  : Colors.transparent,
            ),
            child: AnimatedScale(
              scale: aktif ? 1.08 : 1,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Icon(
                aktif ? item.ikonAktif : item.ikon,
                size: 26,
                color: aktif ? AppColors.maroon : Colors.black54,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.ikon, this.ikonAktif);

  final String label;
  final IconData ikon;
  final IconData ikonAktif;
}
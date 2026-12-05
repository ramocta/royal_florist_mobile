import 'package:flutter/material.dart';

import 'profil_style.dart';
import 'sheet_dasar.dart';

class PilihanSheet<T> extends StatefulWidget {
  const PilihanSheet({
    super.key,
    required this.judul,
    required this.pilihan,
    required this.terpilih,
    required this.label,
  });

  final String judul;
  final List<T> pilihan;
  final T? terpilih;
  final String Function(T) label;

  static Future<U?> tampil<U>(
    BuildContext context, {
    required String judul,
    required List<U> pilihan,
    required U? terpilih,
    required String Function(U) label,
  }) {
    return SheetDasar.tampil<U>(
      context,
      PilihanSheet<U>(
        judul: judul,
        pilihan: pilihan,
        terpilih: terpilih,
        label: label,
      ),
    );
  }

  @override
  State<PilihanSheet<T>> createState() => _PilihanSheetState<T>();
}

class _PilihanSheetState<T> extends State<PilihanSheet<T>> {
  static const _tinggiItem = 54.0;
  late final ScrollController _scroll;

  @override
  void initState() {
    super.initState();
    final idx = widget.pilihan.indexWhere((e) => e == widget.terpilih);
    _scroll = ScrollController(
      initialScrollOffset: idx > 1 ? (idx - 1) * _tinggiItem : 0,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SheetDasar(
      judul: widget.judul,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.45,
        ),
        child: ListView.builder(
          controller: _scroll,
          shrinkWrap: true,
          itemExtent: _tinggiItem,
          itemCount: widget.pilihan.length,
          itemBuilder: (context, i) {
            final item = widget.pilihan[i];
            final aktif = item == widget.terpilih;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Material(
                color: aktif ? ProfilStyle.blush : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.pop<T>(context, item),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.label(item),
                            style: TextStyle(
                              color: aktif
                                  ? ProfilStyle.maroon
                                  : ProfilStyle.teks,
                              fontSize: 14.5,
                              fontWeight:
                                  aktif ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (aktif)
                          const Icon(
                            Icons.check_rounded,
                            size: 20,
                            color: ProfilStyle.maroon,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'profil_style.dart';
import 'sheet_dasar.dart';

class EditTeksSheet extends StatefulWidget {
  const EditTeksSheet({
    super.key,
    required this.judul,
    required this.nilai,
    required this.ikon,
    this.tipe,
    this.maxLines = 1,
    this.validator,
  });

  final String judul;
  final String nilai;
  final IconData ikon;
  final TextInputType? tipe;
  final int maxLines;
  final String? Function(String)? validator;

  static Future<String?> tampil(
    BuildContext context, {
    required String judul,
    required String nilai,
    required IconData ikon,
    TextInputType? tipe,
    int maxLines = 1,
    String? Function(String)? validator,
  }) {
    return SheetDasar.tampil<String>(
      context,
      EditTeksSheet(
        judul: judul,
        nilai: nilai,
        ikon: ikon,
        tipe: tipe,
        maxLines: maxLines,
        validator: validator,
      ),
    );
  }

  @override
  State<EditTeksSheet> createState() => _EditTeksSheetState();
}

class _EditTeksSheetState extends State<EditTeksSheet> {
  late final TextEditingController _c = TextEditingController(
    text: widget.nilai,
  );
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _simpan() {
    final teks = _c.text.trim();
    final pesan = widget.validator?.call(teks);
    if (pesan != null) {
      setState(() => _error = pesan);
      return;
    }
    Navigator.pop(context, teks);
  }

  OutlineInputBorder _garis(Color warna) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: warna, width: 1.4),
    );
  }

  @override
  Widget build(BuildContext context) {
    final satuBaris = widget.maxLines == 1;

    return SheetDasar(
      judul: widget.judul,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _c,
            autofocus: true,
            keyboardType: widget.tipe,
            minLines: 1,
            maxLines: widget.maxLines,
            textInputAction:
                satuBaris ? TextInputAction.done : TextInputAction.newline,
            onSubmitted: satuBaris ? (_) => _simpan() : null,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            cursorColor: ProfilStyle.maroon,
            style: const TextStyle(
              color: ProfilStyle.teks,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              errorText: _error,
              filled: true,
              fillColor: ProfilStyle.blushMuda,
              prefixIcon: Icon(widget.ikon, size: 20, color: ProfilStyle.maroon),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: _garis(Colors.transparent),
              enabledBorder: _garis(Colors.transparent),
              focusedBorder: _garis(ProfilStyle.maroon),
              errorBorder: _garis(Colors.red.shade400),
              focusedErrorBorder: _garis(Colors.red.shade400),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _simpan,
              style: FilledButton.styleFrom(
                backgroundColor: ProfilStyle.maroon,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Simpan'),
            ),
          ),
        ],
      ),
    );
  }
}

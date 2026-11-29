import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// [UI] Pakai palet & style yang sama dengan Detail Pesanan.
import '../../core/shared/app_colors.dart';
import '../../widgets/beranda/beranda_style.dart';
import '../../pages/pesanan/pesanan_berhasil_page.dart';

// [WARNA] Palet pink flat (tanpa gradasi), mengikuti desain referensi.
const Color _bgPink = Color(0xFFFDE3EB); // latar halaman (solid)
const Color _berry = Color(0xFFB3174D); // aksen utama (judul, ikon, border)
const Color _berryTua = Color(0xFF7B1038); // nomor invoice
const Color _tombol = Color(0xFFBF2D59); // tombol Simpan (solid)
const Color _pinkSoft = Color(0xFFFAD3E1); // badge & lingkaran +
const Color _pinkAktif = Color(0xFFFDD8E4); // kartu status terpilih
const Color _putih = Color(0xFFFFFFFF);
const Color _abu = Color(0xFF8F8294); // radio non-aktif & placeholder

// [UI] Helper font, sama dengan _t() di Detail Pesanan.
TextStyle _t(double size, FontWeight w, Color c) =>
    TextStyle(fontFamily: 'Poppins', fontSize: size, fontWeight: w, color: c);

// Data form, dikirim ke onSimpan supaya bisa disambung ke API tim.
class KonfirmasiData {
  final String status;
  final String? namaKurir;
  final String? noHpKurir;
  final String? estimasiTiba;
  final Uint8List? fotoBytes;
  final String? pesan;

  const KonfirmasiData({
    required this.status,
    this.namaKurir,
    this.noHpKurir,
    this.estimasiTiba,
    this.fotoBytes,
    this.pesan,
  });
}

class KonfirmasiPage extends StatefulWidget {
  final String invoice;
  final String nama;
  final String tanggal;
  final String total;
  final dynamic idOrder; // dipakai halaman sukses untuk membuka struk
  final String? statusLabel; // badge kanan atas, null = disembunyikan
  final bool dikirim; // true: opsi ke-3 "Dalam Pengiriman"
  final Future<void> Function(KonfirmasiData data)? onSimpan;

  const KonfirmasiPage({
    super.key,
    this.invoice = 'INV-20261004-001',
    this.nama = 'Siti Maisyaroh',
    this.tanggal = '04 Okt 2026 • 14:32',
    this.total = 'Rp75.000',
    this.idOrder,
    this.statusLabel,
    this.dikirim = true,
    this.onSimpan,
  });

  @override
  State<KonfirmasiPage> createState() => _KonfirmasiPageState();
}

class _KonfirmasiPageState extends State<KonfirmasiPage> {
  List<String> get _statusList => [
        'Dikonfirmasi',
        'Diproses',
        'Dalam Pengiriman', // [PERBAIKAN] selalu "Dalam Pengiriman"
        'Selesai',
        'Dibatalkan',
      ];

  // [PERBAIKAN] pilihan awal sama dengan gambar referensi
  String _selected = 'Dalam Pengiriman';
  final _catatanCtrl = TextEditingController();
  @override
void initState() {
  super.initState();

  final status = widget.statusLabel?.trim();

  if (status != null && _statusList.contains(status)) {
    _selected = status;
  }
}

  final _formKey = GlobalKey<FormState>();
  final _kurirCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _estimasiCtrl = TextEditingController();
  Uint8List? _foto;

  // [PERBAIKAN] tidak lagi bergantung pada widget.dikirim
  bool get _perluKurir => _selected == 'Dalam Pengiriman';

  @override
  void dispose() {
    _catatanCtrl.dispose();
    _kurirCtrl.dispose();
    _hpCtrl.dispose();
    _estimasiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _foto = bytes);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    String? isi(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();

    try {
      await widget.onSimpan?.call(KonfirmasiData(
        status: _selected,
        namaKurir: _perluKurir ? isi(_kurirCtrl) : null,
        noHpKurir: _perluKurir ? isi(_hpCtrl) : null,
        estimasiTiba: _perluKurir ? isi(_estimasiCtrl) : null,
        fotoBytes: _foto,
        pesan: isi(_catatanCtrl),
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
      return;
    }
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PesananBerhasilPage(
          idOrder: widget.idOrder,
          invoice: widget.invoice,
          nama: widget.nama,
          total: widget.total,
          status: _selected,
        ),
      ),
    );
  }

  // ───────────────────────── BUILD ─────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPink,
      body: Container(
        // [WARNA] Latar pink solid, tanpa gradasi.
        color: _bgPink,
        child: SafeArea(
          child: Column(
            children: [
              _appBar(context),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kartuInvoice(),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.only(left: 2),
                            child: _judul('Ubah Status Pesanan'),
                          ),
                          const SizedBox(height: 12),
                          ..._statusList.map(_statusTile),
                          Padding(
                            padding: const EdgeInsets.only(left: 2),
                            child: Text(
                              'Pilihan ke-3: Dikirim -> Dalam Pengiriman, '
                              'Ambil di Toko -> Siap Diambil',
                              style: _t(10, FontWeight.w400,
                                  BerandaStyle.teksRedup),
                            ),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            alignment: Alignment.topCenter,
                            child: _perluKurir
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 20),
                                    child: _kartuKurir(),
                                  )
                                : const SizedBox(width: double.infinity),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.only(left: 2),
                            child: _judul('Foto Buket (opsional)'),
                          ),
                          const SizedBox(height: 12),
                          _uploadFoto(),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.only(left: 2),
                            child: _judul('Pesan untuk Pelanggan (opsional)'),
                          ),
                          const SizedBox(height: 12),
                          _catatanField(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _tombolSimpan(),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Header ─────────────────────────
  // Sama seperti _appBar di Detail Pesanan.
  Widget _appBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          Material(
            color: _putih,
            shape: const CircleBorder(),
            elevation: 3,
            shadowColor: _berry.withValues(alpha: 0.25),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.all(9),
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: _berry),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text('Konfirmasi Pesanan', style: _t(20, FontWeight.w600, _berry)),
        ],
      ),
    );
  }

  // ───────────────────────── Kartu invoice ─────────────────────────
  // Di desain referensi: tanpa kotak putih, hanya garis pemisah di bawah.
  Widget _kartuInvoice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(6, 0, 0, 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: _berry.withValues(alpha: 0.12)),
        ),
      ),
      child: Row(
        children: [
          _ikonKotak(Icons.person_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.invoice,
                    style: _t(14.5, FontWeight.w700, _berryTua)),
                Text(widget.nama,
                    style: _t(12, FontWeight.w600, BerandaStyle.teksGelap)),
                if (widget.tanggal.isNotEmpty)
                  Text(widget.tanggal,
                      style: _t(11, FontWeight.w400, BerandaStyle.teksRedup)),
              ],
            ),
          ),
          if (widget.statusLabel != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: _pinkSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Dikirim',
                  style: _t(11, FontWeight.w700, _berry)),
            ),
          ],
        ],
      ),
    );
  }

  // ───────────────────────── Opsi status ─────────────────────────
  Widget _statusTile(String status) {
    final selected = status == _selected;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _selected = status),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BerandaStyle.kartu(radius: 16).copyWith(
            color: selected ? _pinkAktif : _putih,
            border: Border.all(
              color: selected ? _berry : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 2,
                    color: selected ? _berry : _abu,
                  ),
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: _berry,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Text(status,
                  style: _t(
                      13.5,
                      selected ? FontWeight.w600 : FontWeight.w500,
                      BerandaStyle.teksGelap)),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Kartu info kurir ─────────────────────────
  // Di desain referensi: tanpa kotak pembungkus, input putih langsung
  // di atas latar pink.
  Widget _kartuKurir() {
    return Container(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judul('Info Kurir (muncul saat Dalam Pengiriman)'),
          const SizedBox(height: 14),
          _kurirField('Nama Kurir', _kurirCtrl, wajib: true),
          _kurirField('No. HP Kurir', _hpCtrl,
              wajib: true, tipe: TextInputType.phone),
          _kurirField('Estimasi Tiba', _estimasiCtrl,
              hint: 'Contoh: 12:00 WIB'),
        ],
      ),
    );
  }

  Widget _kurirField(
    String label,
    TextEditingController ctrl, {
    bool wajib = false,
    TextInputType? tipe,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: _t(12, FontWeight.w500, BerandaStyle.teksRedup)),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            keyboardType: tipe,
            cursorColor: _berry,
            style: _t(13, FontWeight.w400, BerandaStyle.teksGelap),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: _t(13, FontWeight.w400, _abu),
              filled: true,
              fillColor: _putih,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _berry),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.red),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.red),
              ),
            ),
            validator: wajib
                ? (v) => (v == null || v.trim().isEmpty)
                    ? '$label wajib diisi'
                    : null
                : null,
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Upload foto ─────────────────────────
  // Di desain referensi: kotak putih dengan garis putus-putus berry.
  Widget _uploadFoto() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: _pilihFoto,
      child: CustomPaint(
        painter: const _DashedBorderPainter(color: _berry),
        child: Container(
          height: 120,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _putih,
            borderRadius: BorderRadius.circular(14),
          ),
          child: _foto != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(_foto!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 120),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 15,
                      backgroundColor: _pinkSoft,
                      child: Icon(Icons.add, color: _berry, size: 20),
                    ),
                    const SizedBox(height: 8),
                    Text('Lampirkan foto buket',
                        style: _t(12, FontWeight.w600, _berry)),
                    const SizedBox(height: 2),
                    Text('Foto tampil di kartu pesanan pelanggan',
                        style: _t(
                            10, FontWeight.w400, BerandaStyle.teksRedup)),
                  ],
                ),
        ),
      ),
    );
  }

  // ───────────────────────── Pesan ─────────────────────────
  Widget _catatanField() {
    return Container(
      decoration: BerandaStyle.kartu().copyWith(color: _putih),
      child: TextField(
        controller: _catatanCtrl,
        maxLines: 5,
        cursorColor: _berry,
        style: _t(13, FontWeight.w400, BerandaStyle.teksGelap),
        decoration: InputDecoration(
          hintText:
              'Contoh: Buketnya sudah rapi, kurir sedang menuju alamat Anda.',
          hintStyle: _t(12.5, FontWeight.w400, _abu),
          contentPadding: const EdgeInsets.all(18),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: _berry),
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Tombol ─────────────────────────
  // Sama seperti _tombol di Detail Pesanan.
  Widget _tombolSimpan() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: _tombol, // solid, tanpa gradasi
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: _berry.withValues(alpha: 0.28),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _simpan,
            child: Center(
              child: Text('Simpan',
                  style: _t(15.5, FontWeight.w600, Colors.white)),
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Util ─────────────────────────
  Widget _judul(String t) => Text(t, style: _t(14.5, FontWeight.w700, _berry));

  // Ikon profil tanpa kotak latar, seperti di desain referensi.
  Widget _ikonKotak(IconData icon, {double ukuran = 40}) {
    return SizedBox(
      width: ukuran,
      height: ukuran,
      child: Icon(icon, color: _berry, size: ukuran * 0.8),
    );
  }
}

// Pelukis garis putus-putus untuk kotak foto
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  const _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(14)));
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color;
}
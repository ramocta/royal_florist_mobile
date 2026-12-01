import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_client.dart';
import '../../core/shared/app_colors.dart';
import '../../models/profil_model.dart';
import '../../providers/profil_provider.dart';
import '../../widgets/beranda/beranda_style.dart';
import '../../widgets/beranda/bunga_dekor.dart';
import '../../widgets/beranda/muncul.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/common/latar_pink.dart';

/// Halaman Profil karyawan Royal Florist.
/// Lokasi: lib/pages/profil/profil_page.dart
///
/// Tampilan disamakan dengan Beranda & Status Order:
/// latar LatarPink, kartu BerandaStyle.kartu, warna rose/maroon yang sama.
class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  // Semua warna diambil dari palet Beranda supaya konsisten.
  static const Color _maroon = AppColors.maroon;
  static const Color _rose = BerandaStyle.rose;
  static const Color _roseSoft = BerandaStyle.roseSoft;
  static const Color _teks = BerandaStyle.teksGelap;
  static const Color _muted = BerandaStyle.teksRedup;

  static const EdgeInsets _pad = EdgeInsets.symmetric(horizontal: 16);

  final ImagePicker _picker = ImagePicker();

  final TextEditingController _nama = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _telepon = TextEditingController();
  final TextEditingController _alamat = TextEditingController();

  final FocusNode _fokusNama = FocusNode();
  final FocusNode _fokusEmail = FocusNode();
  final FocusNode _fokusTelepon = FocusNode();
  final FocusNode _fokusAlamat = FocusNode();

  static const List<String> _opsiGender = ['Laki-laki', 'Perempuan'];
  final List<int> _opsiUmur = List.generate(66, (i) => i + 15); // 15–80

  String? _gender;
  int? _umur;
  XFile? _foto;
  Uint8List? _fotoBytes;
  bool _berubah = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  @override
  void dispose() {
    for (final c in [_nama, _email, _telepon, _alamat]) {
      c.dispose();
    }
    for (final f in [_fokusNama, _fokusEmail, _fokusTelepon, _fokusAlamat]) {
      f.dispose();
    }
    super.dispose();
  }

  // ───────────────────────── DATA ─────────────────────────

  Future<void> _muat() async {
    final provider = context.read<ProfilProvider>();
    await provider.muat();
    if (!mounted) return;
    _isiForm(provider.profil);
  }

  void _isiForm(ProfilModel? p) {
    if (p == null) return;
    setState(() {
      _nama.text = p.nama;
      _email.text = p.email;
      _telepon.text = p.telepon;
      _alamat.text = p.alamat;
      _gender = p.jenisKelamin;
      _umur = _opsiUmur.contains(p.umur) ? p.umur : null;
      _berubah = false;
    });
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();

    if (_nama.text.trim().isEmpty) {
      _snack('Nama lengkap wajib diisi');
      return;
    }

    final provider = context.read<ProfilProvider>();
    final baru = ProfilModel(
      nama: _nama.text.trim(),
      email: _email.text.trim(),
      telepon: _telepon.text.trim(),
      alamat: _alamat.text.trim(),
      jenisKelamin: _gender,
      umur: _umur,
    );

    final ok = await provider.simpan(baru, foto: _foto);
    if (!mounted) return;

    if (ok) {
      _foto = null;
      _fotoBytes = null;
      _isiForm(provider.profil);
      _snack('Profil berhasil diperbarui');
    } else {
      _snack(provider.error ?? 'Gagal menyimpan profil');
    }
  }

  void _snack(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: _maroon,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
  }

  // ───────────────────────── AKSI ─────────────────────────

  void _kembali() {
    Navigator.pushReplacementNamed(context, '/beranda');
  }

  void _tandaiBerubah() {
    if (!_berubah) setState(() => _berubah = true);
  }

  Future<void> _ambilFoto(ImageSource sumber) async {
    try {
      final hasil = await _picker.pickImage(
        source: sumber,
        imageQuality: 80,
        maxWidth: 1024,
      );
      if (hasil == null || !mounted) return;
      final bytes = await hasil.readAsBytes();
      if (!mounted) return;
      setState(() {
        _foto = hasil;
        _fotoBytes = bytes;
        _berubah = true;
      });
    } catch (e) {
      if (!mounted) return;
      _snack('Gagal mengambil foto: $e');
    }
  }

  Future<void> _konfirmasiKeluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(color: _maroon, fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'Anda perlu masuk lagi untuk memakai aplikasi.',
          style: TextStyle(color: _muted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: _muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: _maroon, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (yakin != true || !mounted) return;

    // Hapus token di memori, lalu jalankan alur "tidak terautentikasi"
    // yang dipasang di main.dart (ApiClient.onUnauthorized).
    ApiClient.token = null;
    final callback = ApiClient.onUnauthorized;
    if (callback != null) {
      callback();
    } else {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  void _dialogGantiFoto() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Ganti Foto Profil',
                      style: TextStyle(
                        color: _maroon,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded, color: _maroon),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              _avatar(96, kamera: true),
              const SizedBox(height: 24),
              _tombolFoto(
                label: 'Pilih dari Galeri',
                ikon: Icons.image_rounded,
                terisi: true,
                onTap: () {
                  Navigator.pop(ctx);
                  _ambilFoto(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 12),
              _tombolFoto(
                label: 'Buka Kamera',
                ikon: Icons.photo_camera_rounded,
                terisi: false,
                onTap: () {
                  Navigator.pop(ctx);
                  _ambilFoto(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── BUILD ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProfilProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _kembali();
      },
      child: Scaffold(
        backgroundColor: BerandaStyle.latarBawah,
        bottomNavigationBar: const BottomNavBar(currentIndex: 4),
        body: LatarPink(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(child: _buildIsi(p)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIsi(ProfilProvider p) {
    if (p.loading && p.profil == null) {
      return const Center(child: CircularProgressIndicator(color: _rose));
    }

    if (p.profil == null && p.error != null) {
      return ListView(
        padding: _pad,
        children: [
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BerandaStyle.kartu(radius: 22),
            child: Column(
              children: [
                const Icon(Icons.error_outline, size: 44, color: Colors.red),
                const SizedBox(height: 12),
                const Text(
                  'Gagal memuat profil',
                  style: TextStyle(
                    color: _maroon,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  p.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _muat,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _maroon,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      color: _rose,
      onRefresh: _muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          Muncul(key: const ValueKey('identitas'), child: _buildIdentitas(p)),
          const SizedBox(height: 22),
          Padding(
            padding: _pad,
            child: Muncul(
              key: const ValueKey('akun'),
              urutan: 1,
              child: _kartuAkun(),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: _pad,
            child: Muncul(
              key: const ValueKey('tambahan'),
              urutan: 2,
              child: _kartuTambahan(),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: _pad,
            child: Muncul(
              key: const ValueKey('tombol'),
              urutan: 3,
              child: _berubah
                  ? _tombolUtama(
                      label: 'Simpan Perubahan',
                      ikon: Icons.check_rounded,
                      loading: p.saving,
                      onTap: _simpan,
                    )
                  : _tombolUtama(
                      label: 'Keluar',
                      ikon: Icons.logout_rounded,
                      onTap: _konfirmasiKeluar,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Header sama seperti halaman Status Order:
  /// tombol bulat putih + judul di tengah.
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _rose.withValues(alpha: 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: IconButton(
              tooltip: 'Kembali',
              padding: EdgeInsets.zero,
              onPressed: _kembali,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: _maroon,
              ),
            ),
          ),
          const Expanded(
            child: Column(
              children: [
                Text(
                  'Profil',
                  style: TextStyle(
                    color: _maroon,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Royal Florist',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildIdentitas(ProfilProvider p) {
    final nama = _nama.text.isEmpty ? '-' : _nama.text;

    return Padding(
      padding: _pad,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Color(0xFFFFD9E1)],
          ),
          boxShadow: [
            BoxShadow(
              color: _rose.withValues(alpha: 0.18),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            children: [
              // Hiasan bunga yang sama dengan kartu "Halo" di Beranda,
              // diletakkan di pojok kanan atas dan kiri bawah (setengah keluar).
              const Positioned(
                right: -34,
                top: -22,
                width: 130,
                height: 110,
                child: Opacity(opacity: 0.85, child: BungaDekor()),
              ),
              const Positioned(
                left: -44,
                bottom: -30,
                width: 120,
                height: 100,
                child: Opacity(opacity: 0.55, child: BungaDekor()),
              ),
              // Bintang kecil sebagai pemanis.
              const Positioned(left: 26, top: 24, child: _Bintang(ukuran: 18)),
              const Positioned(left: 62, top: 58, child: _Bintang(ukuran: 10)),
              const Positioned(right: 30, bottom: 30, child: _Bintang(ukuran: 14)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      _avatar(108, kamera: true, bisaDiketuk: true),
                      const SizedBox(height: 14),
                      Text(
                        nama,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _maroon,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Karyawan Royal Florist',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                      if (_email.text.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.mail_rounded,
                                size: 14,
                                color: _rose,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _email.text,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── KARTU ─────────────────────────

  Widget _kartuAkun() {
    return _kartu(
      judul: 'Informasi Akun',
      ikon: Icons.person_rounded,
      children: [
        _fieldTeks(
          label: 'Nama Lengkap',
          ikon: Icons.person_outline_rounded,
          controller: _nama,
          fokus: _fokusNama,
          onChanged: _tandaiBerubah,
        ),
        _fieldTeks(
          label: 'Email',
          ikon: Icons.mail_outline_rounded,
          controller: _email,
          fokus: _fokusEmail,
          tipe: TextInputType.emailAddress,
          onChanged: _tandaiBerubah,
        ),
        _fieldTeks(
          label: 'No. Telepon',
          ikon: Icons.phone_outlined,
          controller: _telepon,
          fokus: _fokusTelepon,
          tipe: TextInputType.phone,
          onChanged: _tandaiBerubah,
        ),
      ],
    );
  }

  Widget _kartuTambahan() {
    return _kartu(
      judul: 'Informasi Tambahan',
      ikon: Icons.description_rounded,
      children: [
        _fieldTeks(
          label: 'Alamat',
          ikon: Icons.location_on_outlined,
          controller: _alamat,
          fokus: _fokusAlamat,
          tipe: TextInputType.multiline,
          maxLines: 3,
          onChanged: _tandaiBerubah,
        ),
        _fieldDropdown<String>(
          label: 'Jenis Kelamin',
          ikon: Icons.wc_rounded,
          nilai: _gender,
          pilihan: _opsiGender,
          tampil: (v) => v,
          onChanged: (v) => setState(() {
            _gender = v;
            _berubah = true;
          }),
        ),
        _fieldDropdown<int>(
          label: 'Umur',
          ikon: Icons.cake_outlined,
          nilai: _umur,
          pilihan: _opsiUmur,
          tampil: (v) => '$v Tahun',
          onChanged: (v) => setState(() {
            _umur = v;
            _berubah = true;
          }),
        ),
      ],
    );
  }

  Widget _kartu({
    required String judul,
    required IconData ikon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BerandaStyle.kartu(radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _rose.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(ikon, size: 20, color: _rose),
              ),
              const SizedBox(width: 10),
              Text(
                judul,
                style: const TextStyle(
                  color: _teks,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                indent: 52,
                color: _rose.withValues(alpha: 0.10),
              ),
          ],
        ],
      ),
    );
  }

  // ───────────────────────── FIELD ─────────────────────────

  /// Baris isian bergaya daftar: ikon di kotak rose, label kecil, nilai,
  /// dipisah garis tipis (tanpa kotak per isian supaya lebih bersih).
  Widget _barisField({
    required String label,
    required IconData ikon,
    required Widget isi,
    Widget? aksi,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _rose.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(ikon, size: 20, color: _rose),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                isi,
              ],
            ),
          ),
          if (aksi != null) aksi,
        ],
      ),
    );
  }

  Widget _fieldTeks({
    required String label,
    required IconData ikon,
    required TextEditingController controller,
    required FocusNode fokus,
    required VoidCallback onChanged,
    TextInputType? tipe,
    int maxLines = 1,
  }) {
    return _barisField(
      label: label,
      ikon: ikon,
      isi: TextField(
        controller: controller,
        focusNode: fokus,
        keyboardType: tipe,
        minLines: 1,
        maxLines: maxLines,
        onChanged: (_) => onChanged(),
        cursorColor: _rose,
        style: const TextStyle(
          color: _teks,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: const InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
        ),
      ),
      aksi: IconButton(
        tooltip: 'Ubah $label',
        onPressed: fokus.requestFocus,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 34, height: 34),
        icon: const Icon(Icons.edit_outlined, size: 18, color: _rose),
      ),
    );
  }

  Widget _fieldDropdown<T>({
    required String label,
    required IconData ikon,
    required T? nilai,
    required List<T> pilihan,
    required String Function(T) tampil,
    required ValueChanged<T> onChanged,
  }) {
    return _barisField(
      label: label,
      ikon: ikon,
      isi: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: nilai,
          isExpanded: true,
          isDense: true,
          borderRadius: BorderRadius.circular(16),
          dropdownColor: Colors.white,
          hint: const Text(
            'Belum diisi',
            style: TextStyle(color: _muted, fontSize: 14),
          ),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _rose),
          style: const TextStyle(
            color: _teks,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          items: [
            for (final item in pilihan)
              DropdownMenuItem<T>(value: item, child: Text(tampil(item))),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  // ───────────────────────── AVATAR & TOMBOL ─────────────────────────

  Widget _fotoPlaceholder(double ukuran) {
    return Container(
      color: const Color(0xFFFFE9EE),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        size: ukuran * 0.55,
        color: _rose.withValues(alpha: 0.7),
      ),
    );
  }

  Widget _isiFoto(double ukuran) {
    if (_fotoBytes != null) {
      return Image.memory(
        _fotoBytes!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
      );
    }

    final url = context.read<ProfilProvider>().profil?.fotoUrl;
    if (url != null && url.startsWith('http')) {
      return Image.network(
        url,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fotoPlaceholder(ukuran),
      );
    }

    return _fotoPlaceholder(ukuran);
  }

  Widget _avatar(double ukuran, {bool kamera = false, bool bisaDiketuk = false}) {
    final isi = SizedBox(
      width: ukuran,
      height: ukuran,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Cincin gradasi rose di luar, putih di dalam.
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_rose, _roseSoft],
              ),
              boxShadow: [
                BoxShadow(
                  color: _rose.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval(child: _isiFoto(ukuran)),
            ),
          ),
          if (kamera)
            Positioned(
              right: 0,
              bottom: 2,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _maroon,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: _maroon.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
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

    if (!bisaDiketuk) return isi;

    return Semantics(
      button: true,
      label: 'Ganti foto profil',
      child: GestureDetector(onTap: _dialogGantiFoto, child: isi),
    );
  }

  Widget _tombolFoto({
    required String label,
    required IconData ikon,
    required bool terisi,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: Material(
        color: terisi ? _rose.withValues(alpha: 0.14) : Colors.white,
        shape: StadiumBorder(
          side: terisi
              ? BorderSide.none
              : BorderSide(color: _rose.withValues(alpha: 0.4), width: 1.5),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(ikon, size: 20, color: _maroon),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: _maroon,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tombolUtama({
    required String label,
    required IconData ikon,
    required VoidCallback onTap,
    bool loading = false,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [_maroon, Color(0xFFA3163A)],
        ),
        boxShadow: [
          BoxShadow(
            color: _maroon.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(27),
          splashColor: Colors.white.withValues(alpha: 0.15),
          onTap: loading ? null : onTap,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(ikon, size: 20, color: Colors.white),
                      const SizedBox(width: 10),
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Bintang empat sudut kecil sebagai hiasan.
class _Bintang extends StatelessWidget {
  final double ukuran;
  const _Bintang({required this.ukuran});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size(ukuran, ukuran),
        painter: _BintangPainter(),
      ),
    );
  }
}

class _BintangPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final k = r * 0.22;

    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
      ..close();

    canvas.drawPath(path, Paint()..color = const Color(0xFFF2A3B8));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
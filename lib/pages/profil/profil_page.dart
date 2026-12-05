import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_client.dart';
import '../../models/profil_model.dart';
import '../../providers/profil_provider.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/profil/profil_widgets.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  static const _opsiGender = ['Laki-laki', 'Perempuan'];
  static final _opsiUmur = List.generate(66, (i) => i + 15);

  final _picker = ImagePicker();

  String _nama = '';
  String _email = '';
  String _telepon = '';
  String _alamat = '';
  String? _gender;
  int? _umur;
  XFile? _foto;
  Uint8List? _fotoBytes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    final provider = context.read<ProfilProvider>();
    await provider.muat();
    if (!mounted) return;
    _isiForm(provider.profil);
  }

  void _isiForm(ProfilModel? p) {
    if (p == null) return;
    setState(() {
      _nama = p.nama;
      _email = p.email;
      _telepon = p.telepon;
      _alamat = p.alamat;
      _gender = p.jenisKelamin;
      _umur = _opsiUmur.contains(p.umur) ? p.umur : null;
    });
  }

  Future<void> _simpan() async {
    final provider = context.read<ProfilProvider>();
    final baru = ProfilModel(
      nama: _nama.trim(),
      email: _email.trim(),
      telepon: _telepon.trim(),
      alamat: _alamat.trim(),
      jenisKelamin: _gender,
      umur: _umur,
    );

    final ok = await provider.simpan(baru, foto: _foto);
    if (!mounted) return;

    _foto = null;
    _fotoBytes = null;
    _isiForm(provider.profil);
    _snack(ok ? 'Profil berhasil diperbarui' : provider.error ?? 'Gagal menyimpan profil');
  }

  Future<void> _ubah(VoidCallback terapkan) async {
    setState(terapkan);
    await _simpan();
  }

  void _snack(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  void _kembali() => Navigator.pushReplacementNamed(context, '/beranda');

  Future<void> _editTeks({
    required String judul,
    required String nilai,
    required IconData ikon,
    required ValueChanged<String> terapkan,
    TextInputType? tipe,
    int maxLines = 1,
    String? Function(String)? validator,
  }) async {
    final hasil = await EditTeksSheet.tampil(
      context,
      judul: judul,
      nilai: nilai,
      ikon: ikon,
      tipe: tipe,
      maxLines: maxLines,
      validator: validator,
    );
    if (hasil == null || hasil == nilai || !mounted) return;
    await _ubah(() => terapkan(hasil));
  }

  Future<void> _pilih<U>({
    required String judul,
    required List<U> pilihan,
    required U? terpilih,
    required String Function(U) label,
    required ValueChanged<U> terapkan,
  }) async {
    final hasil = await PilihanSheet.tampil<U>(
      context,
      judul: judul,
      pilihan: pilihan,
      terpilih: terpilih,
      label: label,
    );
    if (hasil == null || hasil == terpilih || !mounted) return;
    await _ubah(() => terapkan(hasil));
  }

  Future<XFile?> _ambilFoto(ImageSource sumber) async {
    try {
      return await _picker.pickImage(
        source: sumber,
        imageQuality: 80,
        maxWidth: 1024,
      );
    } catch (e) {
      if (mounted) _snack('Gagal mengambil foto: $e');
      return null;
    }
  }

  Future<void> _gantiFoto() async {
    final sumber = await UbahFotoSheet.tampil(context);
    if (sumber == null || !mounted) return;

    final hasil = await _ambilFoto(sumber);
    if (hasil == null || !mounted) return;

    final bytes = await hasil.readAsBytes();
    if (!mounted) return;

    setState(() {
      _foto = hasil;
      _fotoBytes = bytes;
    });
    await _simpan();
  }

  Future<void> _keluar() async {
    if (!await KonfirmasiKeluar.tampil(context) || !mounted) return;

    ApiClient.token = null;
    final callback = ApiClient.onUnauthorized;
    if (callback != null) {
      callback();
    } else {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProfilProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _kembali();
      },
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE1E9), Color(0xFFFFF0F3), Color(0xFFFFF8F9)],
            stops: [0, 0.36, 1],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          bottomNavigationBar: const BottomNavBar(currentIndex: 4),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                ProfilAppBar(onKembali: _kembali),
                SizedBox(
                  height: 3,
                  child: p.saving
                      ? const LinearProgressIndicator(
                          color: ProfilStyle.maroon,
                          backgroundColor: Colors.transparent,
                        )
                      : null,
                ),
                Expanded(child: _isi(p)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _isi(ProfilProvider p) {
    if (p.loading && p.profil == null) {
      return const ProfilLoading();
    }

    if (p.profil == null && p.error != null) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [ProfilError(pesan: p.error!, onUlang: _muat)],
      );
    }

    final bawah = math.max(MediaQuery.paddingOf(context).bottom + 16, 104.0);

    return RefreshIndicator(
      color: ProfilStyle.maroon,
      onRefresh: _muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, 4, 20, bawah),
        children: [
          ProfilMuncul(
            child: ProfilHeader(
              nama: _nama,
              email: _email,
              avatar: ProfilAvatar(
                ukuran: 116,
                bytes: _fotoBytes,
                url: p.profil?.fotoUrl,
                onTap: _gantiFoto,
              ),
            ),
          ),
          const SizedBox(height: 22),
          ProfilMuncul(urutan: 1, child: _kartuAkun()),
          const SizedBox(height: 16),
          ProfilMuncul(urutan: 2, child: _kartuTambahan()),
          const SizedBox(height: 22),
          ProfilMuncul(urutan: 3, child: TombolKeluar(onTap: _keluar)),
        ],
      ),
    );
  }

  Widget _kartuAkun() {
    return ProfilKartu(
      judul: 'Informasi Akun',
      ikon: Icons.person_rounded,
      children: [
        ProfilBaris(
          label: 'Nama Lengkap',
          ikon: Icons.person_outline_rounded,
          nilai: _nama,
          onTap: () => _editTeks(
            judul: 'Nama Lengkap',
            nilai: _nama,
            ikon: Icons.person_outline_rounded,
            validator: (t) => t.isEmpty ? 'Nama lengkap wajib diisi' : null,
            terapkan: (v) => _nama = v,
          ),
        ),
        ProfilBaris(
          label: 'Email',
          ikon: Icons.mail_outline_rounded,
          nilai: _email,
          onTap: () => _editTeks(
            judul: 'Email',
            nilai: _email,
            ikon: Icons.mail_outline_rounded,
            tipe: TextInputType.emailAddress,
            validator: (t) =>
                t.isEmpty || !t.contains('@') ? 'Masukkan email yang valid' : null,
            terapkan: (v) => _email = v,
          ),
        ),
        ProfilBaris(
          label: 'No. Telepon',
          ikon: Icons.phone_outlined,
          nilai: _telepon,
          onTap: () => _editTeks(
            judul: 'No. Telepon',
            nilai: _telepon,
            ikon: Icons.phone_outlined,
            tipe: TextInputType.phone,
            validator: (t) =>
                t.isNotEmpty && !RegExp(r'^[0-9+\-\s()]+$').hasMatch(t)
                    ? 'Nomor telepon tidak valid'
                    : null,
            terapkan: (v) => _telepon = v,
          ),
        ),
      ],
    );
  }

  Widget _kartuTambahan() {
    return ProfilKartu(
      judul: 'Informasi Tambahan',
      ikon: Icons.description_rounded,
      children: [
        ProfilBaris(
          label: 'Alamat',
          ikon: Icons.location_on_outlined,
          nilai: _alamat,
          maxLines: 3,
          onTap: () => _editTeks(
            judul: 'Alamat',
            nilai: _alamat,
            ikon: Icons.location_on_outlined,
            tipe: TextInputType.multiline,
            maxLines: 3,
            terapkan: (v) => _alamat = v,
          ),
        ),
        ProfilBaris(
          label: 'Jenis Kelamin',
          ikon: Icons.wc_rounded,
          nilai: _gender,
          onTap: () => _pilih<String>(
            judul: 'Jenis Kelamin',
            pilihan: _opsiGender,
            terpilih: _gender,
            label: (v) => v,
            terapkan: (v) => _gender = v,
          ),
        ),
        ProfilBaris(
          label: 'Umur',
          ikon: Icons.cake_outlined,
          nilai: _umur == null ? null : '$_umur Tahun',
          onTap: () => _pilih<int>(
            judul: 'Umur',
            pilihan: _opsiUmur,
            terpilih: _umur,
            label: (v) => '$v Tahun',
            terapkan: (v) => _umur = v,
          ),
        ),
      ],
    );
  }
}

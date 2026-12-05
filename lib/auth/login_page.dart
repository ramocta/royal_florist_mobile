import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_provider.dart';

/// Halaman login karyawan Royal Florist (versi ringan).
///
/// Sengaja dibuat sederhana supaya cepat dibuka:
/// - tanpa blur / BackdropFilter dan tanpa bayangan besar,
/// - latar hanya bentuk datar (tanpa gradasi) dan digambar sekali,
/// - gambar logo di-decode dengan ukuran kecil (cacheWidth).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // ---------- warna ----------
  static const Color _latar = Color(0xFFFEF7F9);
  static const Color _marun = Color(0xFF8F1A3C);
  static const Color _tombol = Color(0xFF9D2040);
  static const Color _pinkGaris = Color(0xFFF8CFDA);
  static const Color _pinkIkon = Color(0xFFFBDCE4);
  static const Color _kartu = Color(0xFFFDF0F4);

  // ---------- aset ----------
  static const String _asetLogo = 'assets/login/logo.png';

  final _email = TextEditingController();
  final _password = TextEditingController();
  final _fokusEmail = FocusNode();
  final _fokusPassword = FocusNode();
  bool _sembunyi = true;
  String? _pesanLokal;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _fokusEmail.dispose();
    _fokusPassword.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    FocusScope.of(context).unfocus();

    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _pesanLokal = 'Email dan password wajib diisi');
      return;
    }
    if (_pesanLokal != null) setState(() => _pesanLokal = null);

    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_email.text.trim(), _password.text);
    if (ok && mounted) Navigator.pushReplacementNamed(context, '/beranda');
  }

  // ---------- gaya teks ----------

  TextStyle _poppins(double ukuran, FontWeight berat, Color warna) =>
      TextStyle(
        fontFamily: 'Poppins',
        fontSize: ukuran,
        fontWeight: berat,
        color: warna,
      );

  TextStyle _serif(double ukuran,
          {FontWeight berat = FontWeight.w700,
          FontStyle gaya = FontStyle.normal,
          double jarak = 0}) =>
      TextStyle(
        fontFamily: 'CormorantGaramond',
        fontSize: ukuran,
        fontWeight: berat,
        fontStyle: gaya,
        letterSpacing: jarak,
        color: _marun,
      );

  // ---------- potongan tampilan ----------

  Widget _logo(double s, double dpr) {
    final lebar = 92 * s;
    return Image.asset(
      _asetLogo,
      width: lebar,
      cacheWidth: (lebar * dpr).round(),
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.local_florist_rounded, size: 80 * s, color: _marun),
    );
  }

  Widget _judul(double s) {
    final besar = _serif(48 * s, jarak: 1);
    final kecil = _serif(36 * s, jarak: 1);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(text: 'R', style: besar),
            TextSpan(text: 'OYAL ', style: kecil),
            TextSpan(text: 'F', style: besar),
            TextSpan(text: 'LORIST', style: kecil),
          ],
        ),
      ),
    );
  }

  Widget _garis() => Expanded(child: Container(height: 1.4, color: _marun));

  Widget _garisHias(double s) {
    return SizedBox(
      width: 280 * s,
      child: Row(
        children: [
          _garis(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10 * s),
            child: Icon(Icons.local_florist_rounded, size: 24 * s, color: _marun),
          ),
          _garis(),
        ],
      ),
    );
  }

  Widget _barisInput({
    required double s,
    required IconData ikon,
    required String hint,
    required TextEditingController ctrl,
    required FocusNode fokus,
    required TextInputAction aksi,
    required ValueChanged<String> onSubmit,
    bool sandi = false,
    TextInputType? tipe,
  }) {
    return Row(
      children: [
        Container(
          width: 54 * s,
          height: 54 * s,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: _pinkIkon,
          ),
          child: Icon(ikon, size: 26 * s, color: _marun),
        ),
        SizedBox(width: 12 * s),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: fokus.requestFocus,
            child: Container(
              height: 50 * s,
              padding: EdgeInsets.only(left: 20 * s, right: 12 * s),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25 * s),
                border: Border.all(color: _pinkGaris, width: 1.4),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      focusNode: fokus,
                      obscureText: sandi && _sembunyi,
                      keyboardType: tipe,
                      textInputAction: aksi,
                      onSubmitted: onSubmit,
                      autocorrect: false,
                      enableSuggestions: !sandi,
                      cursorColor: _marun,
                      style: _poppins(
                          14.5 * s, FontWeight.w400, const Color(0xFF2C1820)),
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: _poppins(
                            14.5 * s, FontWeight.w400, const Color(0xFF9A9A9A)),
                        isCollapsed: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 14 * s),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  if (sandi)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _sembunyi = !_sembunyi),
                      child: Padding(
                        padding: EdgeInsets.all(4 * s),
                        child: Icon(
                          _sembunyi
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 24 * s,
                          color: const Color(0xFF666666),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tombolMasuk(double s, bool loading) {
    return Material(
      color: _tombol,
      borderRadius: BorderRadius.circular(28 * s),
      child: InkWell(
        borderRadius: BorderRadius.circular(28 * s),
        onTap: loading ? null : _masuk,
        child: SizedBox(
          height: 56 * s,
          width: double.infinity,
          child: Center(
            child: loading
                ? SizedBox(
                    width: 24 * s,
                    height: 24 * s,
                    child: const CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Masuk',
                          style: _poppins(21 * s, FontWeight.w600, Colors.white)),
                      SizedBox(width: 12 * s),
                      Icon(Icons.arrow_forward_rounded,
                          size: 26 * s, color: Colors.white),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _formKartu(double s, bool loading) {
    return Container(
      padding: EdgeInsets.fromLTRB(20 * s, 28 * s, 20 * s, 26 * s),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(40 * s),
        border: Border.all(color: _pinkGaris, width: 1.4),
      ),
      child: Column(
        children: [
          _barisInput(
            s: s,
            ikon: Icons.person_rounded,
            hint: 'Masukkan Email',
            ctrl: _email,
            fokus: _fokusEmail,
            tipe: TextInputType.emailAddress,
            aksi: TextInputAction.next,
            onSubmit: (_) => _fokusPassword.requestFocus(),
          ),
          SizedBox(height: 18 * s),
          _barisInput(
            s: s,
            ikon: Icons.lock_rounded,
            hint: 'Masukkan Password',
            ctrl: _password,
            fokus: _fokusPassword,
            sandi: true,
            aksi: TextInputAction.done,
            onSubmit: (_) => _masuk(),
          ),
          SizedBox(height: 22 * s),
          _tombolMasuk(s, loading),
        ],
      ),
    );
  }

  Widget _footer(double s) {
    return Column(
      children: [
        Icon(Icons.local_florist_rounded, size: 22 * s, color: _marun),
        SizedBox(height: 4 * s),
        SizedBox(
          width: 320 * s,
          child: Row(
            children: [
              _garis(),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14 * s),
                child: Text(
                  'Royal Florist',
                  style: _serif(22 * s,
                      berat: FontWeight.w600, gaya: FontStyle.italic),
                ),
              ),
              _garis(),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pesanError = _pesanLokal ?? auth.error;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Scaffold(
      backgroundColor: _latar,
      body: Stack(
        children: [
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _LatarPainter()),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final s = (c.maxWidth / 412).clamp(0.8, 1.25).toDouble();
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: c.maxHeight),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 22 * s),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(height: 24 * s),
                              _logo(s, dpr),
                              SizedBox(height: 14 * s),
                              _judul(s),
                              SizedBox(height: 10 * s),
                              _garisHias(s),
                              SizedBox(height: 12 * s),
                              Text(
                                'Selamat Datang di Royal Florist',
                                textAlign: TextAlign.center,
                                style: _serif(26 * s,
                                    berat: FontWeight.w600,
                                    gaya: FontStyle.italic),
                              ),
                              SizedBox(height: 32 * s),
                              _formKartu(s, auth.loading),
                              if (pesanError != null) ...[
                                SizedBox(height: 14 * s),
                                Text(
                                  pesanError,
                                  textAlign: TextAlign.center,
                                  style: _poppins(
                                          12.5 * s, FontWeight.w500, _marun)
                                      .copyWith(height: 1.3),
                                ),
                              ],
                              SizedBox(height: 26 * s),
                              _footer(s),
                              SizedBox(height: 36 * s),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  Latar ringan: dua gelombang datar (kiri atas & kanan bawah) + kelopak
// =====================================================================
class _LatarPainter extends CustomPainter {
  const _LatarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = w / 412;

    final pinkMuda = Paint()..color = const Color(0xFFFCE5EC);
    final pinkTua = Paint()..color = const Color(0xFFFBD3DE);

    // kiri atas: lapisan muda (besar) lalu lapisan tua (kecil)
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w * 0.64, 0)
        ..cubicTo(w * 0.58, h * 0.07, w * 0.32, h * 0.085, w * 0.14, h * 0.135)
        ..cubicTo(w * 0.07, h * 0.155, w * 0.02, h * 0.18, 0, h * 0.205)
        ..close(),
      pinkMuda,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w * 0.46, 0)
        ..cubicTo(w * 0.42, h * 0.055, w * 0.22, h * 0.075, w * 0.09, h * 0.115)
        ..cubicTo(w * 0.04, h * 0.13, w * 0.01, h * 0.15, 0, h * 0.165)
        ..close(),
      pinkTua,
    );

    // kanan bawah: lapisan muda lalu lapisan tua
    canvas.drawPath(
      Path()
        ..moveTo(w, h * 0.855)
        ..cubicTo(w * 0.86, h * 0.915, w * 0.62, h * 0.915, w * 0.44, h * 0.965)
        ..cubicTo(w * 0.38, h * 0.982, w * 0.33, h * 0.994, w * 0.29, h)
        ..lineTo(w, h)
        ..close(),
      pinkMuda,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, h * 0.925)
        ..cubicTo(w * 0.82, h * 0.945, w * 0.62, h * 0.955, w * 0.5, h)
        ..lineTo(w, h)
        ..close(),
      pinkTua,
    );

    // kelopak
    final kelopak = Paint()..color = const Color(0xFFF9BFD0);
    _kelopak(canvas, Offset(w * 0.85, h * 0.136), 0.6, 17 * s, kelopak);
    _kelopak(canvas, Offset(w * 0.105, h * 0.224), -0.7, 16 * s, kelopak);
    _kelopak(canvas, Offset(w * 0.137, h * 0.894), 0.5, 18 * s, kelopak);
  }

  void _kelopak(
      Canvas canvas, Offset pusat, double sudut, double r, Paint cat) {
    canvas.save();
    canvas.translate(pusat.dx, pusat.dy);
    canvas.rotate(sudut);
    canvas.drawPath(
      Path()
        ..moveTo(0, -r)
        ..cubicTo(r * 0.95, -r * 0.55, r * 0.75, r * 0.75, 0, r)
        ..cubicTo(-r * 0.75, r * 0.75, -r * 0.95, -r * 0.55, 0, -r)
        ..close(),
      cat,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
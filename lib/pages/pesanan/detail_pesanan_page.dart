// Figma: Detail pesanan
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../../core/shared/app_colors.dart';
import '../../widgets/beranda/beranda_style.dart';
import '../../widgets/common/latar_pink.dart';
import '../../features/KonfirmasiPage/konfirmasi_page.dart';
import '../../services/pesanan_service.dart';

// =====================================================================
// Model satu baris produk
// =====================================================================
class DetailProdukItem {
  final String nama;
  final int qty;
  final String satuan;
  final int harga;
  final int? idProduk;
  final String? foto;

  const DetailProdukItem(
    this.nama,
    this.qty,
    this.satuan,
    this.harga, {
    this.idProduk,
    this.foto,
  });

  int get subtotal => qty * harga;
}

// =====================================================================
// Halaman yang dipakai dari Status Order.
// Menerima satu pesanan (Map dari API /orders), langsung menampilkannya,
// lalu mencoba memuat detail lengkap (produk, alamat, catatan) dari server.
// =====================================================================
class DetailPesananPage extends StatefulWidget {
  final Map<String, dynamic> order;

  const DetailPesananPage({super.key, required this.order});

  @override
  State<DetailPesananPage> createState() => _DetailPesananPageState();
}

class _DetailPesananPageState extends State<DetailPesananPage> {
  late Map<String, dynamic> _data;
  bool _memuat = false;

  @override
  void initState() {
    super.initState();
    _data = Map<String, dynamic>.from(widget.order);
    _muatDetail();
  }

  dynamic get _idOrder =>
      _data['id_order'] ?? _data['id'] ?? _data['id_pesanan'] ?? _data['order_id'];

  /// Mencoba GET /orders/{id}. Kalau gagal / endpoint belum ada,
  /// halaman tetap memakai data dari daftar.
  Future<void> _muatDetail() async {
    final id = _idOrder;
    if (id == null) return;

    setState(() => _memuat = true);
    try {
      dynamic res = await ApiClient.get('/orders/$id');
      if (res is Map && res['data'] is Map) res = res['data'];
      if (res is Map && mounted) {
        // UBAH 1: nilai null dari server tidak boleh menimpa data yang ada,
        // dan status dari server dicatat di Debug Console.
        debugPrint('STATUS DARI SERVER: ${res['status_pesanan']}');
        final baru = Map<String, dynamic>.from(res)
          ..removeWhere((k, v) => v == null);
        setState(() => _data = {..._data, ...baru});
      }
    } catch (e) {
      // UBAH 1: error dicatat (tidak ditelan diam-diam lagi)
      debugPrint('Gagal memuat detail: $e');
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  // ---------- Pembaca field yang toleran terhadap beda nama kolom ----------
  String _teks(List<String> kunci, {String bawaan = '-'}) {
    for (final k in kunci) {
      final v = _data[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return bawaan;
  }

  int? _angkaOrNull(Map m, List<String> kunci) {
    for (final k in kunci) {
      final n = num.tryParse(m[k]?.toString() ?? '');
      if (n != null) return n.toInt();
    }
    return null;
  }

  String _label(String raw) {
    switch (raw.toLowerCase()) {
      case 'menunggu_pembayaran':
        return 'Menunggu Pembayaran';
      case 'menunggu_dikonfirmasi':
      case 'menunggu_konfirmasi':
        return 'Menunggu Konfirmasi';
      // Status "Dikonfirmasi" sudah dihapus. Data lama dipetakan ke Diproses.
      case 'dikonfirmasi':
      case 'diproses':
        return 'Diproses';
      case 'dalam_pengiriman':
        return 'Dalam Pengiriman';
      case 'siap_diambil':
        return 'Siap Diambil';
      case 'selesai':
        return 'Selesai';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return raw;
    }
  }

  String _tanggal() {
    final raw = _teks(['dibuat_pada', 'tanggal'], bawaan: '');
    if (raw.isEmpty) return '';
    final d = DateTime.tryParse(raw);
    if (d == null) return raw;
    final l = d.toLocal();
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(l.day)}/${dua(l.month)}/${l.year}';
  }

  List<DetailProdukItem> _daftarProduk() {
    dynamic list;
    for (final k in ['items', 'detail_pesanan', 'detail', 'produk', 'order_items']) {
      if (_data[k] is List) {
        list = _data[k];
        break;
      }
    }
    if (list is! List) return const [];

    return list.whereType<Map>().map((m) {
      debugPrint('DATA PRODUK MOBILE: $m');
      final nama =
          (m['nama_produk'] ?? m['nama'] ?? m['produk']?['nama'] ?? '-')
              .toString();
      final qty = _angkaOrNull(m, ['jumlah', 'qty', 'kuantitas']) ?? 0;
      final harga =
          _angkaOrNull(m, ['harga', 'harga_satuan', 'harga_produk']) ?? 0;
      final satuan = (m['satuan'] ?? '').toString();
      final idProduk = _angkaOrNull(m, ['id_product', 'id_produk', 'id']);
      final foto = m['foto_produk']?.toString();

      return DetailProdukItem(
        nama,
        qty,
        satuan,
        harga,
        idProduk: idProduk,
        foto: foto,
      );
    }).toList();
  }

  // ---------- Untuk halaman Konfirmasi ----------
  String _rp(int v) {
    final s = v.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+$)'),
          (m) => '${m[1]}.',
        );
    return 'Rp$s';
  }

  String _tanggalJam() {
    final raw = _teks(['dibuat_pada', 'tanggal'], bawaan: '');
    final d = DateTime.tryParse(raw);
    if (d == null) return raw;
    final l = d.toLocal();
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(l.day)} ${bulan[l.month - 1]} ${l.year} • ${dua(l.hour)}:${dua(l.minute)}';
  }

  /// Backend: kolom jenis_pengambilan bernilai 'dikirim' atau 'ambil_di_toko'.
  bool _dikirim() {
    final metode = _teks(
      ['jenis_pengambilan', 'metode_pengiriman', 'metode'],
      bawaan: '',
    ).toLowerCase();
    if (metode.isNotEmpty) {
      return metode.contains('kirim') ||
          metode.contains('antar') ||
          metode.contains('delivery');
    }
    return false; // data jenis_pengambilan belum ada: anggap ambil di toko
  }

  /// Membuka halaman konfirmasi, lalu memuat ulang detail setelah kembali
  /// supaya status terbaru langsung terlihat.
  Future<void> _bukaKonfirmasi() async {
    final produk = _daftarProduk();
    final total = _angkaOrNull(_data, ['total_harga', 'total']) ??
        produk.fold<int>(0, (s, e) => s + e.subtotal);
    final statusRaw = _teks(['status_pesanan', 'status'], bawaan: '');

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KonfirmasiPage(
          idOrder: _idOrder,
          invoice: _teks(['no_invoice', 'invoice']),
          nama: _teks(['nama_pelanggan', 'nama']),
          tanggal: _tanggalJam(),
          total: _rp(total),
          statusLabel: statusRaw.isEmpty ? null : _label(statusRaw),
          dikirim: _dikirim(),
          // UBAH 2: begitu server berhasil menyimpan, status di layar ini
          // langsung diganti (tidak menunggu kembali dari halaman Struk).
          onSimpan: (data) => PesananService()
              .konfirmasiPesanan(
                id: _idOrder,
                status: data.status.toLowerCase().replaceAll(' ', '_'),
                namaKurir: data.namaKurir,
                noHpKurir: data.noHpKurir,
                estimasiTiba: data.estimasiTiba,
                catatan: data.pesan,
              )
              .then((hasil) {
            if (mounted) {
              setState(() => _data['status_pesanan'] =
                  data.status.toLowerCase().replaceAll(' ', '_'));
            }
            return hasil;
          }),
        ),
      ),
    );
    if (!mounted) return;
    await _muatDetail();
  }

  String _metodeBayar() {
    final raw = _teks(['metode_pembayaran'], bawaan: '').toLowerCase();
    switch (raw) {
      case '':
        return '';
      case 'qris':
        return 'QRIS';
      case 'bayar_di_toko':
        return 'Bayar di toko';
      default:
        return raw.replaceAll('_', ' ');
    }
  }

  String _statusBayar() {
    final raw = _teks(['status_pembayaran'], bawaan: '').toLowerCase();
    switch (raw) {
      case '':
        return '';
      case 'lunas':
        return 'Lunas';
      case 'proses':
        return 'Menunggu verifikasi';
      default:
        return raw.replaceAll('_', ' ');
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusRaw = _teks(['status_pesanan', 'status'], bawaan: '');

    // UBAH 3: ongkir dibaca dari data (kolom biaya kurir kalau ada),
    // kalau tidak ada dihitung dari selisih total dan subtotal produk.
    // Tidak lagi Rp20.000 tetap.
    final produk = _daftarProduk();
    final subtotal = produk.fold<int>(0, (s, e) => s + e.subtotal);
    final totalServer = _angkaOrNull(_data, ['total_harga', 'total']);
    final ongkirKolom = _angkaOrNull(
        _data, ['biaya_kurir', 'ongkir', 'ongkos_kirim', 'biaya_pengiriman']);
    int ongkir = 0;
    if (ongkirKolom != null) {
      ongkir = ongkirKolom;
    } else if (totalServer != null && produk.isNotEmpty) {
      final selisih = totalServer - subtotal;
      ongkir = selisih > 0 ? selisih : 0;
    }

    return DetailPesananView(
      invoice: _teks(['no_invoice', 'invoice']),
      status: statusRaw.isEmpty ? '-' : _label(statusRaw),
      tanggal: _tanggal(),
      nama: _teks(['nama_pelanggan', 'nama']),
      telepon: _teks(['no_hp', 'no_telepon', 'telepon', 'phone']),
      alamat: _teks(['alamat_pengiriman', 'alamat']),
      catatan: _teks(['catatan_pelanggan', 'catatan']),
      produk: produk,
      ongkir: ongkir,
      totalServer: totalServer,
      dikirim: _dikirim(),
      metodeBayar: _metodeBayar(),
      statusBayar: _statusBayar(),
      memuat: _memuat,
      onKonfirmasi: _bukaKonfirmasi,
    );
  }
}

// =====================================================================
// Tampilan (murni UI). Data dikirim lewat parameter.
// =====================================================================
class DetailPesananView extends StatelessWidget {
  final String invoice;
  final String status;
  final String tanggal;
  final String nama;
  final String telepon;
  final String alamat;
  final String catatan;
  final List<DetailProdukItem> produk;
  final int ongkir;

  /// true = dikirim kurir, false = ambil di toko.
  final bool dikirim;
  final String metodeBayar;
  final String statusBayar;

  /// Total dari server (kolom total_harga). Dipakai kalau ada.
  final int? totalServer;
  final bool memuat;
  final VoidCallback? onKonfirmasi;

  const DetailPesananView({
    super.key,
    required this.invoice,
    required this.status,
    required this.nama,
    required this.telepon,
    required this.alamat,
    required this.catatan,
    required this.produk,
    required this.ongkir,
    this.tanggal = '',
    this.dikirim = false,
    this.metodeBayar = '',
    this.statusBayar = '',
    this.totalServer,
    this.memuat = false,
    this.onKonfirmasi,
  });

  static const _gradPink = LinearGradient(
    colors: [Color(0xFFD9446F), Color(0xFFB02A52)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static String _rp(int v) {
    final s = v.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+$)'),
          (m) => '${m[1]}.',
        );
    return 'Rp$s';
  }

  static TextStyle _t(double size, FontWeight w, Color c) =>
      TextStyle(fontFamily: 'Poppins', fontSize: size, fontWeight: w, color: c);

  int get _subtotal => produk.fold<int>(0, (sum, e) => sum + e.subtotal);
  int get _total => totalServer ?? (_subtotal + ongkir);

  bool get _bisaUbahStatus =>
      status != 'Selesai' && status != 'Dibatalkan' && status != '-';

  /// Tulisan tombol menyesuaikan tahap berikutnya.
  String get _labelTombol {
    switch (status) {
      case 'Menunggu Konfirmasi':
      case 'Menunggu Pembayaran':
        return 'Konfirmasi Pesanan';
      case 'Diproses':
        return dikirim ? 'Kirim Pesanan' : 'Tandai Siap Diambil';
      case 'Dalam Pengiriman':
      case 'Siap Diambil':
        return 'Selesaikan Pesanan';
      default:
        return 'Ubah Status Pesanan';
    }
  }

  /// Langkah progres sesuai jenis pesanan.
  List<String> get _langkah => [
        'Diproses',
        dikirim ? 'Dikirim' : 'Siap Diambil',
        'Selesai',
      ];

  /// Indeks langkah terakhir yang sudah tercapai (-1 = belum ada).
  int get _tercapai {
    switch (status) {
      case 'Diproses':
        return 0;
      case 'Dalam Pengiriman':
      case 'Siap Diambil':
        return 1;
      case 'Selesai':
        return 2;
      default:
        return -1;
    }
  }

  (Color, Color) get _warnaStatus {
    switch (status) {
      case 'Menunggu Pembayaran':
        return (const Color(0xFFFFF1D6), const Color(0xFFB7791F));
      case 'Menunggu Konfirmasi':
        return (const Color(0xFFFCE4EA), const Color(0xFFD9446F));
      case 'Diproses':
        return (const Color(0xFFFDE8D8), const Color(0xFFC2410C));
      case 'Dalam Pengiriman':
        return (const Color(0xFFE3EEFF), const Color(0xFF2F6FD1));
      case 'Siap Diambil':
        return (const Color(0xFFE2F5EA), const Color(0xFF2E8B57));
      case 'Selesai':
        return (const Color(0xFFDFF4E6), const Color(0xFF237A4B));
      case 'Dibatalkan':
        return (const Color(0xFFEDEDED), const Color(0xFF777777));
      default:
        return (BerandaStyle.latarAtas, BerandaStyle.rose);
    }
  }

  Future<void> _chatWa() async {
    var n = telepon.replaceAll(RegExp(r'[^0-9]'), '');
    if (n.length < 8) return;
    if (n.startsWith('0')) n = '62${n.substring(1)}';
    await launchUrl(Uri.parse('https://wa.me/$n'),
        mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BerandaStyle.latarAtas,
      body: LatarPink(
        child: SafeArea(
          child: Column(
            children: [
              _appBar(context),
              if (memuat)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: BerandaStyle.rose,
                  backgroundColor: Colors.transparent,
                )
              else
                const SizedBox(height: 2),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Column(
                    children: [
                      _kartuInvoice(),
                      const SizedBox(height: 14),
                      _kartuProgres(),
                      const SizedBox(height: 14),
                      _kartuPelanggan(),
                      const SizedBox(height: 14),
                      _kartuProduk(),
                      if (catatan != '-' && catatan.trim().isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _kartuCatatan(),
                      ],
                      const SizedBox(height: 14),
                      _kartuTotal(),
                    ],
                  ),
                ),
              ),
              if (_bisaUbahStatus) _tombol(context),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- App bar ----------
  Widget _appBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            elevation: 3,
            shadowColor: BerandaStyle.rose.withValues(alpha: 0.25),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.all(9),
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: AppColors.maroon),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text('Detail Pesanan',
              style: _t(20, FontWeight.w600, AppColors.maroon)),
        ],
      ),
    );
  }

  // ---------- Kartu invoice: status, jenis pengambilan, pembayaran ----------
  Widget _kartuInvoice() {
    final (bg, fg) = _warnaStatus;
    final bayar = metodeBayar.isEmpty
        ? ''
        : (statusBayar.isEmpty ? metodeBayar : '$metodeBayar • $statusBayar');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BerandaStyle.kartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ikonKotak(Icons.receipt_long_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(invoice,
                        style: _t(14.5, FontWeight.w700,
                            BerandaStyle.teksGelap)),
                    if (tanggal.isNotEmpty)
                      Text('Dipesan $tanggal',
                          style: _t(11, FontWeight.w400,
                              BerandaStyle.teksRedup)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(status, style: _t(10.5, FontWeight.w600, fg)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(
                dikirim ? Icons.local_shipping_rounded : Icons.storefront_rounded,
                dikirim ? 'Dikirim kurir' : 'Ambil di toko',
              ),
              if (bayar.isNotEmpty) _chip(Icons.payments_outlined, bayar),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String teks) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pinkLight.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.maroon),
          const SizedBox(width: 6),
          Text(teks, style: _t(10.5, FontWeight.w600, AppColors.maroon)),
        ],
      ),
    );
  }

  // ---------- Kartu progres pengerjaan ----------
  Widget _kartuProgres() {
    if (status == 'Dibatalkan') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BerandaStyle.kartu(),
        child: Row(
          children: [
            const Icon(Icons.cancel_rounded, color: Color(0xFF777777)),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Pesanan ini telah dibatalkan.',
                  style: _t(12.5, FontWeight.w500, BerandaStyle.teksRedup)),
            ),
          ],
        ),
      );
    }

    final langkah = _langkah;
    final capai = _tercapai;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
      decoration: BerandaStyle.kartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: _judul('Progres Pengerjaan'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (int i = 0; i < langkah.length; i++)
                Expanded(child: _langkahKolom(i, langkah[i], capai)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _langkahKolom(int i, String label, int capai) {
    final tercapai = i <= capai;
    final berikut = i == capai + 1;
    final garisKiri = i != 0;
    final garisKanan = i != _langkah.length - 1;
    const aktif = AppColors.maroon;
    final pudar = BerandaStyle.rose.withValues(alpha: 0.18);

    Widget lingkaran;
    if (tercapai) {
      lingkaran = Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [AppColors.maroon, AppColors.crimson]),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
      );
    } else if (berikut) {
      lingkaran = Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: BerandaStyle.rose, width: 2),
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
                color: BerandaStyle.rose, shape: BoxShape.circle),
          ),
        ),
      );
    } else {
      lingkaran = Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(color: pudar, shape: BoxShape.circle),
        child: Center(
          child: Text('${i + 1}',
              style: _t(11, FontWeight.w600, BerandaStyle.teksRedup)),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 2,
                color: !garisKiri
                    ? Colors.transparent
                    : (i <= capai ? aktif : pudar),
              ),
            ),
            lingkaran,
            Expanded(
              child: Container(
                height: 2,
                color: !garisKanan
                    ? Colors.transparent
                    : (i + 1 <= capai ? aktif : pudar),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: _t(
            10,
            tercapai || berikut ? FontWeight.w600 : FontWeight.w400,
            tercapai ? AppColors.maroon : BerandaStyle.teksRedup,
          ),
        ),
        if (berikut)
          Text('Berikutnya',
              style: _t(8.5, FontWeight.w500, BerandaStyle.rose)),
      ],
    );
  }

  // ---------- Kartu pelanggan ----------
  Widget _kartuPelanggan() {
    final bisaChat = telepon.replaceAll(RegExp(r'[^0-9]'), '').length >= 8;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BerandaStyle.kartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judul('Informasi Pelanggan'),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ikonKotak(Icons.person_rounded, ukuran: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nama,
                        style: _t(13.5, FontWeight.w600,
                            BerandaStyle.teksGelap)),
                    Text(telepon,
                        style: _t(12, FontWeight.w400,
                            BerandaStyle.teksRedup)),
                  ],
                ),
              ),
              if (bisaChat)
                Material(
                  color: const Color(0xFFE2F5EA),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _chatWa,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.chat_rounded,
                              size: 14, color: Color(0xFF2E8B57)),
                          const SizedBox(width: 6),
                          Text('Chat',
                              style: _t(11, FontWeight.w600,
                                  const Color(0xFF2E8B57))),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ikonKotak(
                  dikirim
                      ? Icons.location_on_rounded
                      : Icons.storefront_rounded,
                  ukuran: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dikirim ? 'Alamat pengiriman' : 'Pengambilan',
                        style: _t(13.5, FontWeight.w600,
                            BerandaStyle.teksGelap)),
                    Text(alamat,
                        style: _t(12, FontWeight.w400,
                            BerandaStyle.teksRedup)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Kartu produk (daftar item) ----------
  Widget _kartuProduk() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BerandaStyle.kartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _judul('Detail Produk'),
              if (produk.isNotEmpty)
                Text('${produk.length} item',
                    style: _t(11, FontWeight.w500, BerandaStyle.teksRedup)),
            ],
          ),
          const SizedBox(height: 8),
          if (produk.isEmpty)
            _kosongProduk()
          else
            for (int i = 0; i < produk.length; i++) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: (produk[i].idProduk != null &&
                                produk[i].foto != null &&
                                produk[i].foto!.isNotEmpty)
                            ? Image.network(
                                ApiConfig.fotoUrl(
                                  produk[i].idProduk!,
                                  produk[i].foto,
                                )!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return _ikonKotak(
                                    Icons.local_florist_rounded,
                                    ukuran: 44,
                                  );
                                },
                              )
                            : _ikonKotak(
                                Icons.local_florist_rounded,
                                ukuran: 44,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(produk[i].nama,
                              style: _t(13, FontWeight.w600,
                                  BerandaStyle.teksGelap)),
                          const SizedBox(height: 2),
                          Text(
                            '${produk[i].qty} ${produk[i].satuan}'.trim() +
                                '  ×  ${_rp(produk[i].harga)}',
                            style: _t(11.5, FontWeight.w400,
                                BerandaStyle.teksRedup),
                          ),
                        ],
                      ),
                    ),
                    Text(_rp(produk[i].subtotal),
                        style: _t(13, FontWeight.w700, AppColors.maroon)),
                  ],
                ),
              ),
              if (i != produk.length - 1)
                Divider(
                    height: 1,
                    color: BerandaStyle.rose.withValues(alpha: 0.10)),
            ],
        ],
      ),
    );
  }

  Widget _kosongProduk() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.pinkLight.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(Icons.local_florist_rounded,
              size: 30, color: BerandaStyle.roseSoft),
          const SizedBox(height: 8),
          Text('Rincian produk belum tersedia',
              style: _t(12, FontWeight.w500, BerandaStyle.teksRedup)),
        ],
      ),
    );
  }

  // ---------- Kartu catatan (hanya tampil kalau ada isinya) ----------
  Widget _kartuCatatan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BerandaStyle.kartu(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ikonKotak(Icons.sticky_note_2_rounded, ukuran: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Catatan Pelanggan',
                    style: _t(13.5, FontWeight.w600, BerandaStyle.teksGelap)),
                const SizedBox(height: 1),
                Text(catatan,
                    style: _t(12, FontWeight.w400, BerandaStyle.teksRedup)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Rincian pembayaran (gradasi pink) ----------
  Widget _kartuTotal() {
    Widget baris(String l, String v) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l, style: _t(12.5, FontWeight.w500, Colors.white70)),
              Text(v, style: _t(12.5, FontWeight.w600, Colors.white)),
            ],
          ),
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        gradient: _gradPink,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BerandaStyle.rose.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                    color: Colors.white24, shape: BoxShape.circle),
                child: const Icon(Icons.payments_rounded,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Text('Rincian Pembayaran',
                  style: _t(15, FontWeight.w600, Colors.white)),
            ],
          ),
          const SizedBox(height: 16),
          baris('Subtotal Produk', _rp(_subtotal)),
          baris('Ongkos Kirim', ongkir == 0 ? 'Gratis' : _rp(ongkir)),
          if (metodeBayar.isNotEmpty)
            baris('Metode', statusBayar.isEmpty
                ? metodeBayar
                : '$metodeBayar • $statusBayar'),
          const Divider(color: Colors.white38, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Pembayaran',
                  style: _t(14, FontWeight.w700, Colors.white)),
              Text(_rp(_total), style: _t(20, FontWeight.w700, Colors.white)),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Tombol aksi (tulisan sesuai tahap berikutnya) ----------
  Widget _tombol(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        boxShadow: [
          BoxShadow(
            color: BerandaStyle.rose.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.maroon, AppColors.crimson],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.maroon.withValues(alpha: 0.28),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onKonfirmasi,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_labelTombol,
                    style: _t(15, FontWeight.w600, Colors.white)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Util kecil ----------
  Widget _judul(String t) =>
      Text(t, style: _t(14.5, FontWeight.w700, BerandaStyle.teksGelap));

  Widget _ikonKotak(IconData icon, {double ukuran = 40}) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: AppColors.pinkLight,
        borderRadius: BorderRadius.circular(ukuran * 0.32),
      ),
      child: Icon(icon, color: AppColors.maroon, size: ukuran * 0.5),
    );
  }
}
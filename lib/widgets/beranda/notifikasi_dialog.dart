import 'package:flutter/material.dart';

import '../../core/shared/app_colors.dart';
import '../../models/notifikasi_model.dart';
import '../stok/produk_foto.dart';
import 'beranda_style.dart';

const Color _merah = Color(0xFFB3261E);
const Color _oranye = Color(0xFFD97706);

/// Tampilan tiap jenis notifikasi: warna, ikon, judul bagian, tombol aksi.
/// Dikumpulkan di satu tempat supaya mengubah tampilan cukup edit di sini.
class _Gaya {
  const _Gaya(this.judul, this.keterangan, this.aksi, this.warna, this.ikon);

  final String judul;
  final String keterangan;
  final String aksi;
  final Color warna;
  final IconData ikon;
}

_Gaya _gayaDari(JenisNotif jenis) => switch (jenis) {
  JenisNotif.pesananBaru => const _Gaya(
    'Pesanan Baru',
    'perlu dikonfirmasi',
    'Lihat Pesanan',
    BerandaStyle.rose,
    Icons.shopping_bag_outlined,
  ),
  JenisNotif.stokHabis => const _Gaya(
    'Stok Habis',
    'perlu diperbarui',
    'Update Stok',
    _merah,
    Icons.remove_circle_outline_rounded,
  ),
  JenisNotif.stokMenipis => const _Gaya(
    'Stok Menipis',
    'segera tambah stok',
    'Update Stok',
    _oranye,
    Icons.warning_amber_rounded,
  ),
};

/// Popup notifikasi beranda. Menerima satu list [daftar], lalu dikelompokkan
/// per jenis di dalam popup.
Future<void> tampilkanNotifikasiDialog(
  BuildContext context, {
  required List<NotifItem> daftar,
  required VoidCallback onLihatPesanan,
  required VoidCallback onLihatStok,
}) {
  return showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        // Batasi tinggi popup supaya daftar panjang bisa di-scroll.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.75,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Judul(total: daftar.length),
              const SizedBox(height: 4),
              Flexible(
                child: daftar.isEmpty
                    ? const _Kosong()
                    : ListView(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        children: [
                          for (final jenis in JenisNotif.values)
                            _Bagian(
                              jenis: jenis,
                              item: daftar
                                  .where((n) => n.jenis == jenis)
                                  .toList(),
                              onAksi: () {
                                Navigator.pop(ctx); // tutup popup dulu
                                if (jenis == JenisNotif.pesananBaru) {
                                  onLihatPesanan();
                                } else {
                                  onLihatStok();
                                }
                              },
                            ),
                        ],
                      ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.maroon,
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Kepala popup: ikon lonceng + "Notifikasi" + jumlah pemberitahuan.
class _Judul extends StatelessWidget {
  const _Judul({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: BerandaStyle.rose.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.notifications_active_rounded,
            color: BerandaStyle.rose,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifikasi',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.maroon,
                ),
              ),
              Text(
                total == 0 ? 'Belum ada pemberitahuan' : '$total pemberitahuan',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: BerandaStyle.teksRedup,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tampilan saat tidak ada notifikasi sama sekali.
class _Kosong extends StatelessWidget {
  const _Kosong();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Text(
          'Semua aman. Tidak ada pesanan baru dan stok masih cukup.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: BerandaStyle.teksRedup,
          ),
        ),
      ),
    );
  }
}

/// Satu kelompok (mis. "Stok Habis (2)") beserta baris-barisnya.
class _Bagian extends StatelessWidget {
  const _Bagian({
    required this.jenis,
    required this.item,
    required this.onAksi,
  });

  final JenisNotif jenis;
  final List<NotifItem> item;
  final VoidCallback onAksi;

  @override
  Widget build(BuildContext context) {
    // Kelompok kosong tidak ditampilkan sama sekali.
    if (item.isEmpty) return const SizedBox.shrink();

    final g = _gayaDari(jenis);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: g.warna.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(g.ikon, size: 16, color: g.warna),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${g.judul} (${item.length})',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: g.warna,
                      ),
                    ),
                    TextSpan(
                      text: '  ${g.keterangan}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BerandaStyle.teksRedup,
                      ),
                    ),
                  ],
                ),
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: g.warna,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onAksi,
              child: Text(
                g.aksi,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        for (var i = 0; i < item.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          _Baris(
            data: item[i],
            // Pesanan: keterangan abu-abu. Stok: keterangan berwarna.
            warnaKeterangan: jenis == JenisNotif.pesananBaru
                ? BerandaStyle.teksRedup
                : g.warna,
          ),
        ],
        const SizedBox(height: 4),
      ],
    );
  }
}

/// Satu baris notifikasi: [foto/ikon] judul + keterangan.
class _Baris extends StatelessWidget {
  const _Baris({required this.data, required this.warnaKeterangan});

  final NotifItem data;
  final Color warnaKeterangan;

  @override
  Widget build(BuildContext context) {
    final Widget awal = data.jenis == JenisNotif.pesananBaru
        ? const Icon(Icons.local_florist, color: AppColors.maroon)
        : ProdukFoto(url: data.fotoUrl, lebar: 40, radius: 10);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 40, child: Center(child: awal)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.judul,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  data.keterangan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: warnaKeterangan,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

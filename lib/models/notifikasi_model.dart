/// Jenis notifikasi. URUTAN enum = urutan bagian di popup
/// (pesanan baru dulu, lalu stok habis, lalu stok menipis).
enum JenisNotif { pesananBaru, stokHabis, stokMenipis }

/// Satu baris notifikasi. Semua jenis dibungkus jadi satu bentuk yang sama
/// supaya popup cukup menerima SATU list, bukan tiga list terpisah.
class NotifItem {
  const NotifItem({
    required this.jenis,
    required this.judul,
    required this.keterangan,
    this.fotoUrl,
  });

  final JenisNotif jenis;

  /// Pesanan -> kode pesanan. Stok -> nama produk.
  final String judul;

  /// Pesanan -> nama pelanggan. Stok -> "Stok habis" / "Sisa 3 pcs".
  final String keterangan;

  /// Hanya dipakai notifikasi stok (foto produk). Pesanan tidak punya foto.
  final String? fotoUrl;
}

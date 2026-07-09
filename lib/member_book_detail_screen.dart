import 'package:flutter/material.dart';

// Halaman detail buku untuk anggota (member).
// Menampilkan judul, penulis, status, STOK, dan DESKRIPSI buku.
// Member juga bisa langsung mengajukan pinjam dari sini kalau tersedia.
class MemberBookDetailScreen extends StatelessWidget {
  final Map<String, dynamic> book;
  final int stock;
  final bool isAvailable;
  final bool isPending;
  final bool isBorrowed;
  final VoidCallback? onBorrow;

  const MemberBookDetailScreen({
    super.key,
    required this.book,
    required this.stock,
    required this.isAvailable,
    required this.isPending,
    required this.isBorrowed,
    this.onBorrow,
  });

  @override
  Widget build(BuildContext context) {
    final description = (book['description'] ?? '').toString();

    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        title: Text(book['title']?.toString() ?? 'Detail Buku'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor:
                    isAvailable ? Colors.green[100] : Colors.red[100],
                child: Icon(Icons.book,
                    size: 50,
                    color: isAvailable ? Colors.green : Colors.red),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              book['title']?.toString() ?? '-',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Penulis: ${book['author'] ?? '-'}',
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
            const SizedBox(height: 16),

            // ✅ NEW: Chip status + stok buku
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text(
                    isAvailable ? 'Tersedia' : 'Tidak Tersedia',
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: isAvailable ? Colors.green : Colors.red,
                ),
                Chip(
                  avatar: const Icon(Icons.inventory_2,
                      size: 18, color: Colors.blue),
                  label: Text('Stok: $stock'),
                  backgroundColor: Colors.blue[100],
                ),
              ],
            ),
            const SizedBox(height: 28),

            const Text('Deskripsi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              description.isNotEmpty
                  ? description
                  : 'Tidak ada deskripsi untuk buku ini.',
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: _buildActionButton(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    if (isBorrowed) {
      return ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.bookmark),
        label: const Text('Sedang Kamu Pinjam'),
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: Colors.blue,
          disabledForegroundColor: Colors.white,
        ),
      );
    }
    if (isPending) {
      return ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.hourglass_top),
        label: const Text('Menunggu Persetujuan'),
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: Colors.orange,
          disabledForegroundColor: Colors.white,
        ),
      );
    }
    if (!isAvailable) {
      return ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.block),
        label: const Text('Stok Habis'),
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: Colors.grey,
          disabledForegroundColor: Colors.white,
        ),
      );
    }
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.pop(context);
        onBorrow?.call();
      },
      icon: const Icon(Icons.library_add),
      label: const Text('Ajukan Pinjam'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
    );
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl1 = 'https://6a0c2c6f5aa893e1015b1cda.mockapi.io/api/v1';
const String baseUrl2 = 'https://6a0c2d0f5aa893e1015b1eb2.mockapi.io/api/v1';

class ApiService {

  // ───── MEMBERS ─────

  static Future<List<dynamic>> getMembers() async {
    final res = await http.get(Uri.parse('$baseUrl1/members'));
    if (res.statusCode != 200) return [];
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>?> loginMember(
      String nim, String password) async {
    final res = await http.get(Uri.parse('$baseUrl1/members'));
    if (res.statusCode != 200) return null;
    final List data = jsonDecode(res.body);
    try {
      // MockAPI punya field 'id' (Object ID) — langsung return, id sudah ada
      return Map<String, dynamic>.from(
        data.firstWhere((m) => m['nim'] == nim && m['password'] == password),
      );
    } catch (_) {
      return null;
    }
  }

  // ✅ UPDATED: sekarang mengembalikan data anggota yang baru dibuat (termasuk
  // 'id' dari MockAPI), agar bisa langsung dipakai untuk auto-login setelah
  // pendaftaran mandiri oleh anggota. Tetap aman dipakai di sisi Admin karena
  // pemanggilan sebelumnya tidak menggunakan nilai kembaliannya.
  static Future<Map<String, dynamic>?> addMember(
      Map<String, dynamic> member) async {
    final res = await http.post(
      Uri.parse('$baseUrl1/members'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(member),
    );
    if (res.statusCode != 201) return null;
    return Map<String, dynamic>.from(jsonDecode(res.body));
  }

  // ✅ NEW: cek apakah NIM sudah terdaftar (dipakai saat pendaftaran mandiri
  // anggota, agar tidak ada dua anggota dengan NIM yang sama)
  static Future<bool> isNimTaken(String nim) async {
    final members = await getMembers();
    return members.any((m) => m['nim'].toString() == nim);
  }

  static Future<bool> deleteMember(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl1/members/$id'));
    return res.statusCode == 200;
  }

  // ✅ NEW: update profil member (nama, phone, password opsional)
  static Future<bool> updateMember(
      String id, Map<String, dynamic> data) async {
    final res = await http.put(
      Uri.parse('$baseUrl1/members/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return res.statusCode == 200;
  }

  // ───── BOOKS ─────

  static Future<List<dynamic>> getBooks() async {
    final res = await http.get(Uri.parse('$baseUrl1/books'));
    if (res.statusCode != 200) return [];
    return jsonDecode(res.body);
  }

  static Future<bool> addBook(Map<String, dynamic> book) async {
    final res = await http.post(
      Uri.parse('$baseUrl1/books'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(book),
    );
    return res.statusCode == 201;
  }

  static Future<bool> deleteBook(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl1/books/$id'));
    return res.statusCode == 200;
  }

  static Future<void> updateBook(String bookId, bool isAvailable) async {
    await http.put(
      Uri.parse('$baseUrl1/books/$bookId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'isAvailable': isAvailable}),
    );
  }

  // ✅ NEW: ambil 1 buku berdasarkan id (untuk baca stok terkini)
  static Future<Map<String, dynamic>?> getBookById(String id) async {
    final res = await http.get(Uri.parse('$baseUrl1/books/$id'));
    if (res.statusCode != 200) return null;
    return jsonDecode(res.body);
  }

  // ✅ NEW: parse stok dengan aman, fallback ke isAvailable untuk data lama
  // yang belum punya field 'stock' di MockAPI
  static int _parseStock(Map<String, dynamic>? book) {
    if (book == null) return 0;
    final s = book['stock'];
    if (s is int) return s;
    if (s is num) return s.toInt();
    final parsed = int.tryParse(s?.toString() ?? '');
    if (parsed != null) return parsed;
    return (book['isAvailable'] == true) ? 1 : 0;
  }

  // ✅ NEW: admin atur stok buku secara manual (mis. tambah stok baru)
  static Future<bool> updateStock(String bookId, int stock) async {
    final safeStock = stock < 0 ? 0 : stock;
    final res = await http.put(
      Uri.parse('$baseUrl1/books/$bookId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'stock': safeStock,
        'isAvailable': safeStock > 0,
      }),
    );
    return res.statusCode == 200;
  }

  // ───── LOANS ─────

  static Future<List<dynamic>> getAllLoans() async {
    final res = await http.get(Uri.parse('$baseUrl2/loans'));
    if (res.statusCode != 200) return [];
    return jsonDecode(res.body);
  }

  // ✅ FIX: toString() kedua sisi agar tidak mismatch tipe int vs string
  static Future<List<dynamic>> getLoansByMember(String memberId) async {
    final res = await http.get(Uri.parse('$baseUrl2/loans'));
    if (res.statusCode != 200) return [];
    final List data = jsonDecode(res.body);
    return data
        .where((l) => l['memberId'].toString() == memberId.toString())
        .toList();
  }

  // ✅ FIX: memberId pakai id dari MockAPI (Object ID), bukan null
  static Future<void> requestBorrow(
      String memberId, String bookId, String bookTitle) async {
    await http.post(
      Uri.parse('$baseUrl2/loans'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'memberId': memberId,
        'bookId': bookId,
        'bookTitle': bookTitle,
        'borrowDate': '',
        'returnDate': '',
        'isActive': false,
        'isReturned': false,
        'borrowRequested': true,
        'returnRequested': false,
      }),
    );
  }

  // Admin setujui pinjam
  static Future<void> approveBorrow(String loanId, String bookId) async {
    await http.put(
      Uri.parse('$baseUrl2/loans/$loanId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'borrowDate': DateTime.now().toIso8601String(),
        'borrowRequested': false,
        'isActive': true,
      }),
    );
    // ✅ NEW: kurangi stok 1, buku otomatis "Tdk Tersedia" jika stok habis
    final book = await getBookById(bookId);
    final currentStock = _parseStock(book);
    await updateStock(bookId, currentStock - 1);
  }

  // Admin tolak pinjam
  static Future<void> rejectBorrow(String loanId) async {
    await http.delete(Uri.parse('$baseUrl2/loans/$loanId'));
  }

  // Member ajukan kembali
  static Future<void> requestReturn(String loanId) async {
    await http.put(
      Uri.parse('$baseUrl2/loans/$loanId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'returnRequested': true}),
    );
  }

  // Admin setujui kembali
  static Future<void> approveReturn(String loanId, String bookId) async {
    await http.put(
      Uri.parse('$baseUrl2/loans/$loanId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'returnDate': DateTime.now().toIso8601String(),
        'isActive': false,
        'isReturned': true,
        'returnRequested': false,
      }),
    );
    // ✅ NEW: tambah stok kembali 1, buku otomatis "Tersedia" lagi
    final book = await getBookById(bookId);
    final currentStock = _parseStock(book);
    await updateStock(bookId, currentStock + 1);
  }

  // Admin tolak kembali
  static Future<void> rejectReturn(String loanId) async {
    await http.put(
      Uri.parse('$baseUrl2/loans/$loanId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'returnRequested': false}),
    );
  }
}
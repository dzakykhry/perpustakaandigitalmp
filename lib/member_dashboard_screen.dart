import 'package:flutter/material.dart';
import 'api_service.dart';
import 'login_screen.dart';
import 'member_profile_screen.dart';
import 'member_book_detail_screen.dart';

class MemberDashboardScreen extends StatefulWidget {
  final Map<String, dynamic> member;
  const MemberDashboardScreen({super.key, required this.member});

  @override
  State<MemberDashboardScreen> createState() => _MemberDashboardScreenState();
}

class _MemberDashboardScreenState extends State<MemberDashboardScreen> {
  int _selectedIndex = 0;
  List<dynamic> _books = [];
  List<dynamic> _filteredBooks = []; // ✅ NEW: hasil pencarian buku
  List<dynamic> _loans = [];
  bool _loadingBooks = true;
  bool _loadingLoans = true;

  // ✅ NEW: controller untuk fitur pencarian buku (sama seperti di sisi Admin)
  final TextEditingController _searchController = TextEditingController();

  // ✅ NEW: state lokal member agar bisa diperbarui setelah edit profil
  late Map<String, dynamic> _member;

  // ✅ FIX: ambil id dari MockAPI Object ID yang sudah pasti ada
  String get _memberId => _member['id'].toString();

  @override
  void initState() {
    super.initState();
    _member = Map<String, dynamic>.from(widget.member);
    _loadBooks();
    _loadLoans();
    _searchController.addListener(_filterBooks); // ✅ NEW
  }

  @override
  void dispose() {
    _searchController.dispose(); // ✅ NEW
    super.dispose();
  }

  // ✅ NEW: filter buku berdasarkan judul atau penulis, sama seperti di Admin
  void _filterBooks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredBooks = _books.where((book) {
        final title = (book['title'] ?? '').toString().toLowerCase();
        final author = (book['author'] ?? '').toString().toLowerCase();
        return title.contains(query) || author.contains(query);
      }).toList();
    });
  }

  // ✅ NEW: buka halaman edit profil, lalu perbarui state jika berhasil
  Future<void> _openEditProfile() async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MemberProfileScreen(member: _member),
      ),
    );
    if (updated != null) {
      setState(() => _member = Map<String, dynamic>.from(updated));
      _showSnackbar('Profil berhasil diperbarui!');
    }
  }

  Widget _buildProfile() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: Colors.blue[100],
            child: Text(
              (_member['name'] ?? '?')[0].toUpperCase(),
              style: TextStyle(
                  fontSize: 36,
                  color: Colors.blue[800],
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Text(_member['name'] ?? '-',
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                if (_member['nim'] != null)
                  ListTile(
                    leading: const Icon(Icons.badge, color: Colors.blue),
                    title: const Text('NIM'),
                    subtitle: Text(_member['nim'].toString()),
                  ),
                ListTile(
                  leading: const Icon(Icons.phone, color: Colors.blue),
                  title: const Text('No. HP'),
                  subtitle: Text(_member['phone']?.toString() ?? '-'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _openEditProfile,
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profil'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadBooks() async {
    final books = await ApiService.getBooks();
    setState(() {
      _books = books;
      // ✅ NEW: terapkan ulang kata kunci pencarian yang sedang aktif (jika ada)
      _filteredBooks = _searchController.text.isEmpty
          ? books
          : books.where((book) {
              final query = _searchController.text.toLowerCase();
              final title = (book['title'] ?? '').toString().toLowerCase();
              final author = (book['author'] ?? '').toString().toLowerCase();
              return title.contains(query) || author.contains(query);
            }).toList();
      _loadingBooks = false;
    });
  }

  Future<void> _loadLoans() async {
    final loans = await ApiService.getLoansByMember(_memberId);
    setState(() { _loans = loans; _loadingLoans = false; });
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Map<String, dynamic>? _findMyLoan(String bookId) {
    final filtered = _loans.where((l) =>
        l['bookId'].toString() == bookId &&
        l['isReturned'] != true).toList();
    return filtered.isEmpty ? null : filtered.first;
  }

  Future<void> _requestBorrow(Map<String, dynamic> book) async {
    final myLoan = _findMyLoan(book['id'].toString());
    if (myLoan != null) {
      _showSnackbar('Kamu sudah mengajukan atau meminjam buku ini!');
      return;
    }
    // ✅ FIX: hitung aktif + pending agar batas 3 akurat
    final activeOrPending = _loans.where((l) =>
        l['isReturned'] != true &&
        (l['isActive'] == true || l['borrowRequested'] == true)).length;
    if (activeOrPending >= 3) {
      _showSnackbar('Maksimal 3 buku dipinjam!');
      return;
    }
    // ✅ FIX: kirim _memberId (Object ID dari MockAPI), bukan null
    await ApiService.requestBorrow(
      _memberId,
      book['id'].toString(),
      book['title'].toString(),
    );
    _showSnackbar('Pengajuan pinjam "${book['title']}" dikirim ke admin!');
    await _loadLoans();
  }

  Future<void> _requestReturn(Map<String, dynamic> loan) async {
    await ApiService.requestReturn(loan['id'].toString());
    _showSnackbar('Pengajuan pengembalian dikirim ke admin!');
    await _loadLoans();
  }

  // ✅ NEW: parse stok dengan aman (fallback ke isAvailable jika belum ada field stock)
  int _stockOf(Map book) {
    final s = book['stock'];
    if (s is int) return s;
    if (s is num) return s.toInt();
    final parsed = int.tryParse(s?.toString() ?? '');
    if (parsed != null) return parsed;
    return (book['isAvailable'] == true) ? 1 : 0;
  }

  // ✅ NEW: buka halaman detail buku (stok + deskripsi) saat buku diklik
  void _openBookDetail(Map<String, dynamic> book) {
    final myLoan = _findMyLoan(book['id'].toString());
    final isPending = myLoan != null && myLoan['borrowRequested'] == true;
    final isBorrowed = myLoan != null && myLoan['isActive'] == true;
    final isAvailable = book['isAvailable'] == true;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MemberBookDetailScreen(
          book: book,
          stock: _stockOf(book),
          isAvailable: isAvailable,
          isPending: isPending,
          isBorrowed: isBorrowed,
          onBorrow: () => _requestBorrow(book),
        ),
      ),
    );
  }

  // ✅ NEW: kolom pencarian buku untuk Anggota (sama seperti di halaman Admin)
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Cari judul atau penulis buku...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _searchController.clear(),
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildBookList() {
    if (_loadingBooks) return const Center(child: CircularProgressIndicator());
    if (_books.isEmpty) return const Center(child: Text('Tidak ada buku'));
    return Column(
      children: [
        _buildSearchBar(), // ✅ NEW
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async { await _loadBooks(); await _loadLoans(); },
            child: _filteredBooks.isEmpty
                ? ListView(
                    // ListView agar RefreshIndicator tetap bisa ditarik
                    children: const [
                      SizedBox(height: 80),
                      Center(child: Text('Buku tidak ditemukan')),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _filteredBooks.length,
                    itemBuilder: (context, index) {
                      final book = _filteredBooks[index];
                      final isAvailable = book['isAvailable'] == true;
                      final myLoan     = _findMyLoan(book['id'].toString());
                      final isPending  = myLoan != null && myLoan['borrowRequested'] == true;
                      final isBorrowed = myLoan != null && myLoan['isActive'] == true;

                      Widget trailing;
                      if (isBorrowed) {
                        trailing = const Chip(
                          label: Text('Dipinjam',
                              style: TextStyle(color: Colors.white, fontSize: 11)),
                          backgroundColor: Colors.blue,
                        );
                      } else if (isPending) {
                        trailing = const Chip(
                          label: Text('Menunggu',
                              style: TextStyle(color: Colors.white, fontSize: 11)),
                          backgroundColor: Colors.orange,
                        );
                      } else if (isAvailable) {
                        trailing = ElevatedButton(
                          onPressed: () => _requestBorrow(book),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[700],
                              foregroundColor: Colors.white),
                          child: const Text('Pinjam'),
                        );
                      } else {
                        trailing = Chip(
                          label: const Text('Tdk\nTersedia',
                              style: TextStyle(color: Colors.white, fontSize: 11),
                              textAlign: TextAlign.center),
                          backgroundColor: Colors.red[400],
                        );
                      }

                      return Card(
                        child: ListTile(
                          onTap: () => _openBookDetail(Map<String, dynamic>.from(book)),
                          leading: Icon(Icons.book,
                              color: isAvailable ? Colors.green : Colors.red),
                          title: Text(book['title'],
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(book['author']),
                          trailing: trailing,
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveLoans() {
    if (_loadingLoans) return const Center(child: CircularProgressIndicator());
    final active = _loans
        .where((l) => l['isActive'] == true && l['isReturned'] != true)
        .toList();
    if (active.isEmpty) {
      return const Center(child: Text('Tidak ada buku yang sedang dipinjam'));
    }
    return RefreshIndicator(
      onRefresh: _loadLoans,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: active.length,
        itemBuilder: (context, index) {
          final loan = active[index];
          final date = DateTime.tryParse(loan['borrowDate'] ?? '');
          final isReturnPending = loan['returnRequested'] == true;
          return Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book, color: Colors.orange),
              title: Text(loan['bookTitle'],
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(date != null
                  ? 'Dipinjam: ${date.day}/${date.month}/${date.year}'
                  : 'Dipinjam: -'),
              trailing: isReturnPending
                  ? const Chip(
                      label: Text('Menunggu\nKonfirmasi',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                          textAlign: TextAlign.center),
                      backgroundColor: Colors.orange,
                    )
                  : ElevatedButton(
                      onPressed: () => _requestReturn(loan),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white),
                      child: const Text('Kembalikan'),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistory() {
    if (_loadingLoans) return const Center(child: CircularProgressIndicator());
    final history = _loans.where((l) => l['isReturned'] == true).toList();
    if (history.isEmpty) {
      return const Center(child: Text('Belum ada riwayat pinjaman'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final loan = history[index];
        final borrow = DateTime.tryParse(loan['borrowDate'] ?? '');
        final ret    = DateTime.tryParse(loan['returnDate'] ?? '');
        return Card(
          child: ListTile(
            leading: const Icon(Icons.history, color: Colors.grey),
            title: Text(loan['bookTitle'],
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              'Pinjam: ${borrow != null ? '${borrow.day}/${borrow.month}/${borrow.year}' : '-'}\n'
              'Kembali: ${ret != null ? '${ret.day}/${ret.month}/${ret.year}' : '-'}',
            ),
            trailing: const Icon(Icons.check_circle, color: Colors.green),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildBookList(),
      _buildActiveLoans(),
      _buildHistory(),
      _buildProfile(),
    ];
    final activeCount = _loans
        .where((l) => l['isActive'] == true && l['isReturned'] != true)
        .length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        title: Text('Halo, ${_member['name']}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const LoginScreen())),
          )
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: Colors.blue[700],
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.library_books), label: 'Buku'),
          BottomNavigationBarItem(
              icon: Badge(
                label: Text('$activeCount'),
                isLabelVisible: activeCount > 0,
                child: const Icon(Icons.bookmark),
              ),
              label: 'Dipinjam'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.history), label: 'Riwayat'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
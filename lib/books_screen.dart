import 'package:flutter/material.dart';
import 'api_service.dart';
import 'book_detail_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  _BooksScreenState createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  List<dynamic> _books = [];
  List<dynamic> _filteredBooks = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBooks();
    _searchController.addListener(_filterBooks);
  }

  Future<void> _loadBooks() async {
    setState(() => _isLoading = true);
    final books = await ApiService.getBooks();
    setState(() {
      _books = books;
      _filteredBooks = books;
      _isLoading = false;
    });
  }

  void _filterBooks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredBooks = _books.where((book) {
        return book['title'].toLowerCase().contains(query) ||
            book['author'].toLowerCase().contains(query);
      }).toList();
    });
  }

  void _showAddBookDialog() {
    final titleController       = TextEditingController();
    final authorController      = TextEditingController();
    final descriptionController = TextEditingController();
    final stockController       = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Buku Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController,
                  decoration: const InputDecoration(labelText: 'Judul')),
              TextField(controller: authorController,
                  decoration: const InputDecoration(labelText: 'Penulis')),
              TextField(controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Deskripsi')),
              TextField(controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stok Buku')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final stock = int.tryParse(stockController.text.trim()) ?? 0;
              await ApiService.addBook({
                'title': titleController.text,
                'author': authorController.text,
                'description': descriptionController.text,
                'stock': stock,
                'isAvailable': stock > 0,
              });
              _loadBooks();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  int _stockOf(Map book) {
    final s = book['stock'];
    if (s is int) return s;
    if (s is num) return s.toInt();
    final parsed = int.tryParse(s?.toString() ?? '');
    if (parsed != null) return parsed;
    return (book['isAvailable'] == true) ? 1 : 0;
  }

  // ✅ NEW: dialog admin untuk atur stok buku (tambah/kurang/isi manual)
  void _showStockDialog(Map<String, dynamic> book) {
    int stock = _stockOf(book);
    final manualController = TextEditingController(text: '$stock');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Atur Stok "${book['title']}"'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle,
                        color: Colors.red, size: 32),
                    onPressed: () {
                      setDialogState(() {
                        if (stock > 0) stock--;
                        manualController.text = '$stock';
                      });
                    },
                  ),
                  SizedBox(
                    width: 60,
                    child: TextField(
                      controller: manualController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                      onChanged: (val) {
                        stock = int.tryParse(val) ?? stock;
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle,
                        color: Colors.green, size: 32),
                    onPressed: () {
                      setDialogState(() {
                        stock++;
                        manualController.text = '$stock';
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                stock > 0 ? 'Status: Tersedia' : 'Status: Tidak Tersedia',
                style: TextStyle(
                    color: stock > 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final finalStock = int.tryParse(manualController.text) ?? stock;
                Navigator.pop(context);
                await ApiService.updateStock(
                    book['id'].toString(), finalStock);
                _loadBooks();
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange, foregroundColor: Colors.white),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String id, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: Text('Yakin hapus "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ApiService.deleteBook(id);
              _loadBooks();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0, right: 10, left: 10),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Buku'),
          actions: [
            ElevatedButton.icon(
              onPressed: _showAddBookDialog,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48.0),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari buku...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadBooks,
                child: _filteredBooks.isEmpty
                    ? const Center(child: Text('Tidak ada buku'))
                    : ListView.builder(
                        itemCount: _filteredBooks.length,
                        itemBuilder: (context, index) {
                          final book = _filteredBooks[index];
                          final isAvailable = book['isAvailable'] == true;
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                vertical: 5, horizontal: 10),
                            child: ListTile(
                              onTap: () {
                                // Tap ke halaman detail
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation,
                                            secondaryAnimation) =>
                                        BookDetailScreen(
                                      book: Book(
                                        title: book['title'] ?? '',
                                        author: book['author'] ?? '',
                                        image: book['image'] ?? '',
                                        description:
                                            book['description'] ?? '',
                                      ),
                                    ),
                                    transitionsBuilder: (context, animation,
                                        secondaryAnimation, child) {
                                      final tween = Tween(
                                              begin: const Offset(1.0, 0.0),
                                              end: Offset.zero)
                                          .chain(CurveTween(
                                              curve: Curves.ease));
                                      return SlideTransition(
                                          position: animation.drive(tween),
                                          child: child);
                                    },
                                  ),
                                );
                              },
                              leading: CircleAvatar(
                                backgroundColor: isAvailable
                                    ? Colors.green[100]
                                    : Colors.red[100],
                                child: Icon(Icons.book,
                                    color: isAvailable
                                        ? Colors.green
                                        : Colors.red),
                              ),
                              title: Text(book['title'],
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Penulis: ${book['author']}'),
                                  Text('Stok: ${_stockOf(book)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  Chip(
                                    label: Text(
                                      isAvailable ? 'Tersedia' : 'Dipinjam',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 11),
                                    ),
                                    backgroundColor: isAvailable
                                        ? Colors.green
                                        : Colors.red,
                                    padding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.inventory_2,
                                        color: Colors.orange),
                                    tooltip: 'Atur Stok',
                                    onPressed: () => _showStockDialog(
                                        Map<String, dynamic>.from(book)),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => _confirmDelete(
                                        book['id'].toString(), book['title']),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
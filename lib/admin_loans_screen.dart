import 'package:flutter/material.dart';
import 'api_service.dart';

class AdminLoansScreen extends StatefulWidget {
  const AdminLoansScreen({super.key});

  @override
  State<AdminLoansScreen> createState() => _AdminLoansScreenState();
}

class _AdminLoansScreenState extends State<AdminLoansScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _allLoans = [];
  List<dynamic> _members  = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final loans   = await ApiService.getAllLoans();
    final members = await ApiService.getMembers();
    setState(() {
      _allLoans = loans;
      _members  = members;
      _isLoading = false;
    });
  }

  // ✅ FIX: cari nama anggota pakai id (Object ID dari MockAPI)
  String _getMemberName(String memberId) {
    try {
      return _members.firstWhere(
          (m) => m['id'].toString() == memberId.toString())['name'];
    } catch (_) {
      return 'Unknown';
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '-';
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildCard(Map<String, dynamic> loan,
      {bool showBorrowActions = false, bool showReturnActions = false}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: showBorrowActions
                      ? Colors.blue[100]
                      : showReturnActions
                          ? Colors.orange[100]
                          : Colors.grey[200],
                  child: Icon(
                    showBorrowActions
                        ? Icons.book
                        : showReturnActions
                            ? Icons.assignment_return
                            : Icons.history,
                    color: showBorrowActions
                        ? Colors.blue
                        : showReturnActions
                            ? Colors.orange
                            : Colors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(loan['bookTitle'] ?? '-',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(
                        // ✅ FIX: _getMemberName sudah pakai id, bukan nim
                        'Anggota: ${_getMemberName(loan['memberId'].toString())}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      if (loan['borrowDate'] != null &&
                          loan['borrowDate'].toString().isNotEmpty)
                        Text('Pinjam: ${_formatDate(loan['borrowDate'])}',
                            style: TextStyle(color: Colors.grey[600])),
                      if (loan['returnDate'] != null &&
                          loan['returnDate'].toString().isNotEmpty)
                        Text('Kembali: ${_formatDate(loan['returnDate'])}',
                            style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                ),
              ],
            ),

            if (showBorrowActions) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      await ApiService.rejectBorrow(loan['id'].toString());
                      _showSnackbar('Pengajuan pinjam ditolak');
                      _loadData();
                    },
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('Tolak',
                        style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await ApiService.approveBorrow(
                          loan['id'].toString(), loan['bookId'].toString());
                      _showSnackbar('Peminjaman disetujui!');
                      _loadData();
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Setujui'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white),
                  ),
                ],
              ),
            ],

            if (showReturnActions) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      await ApiService.rejectReturn(loan['id'].toString());
                      _showSnackbar('Pengajuan kembali ditolak');
                      _loadData();
                    },
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('Tolak',
                        style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await ApiService.approveReturn(
                          loan['id'].toString(), loan['bookId'].toString());
                      _showSnackbar('Pengembalian disetujui!');
                      _loadData();
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Setujui'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final borrowRequests = _allLoans
        .where((l) => l['borrowRequested'] == true)
        .toList();
    final returnRequests = _allLoans
        .where((l) =>
            l['returnRequested'] == true && l['isReturned'] == false)
        .toList();
    final active = _allLoans
        .where((l) =>
            l['isActive'] == true &&
            l['isReturned'] == false &&
            l['returnRequested'] != true)
        .toList();
    final history = _allLoans
        .where((l) => l['isReturned'] == true)
        .toList();

    final totalPending = borrowRequests.length + returnRequests.length;

    return Padding(
      padding: const EdgeInsets.only(top: 20.0, right: 10, left: 10),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Text('Kelola Peminjaman'),
              if (totalPending > 0) ...[
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.red,
                  child: Text('$totalPending',
                      style: const TextStyle(
                          fontSize: 11, color: Colors.white)),
                ),
              ]
            ],
          ),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [
              _tabWithBadge('Ajuan Pinjam', borrowRequests.length, Colors.blue),
              _tabWithBadge('Ajuan Kembali', returnRequests.length, Colors.orange),
              const Tab(text: 'Aktif'),
              const Tab(text: 'Riwayat'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadData,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    borrowRequests.isEmpty
                        ? const Center(child: Text('Tidak ada pengajuan peminjaman'))
                        : ListView.builder(
                            itemCount: borrowRequests.length,
                            itemBuilder: (_, i) => _buildCard(
                                borrowRequests[i], showBorrowActions: true),
                          ),
                    returnRequests.isEmpty
                        ? const Center(child: Text('Tidak ada pengajuan pengembalian'))
                        : ListView.builder(
                            itemCount: returnRequests.length,
                            itemBuilder: (_, i) => _buildCard(
                                returnRequests[i], showReturnActions: true),
                          ),
                    active.isEmpty
                        ? const Center(child: Text('Tidak ada peminjaman aktif'))
                        : ListView.builder(
                            itemCount: active.length,
                            itemBuilder: (_, i) => _buildCard(active[i]),
                          ),
                    history.isEmpty
                        ? const Center(child: Text('Belum ada riwayat'))
                        : ListView.builder(
                            itemCount: history.length,
                            itemBuilder: (_, i) => _buildCard(history[i]),
                          ),
                  ],
                ),
              ),
      ),
    );
  }

  Tab _tabWithBadge(String label, int count, Color color) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (count > 0) ...[
            const SizedBox(width: 4),
            CircleAvatar(
              radius: 9,
              backgroundColor: color,
              child: Text('$count',
                  style: const TextStyle(fontSize: 11, color: Colors.white)),
            ),
          ]
        ],
      ),
    );
  }
}
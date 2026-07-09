import 'package:flutter/material.dart';
import 'api_service.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  _MembersScreenState createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  List<dynamic> _members = [];
  List<dynamic> _filteredMembers = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMembers();
    _searchController.addListener(_filterMembers);
  }

  Future<void> _loadMembers() async {
    setState(() => _isLoading = true);
    final members = await ApiService.getMembers();
    setState(() {
      _members = members;
      _filteredMembers = members;
      _isLoading = false;
    });
  }

  void _filterMembers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMembers = _members.where((m) {
        return m['name'].toLowerCase().contains(query) ||
            (m['phone'] ?? '').toLowerCase().contains(query) ||
            (m['nim']?.toString() ?? '').toLowerCase().contains(query);
      }).toList();
    });
  }

  void _showAddMemberDialog() {
    final nimController       = TextEditingController();
    final nameController      = TextEditingController();
    final passwordController = TextEditingController();
    final phoneController    = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Anggota Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nimController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'NIM')),
              TextField(controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama')),
              TextField(controller: passwordController,
                  decoration: const InputDecoration(labelText: 'Password')),
              TextField(controller: phoneController,
                  decoration: const InputDecoration(labelText: 'No. HP'),
                  keyboardType: TextInputType.phone),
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
              await ApiService.addMember({
                'nim': nimController.text.trim(),
                'name': nameController.text,
                'password': passwordController.text,
                'phone': phoneController.text,
              });
              _loadMembers();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  // ✅ NEW: dialog admin untuk edit data anggota (NIM, nama, HP, password opsional)
  void _showEditMemberDialog(Map<String, dynamic> member) {
    final nimController       = TextEditingController(text: member['nim']?.toString() ?? '');
    final nameController      = TextEditingController(text: member['name']?.toString() ?? '');
    final phoneController     = TextEditingController(text: member['phone']?.toString() ?? '');
    final passwordController  = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Anggota'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nimController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'NIM')),
              TextField(controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama')),
              TextField(controller: phoneController,
                  decoration: const InputDecoration(labelText: 'No. HP'),
                  keyboardType: TextInputType.phone),
              TextField(controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'Password Baru (kosongkan jika tidak diubah)')),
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
              final data = <String, dynamic>{
                'nim': nimController.text.trim(),
                'name': nameController.text,
                'phone': phoneController.text,
              };
              if (passwordController.text.trim().isNotEmpty) {
                data['password'] = passwordController.text.trim();
              }
              await ApiService.updateMember(member['id'].toString(), data);
              _loadMembers();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Anggota'),
        content: Text('Yakin hapus anggota "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ApiService.deleteMember(id);
              _loadMembers();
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
          title: const Text('Anggota'),
          actions: [
            ElevatedButton.icon(
              onPressed: _showAddMemberDialog,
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
                  hintText: 'Cari anggota...',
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
                onRefresh: _loadMembers,
                child: _filteredMembers.isEmpty
                    ? const Center(child: Text('Tidak ada anggota'))
                    : ListView.builder(
                        itemCount: _filteredMembers.length,
                        itemBuilder: (context, index) {
                          final member = _filteredMembers[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                vertical: 5, horizontal: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.orange[100],
                                child: Text(
                                  member['name'][0].toUpperCase(),
                                  style: TextStyle(
                                      color: Colors.orange[800],
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(member['name'],
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                  'NIM: ${member['nim'] ?? '-'}  •  HP: ${member['phone'] ?? '-'}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.blue),
                                    onPressed: () => _showEditMemberDialog(
                                        Map<String, dynamic>.from(member)),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => _confirmDelete(
                                        member['id'].toString(), member['name']),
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
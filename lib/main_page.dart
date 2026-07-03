import 'package:flutter/material.dart';
import 'package:project_uas/db_helper.dart';
import 'package:project_uas/login.dart';

class MainPage extends StatefulWidget {
  final Map<String, dynamic> user;

  const MainPage({super.key, required this.user});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final DbHelper db = DbHelper();

  // Controllers
  final TextEditingController namaController = TextEditingController();

  final List<String> tipeList = [
    "RPP120ml",
    "RPP240ml",
    "RPP500ml",
    "RPP1000ml",
    "RPP2000ml",
    "Others",
  ];
  final List<String> barangList = ["Niple", "Botol", "Others"];
  final TextEditingController jamController = TextEditingController();
  final TextEditingController targetController = TextEditingController();
  final TextEditingController qtyOkController = TextEditingController();
  final TextEditingController qtyNgController = TextEditingController();
  final TextEditingController mesinController = TextEditingController();
  final TextEditingController keteranganController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  String selectedBarang = "Others";
  String selectedTipe = "Others";

  bool isSearching = false;
  List<Map<String, dynamic>> dataList = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    namaController.dispose();

    jamController.dispose();
    targetController.dispose();
    qtyOkController.dispose();
    qtyNgController.dispose();
    mesinController.dispose();
    keteranganController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final data = await db.getInputProduksi();
    if (!mounted) return;
    setState(() => dataList = data);
  }

  void searchDataProduksi(String query) {
    if (query.trim().isEmpty) {
      loadData();
      return;
    }
    db
        .searchData(query)
        .then(
          (results) {
            if (!mounted) return;
            setState(() => dataList = results);
          },
          onError: (error) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Gagal mencari data")));
          },
        );
  }

  void clearForm() {
    namaController.clear();

    jamController.clear();
    targetController.clear();
    qtyOkController.clear();
    qtyNgController.clear();
    mesinController.clear();
    keteranganController.clear();
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
      prefixIcon: Icon(icon, color: const Color(0xFF2563EB)),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
      ),
    );
  }

  Future<void> simpanData({Map<String, dynamic>? existing}) async {
    final nama = namaController.text.trim();

    final jam = jamController.text.trim();
    final mesin = mesinController.text.trim();
    final keterangan = keteranganController.text.trim();
    final target = int.tryParse(targetController.text.trim()) ?? 0;
    final qtyOk = int.tryParse(qtyOkController.text.trim()) ?? 0;
    final qtyNg = int.tryParse(qtyNgController.text.trim()) ?? 0;

    if (nama.isEmpty ||
        selectedBarang.isEmpty ||
        selectedTipe.isEmpty ||
        jam.isEmpty ||
        mesin.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Semua field wajib diisi")));
      return;
    }

    final data = {
      'nama': nama,
      'nama_barang': selectedBarang,
      'tipe': selectedTipe,
      'jam': jam,
      'target': target,
      'qtyok': qtyOk,
      'qtyng': qtyNg,
      'total': qtyOk + qtyNg,
      'mesin': mesin,
      'keterangan': keterangan.isEmpty ? '-' : keterangan,
    };

    if (existing == null) {
      await db.tambahInputProduksi(data);
    } else {
      await db.updateInputProduksi(existing['id'], data);
    }

    await loadData();
    clearForm();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? "Data produksi berhasil disimpan"
                : "Data produksi berhasil diupdate",
          ),
        ),
      );
    }
  }

  void tampilkanForm({Map<String, dynamic>? existing}) {
    if (existing != null) {
      namaController.text = existing['nama'].toString();
      selectedBarang = existing['nama_barang'].toString();
      selectedTipe = existing['tipe'].toString();
      jamController.text = existing['jam'].toString();
      targetController.text = existing['target'].toString();
      qtyOkController.text = existing['qtyok'].toString();
      qtyNgController.text = existing['qtyng'].toString();
      mesinController.text = existing['mesin'].toString();
      keteranganController.text = existing['keterangan'].toString();
    } else {
      clearForm();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  existing == null
                      ? "Tambah Input Produksi"
                      : "Edit Input Produksi",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 24),

                TextField(
                  controller: namaController,
                  style: const TextStyle(color: Color(0xFF1E293B)),
                  decoration: _decoration("Nama Operator", Icons.person),
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: selectedBarang,
                  dropdownColor: Colors.white,
                  style: const TextStyle(color: Color(0xFF1E293B)),
                  items: barangList.map((barang) {
                    return DropdownMenuItem(value: barang, child: Text(barang));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedBarang = value ?? "Others";
                    });
                  },
                  decoration: _decoration("Nama Barang", Icons.inventory_2),
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: selectedTipe,
                  dropdownColor: Colors.white,
                  style: const TextStyle(color: Color(0xFF1E293B)),
                  items: tipeList.map((tipe) {
                    return DropdownMenuItem(value: tipe, child: Text(tipe));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedTipe = value ?? "Undone";
                    });
                  },
                  decoration: _decoration("Tipe", Icons.category),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: jamController,
                  style: const TextStyle(color: Color(0xFF1E293B)),
                  decoration: _decoration(
                    "Jam (contoh: 08:00-16:00)",
                    Icons.access_time,
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: mesinController,
                  style: const TextStyle(color: Color(0xFF1E293B)),
                  decoration: _decoration(
                    "Mesin",
                    Icons.precision_manufacturing,
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: targetController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Color(0xFF1E293B)),
                        decoration: _decoration("Target", Icons.flag),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: qtyOkController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Color(0xFF1E293B)),
                        decoration: _decoration("Qty OK", Icons.check_circle),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: qtyNgController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Color(0xFF1E293B)),
                  decoration: _decoration("Qty NG", Icons.cancel),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: keteranganController,
                  maxLines: 2,
                  style: const TextStyle(color: Color(0xFF1E293B)),
                  decoration: _decoration("Keterangan", Icons.notes),
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(context);
                      await simpanData(existing: existing);
                    },
                    child: const Text(
                      "Simpan",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget detailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "$label : ",
              style: const TextStyle(
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
              text: value?.toString() ?? "-",
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  void showDetail(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            item['nama_barang'].toString(),
            style: const TextStyle(
              color: Color(0xFF1E293B),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                detailRow("Nama Operator", item['nama']),
                detailRow("Tipe", item['tipe']),
                detailRow("Jam", item['jam']),
                detailRow("Mesin", item['mesin']),
                detailRow("Target", item['target']),
                detailRow("Qty OK", item['qtyok']),
                detailRow("Qty NG", item['qtyng']),
                detailRow("Total", item['total']),
                detailRow("Keterangan", item['keterangan']),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                tampilkanForm(existing: item);
              },
              icon: const Icon(Icons.edit, color: Color(0xFF2563EB)),
              label: const Text(
                "Edit",
                style: TextStyle(color: Color(0xFF2563EB)),
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      backgroundColor: Colors.white,
                      title: const Text(
                        "Hapus Data",
                        style: TextStyle(color: Color(0xFF1E293B)),
                      ),
                      content: const Text(
                        "Yakin ingin menghapus data ini?",
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text("Batal"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            "Hapus",
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    );
                  },
                );

                if (confirm == true) {
                  await db.deleteInputProduksi(item['id']);
                  await loadData();
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Data berhasil dihapus")),
                    );
                  }
                }
              },
              icon: const Icon(Icons.delete, color: Colors.red),
              label: const Text("Hapus", style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Tutup",
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: isSearching
            ? TextField(
                controller: searchController,
                autofocus: true,
                style: const TextStyle(color: Color(0xFF1E293B)),
                decoration: const InputDecoration(
                  hintText: "Cari nama operator...",
                  hintStyle: TextStyle(color: Color(0xFF94A3B8)),
                  border: InputBorder.none,
                ),
                onChanged: searchDataProduksi,
              )
            : const Text(
                "Input Produksi",
                style: TextStyle(
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.bold,
                ),
              ),
        actions: [
          if (!isSearching)
            IconButton(
              icon: const Icon(Icons.search, color: Color(0xFF2563EB)),
              onPressed: () => setState(() => isSearching = true),
            ),
          if (isSearching)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () {
                setState(() => isSearching = false);
                searchController.clear();
                loadData();
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF2563EB)),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const Login()),
              );
            },
          ),
        ],
      ),
      body: dataList.isEmpty
          ? const Center(
              child: Text(
                "Belum ada data produksi",
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            )
          : RefreshIndicator(
              onRefresh: loadData,
              child: ListView.builder(
                itemCount: dataList.length,
                itemBuilder: (context, index) {
                  final item = dataList[index];
                  final qtyOk = (item['qtyok'] ?? 0) as int;
                  final target = (item['target'] ?? 0) as int;
                  final capai = target > 0 ? qtyOk / target : 0.0;

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => showDetail(item),
                    child: Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                        ),
                      ),
                      elevation: 2,
                      shadowColor: const Color(
                        0xFF2563EB,
                      ).withValues(alpha: 0.1),
                      child: ListTile(
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "${item['nama_barang']} (${item['tipe']})",
                                style: const TextStyle(
                                  color: Color(0xFF1E293B),
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: capai >= 1
                                    ? Colors.green
                                    : Colors.orange,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "${(capai * 100).clamp(0, 999).toStringAsFixed(0)}%",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          "${item['nama']} • ${item['mesin']} • ${item['jam']}",
                          style: const TextStyle(color: Color(0xFF64748B)),
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "OK: $qtyOk",
                              style: const TextStyle(color: Colors.green),
                            ),
                            Text(
                              "NG: ${item['qtyng']}",
                              style: const TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => tampilkanForm(),
        backgroundColor: const Color(0xFF2563EB),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

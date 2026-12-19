import 'package:flutter/material.dart';

void main() {
  runApp(const AplikasiCrudMahasiswa());
}

class AplikasiCrudMahasiswa extends StatelessWidget {
  const AplikasiCrudMahasiswa({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Data Mahasiswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D4ED8),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1D4ED8), width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
      home: const HalamanDaftarMahasiswa(),
    );
  }
}

/// Model data Mahasiswa
class Mahasiswa {
  final String id;
  final String nim;
  final String nama;
  final String jurusan;
  final int semester;
  final double ipk;

  const Mahasiswa({
    required this.id,
    required this.nim,
    required this.nama,
    required this.jurusan,
    required this.semester,
    required this.ipk,
  });

  Mahasiswa copyWith({
    String? id,
    String? nim,
    String? nama,
    String? jurusan,
    int? semester,
    double? ipk,
  }) {
    return Mahasiswa(
      id: id ?? this.id,
      nim: nim ?? this.nim,
      nama: nama ?? this.nama,
      jurusan: jurusan ?? this.jurusan,
      semester: semester ?? this.semester,
      ipk: ipk ?? this.ipk,
    );
  }
}

const List<String> daftarJurusan = [
  'Teknik Informatika',
  'Sistem Informasi',
  'Teknik Elektro',
  'Manajemen',
  'Akuntansi',
];

class HalamanDaftarMahasiswa extends StatefulWidget {
  const HalamanDaftarMahasiswa({super.key});

  @override
  State<HalamanDaftarMahasiswa> createState() => _HalamanDaftarMahasiswaState();
}

class _HalamanDaftarMahasiswaState extends State<HalamanDaftarMahasiswa> {
  final TextEditingController _searchController = TextEditingController();

  // Data awal (contoh) agar aplikasi langsung menampilkan data saat dibuka
  final List<Mahasiswa> _daftarMahasiswa = [
    const Mahasiswa(
      id: '1',
      nim: '230101001',
      nama: 'Budi Santoso',
      jurusan: 'Teknik Informatika',
      semester: 5,
      ipk: 3.72,
    ),
    const Mahasiswa(
      id: '2',
      nim: '230102014',
      nama: 'Siti Aisyah',
      jurusan: 'Sistem Informasi',
      semester: 5,
      ipk: 3.85,
    ),
    const Mahasiswa(
      id: '3',
      nim: '220103008',
      nama: 'Andi Pratama',
      jurusan: 'Teknik Elektro',
      semester: 7,
      ipk: 3.48,
    ),
    const Mahasiswa(
      id: '4',
      nim: '240201022',
      nama: 'Dewi Lestari',
      jurusan: 'Manajemen',
      semester: 3,
      ipk: 3.64,
    ),
  ];

  String _kataKunci = '';
  String _filterJurusan = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Mahasiswa> get _hasilFilter {
    final query = _kataKunci.trim().toLowerCase();
    return _daftarMahasiswa.where((m) {
      final cocokJurusan =
          _filterJurusan == 'Semua' || m.jurusan == _filterJurusan;
      final cocokPencarian =
          query.isEmpty ||
          m.nama.toLowerCase().contains(query) ||
          m.nim.toLowerCase().contains(query) ||
          m.jurusan.toLowerCase().contains(query);
      return cocokJurusan && cocokPencarian;
    }).toList();
  }

  double get _rataRataIpk {
    if (_daftarMahasiswa.isEmpty) return 0;
    final total = _daftarMahasiswa.fold<double>(0, (sum, m) => sum + m.ipk);
    return total / _daftarMahasiswa.length;
  }

  int get _jumlahJurusanAktif =>
      _daftarMahasiswa.map((m) => m.jurusan).toSet().length;

  // CREATE & UPDATE: Menampilkan form bottom sheet
  Future<void> _bukaFormMahasiswa({Mahasiswa? dataLama}) async {
    final hasil = await showModalBottomSheet<Mahasiswa>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _FormMahasiswaSheet(
        dataLama: dataLama,
        nimYangSudahAda: _daftarMahasiswa
            .where((m) => m.id != dataLama?.id)
            .map((m) => m.nim)
            .toSet(),
      ),
    );

    if (hasil == null) return;

    setState(() {
      if (dataLama == null) {
        // CREATE
        _daftarMahasiswa.insert(0, hasil);
      } else {
        // UPDATE
        final index = _daftarMahasiswa.indexWhere((m) => m.id == dataLama.id);
        if (index != -1) {
          _daftarMahasiswa[index] = hasil;
        }
      }
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            dataLama == null
                ? 'Data ${hasil.nama} berhasil ditambahkan'
                : 'Data ${hasil.nama} berhasil diperbarui',
          ),
        ),
      );
  }

  // DELETE: Konfirmasi hapus dengan fitur Undo
  Future<void> _konfirmasiHapus(Mahasiswa mahasiswa) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data'),
        content: Text(
          'Yakin ingin menghapus data "${mahasiswa.nama}" (${mahasiswa.nim})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (setuju != true) return;

    final indexAsli = _daftarMahasiswa.indexWhere((m) => m.id == mahasiswa.id);
    if (indexAsli == -1) return;

    setState(() {
      _daftarMahasiswa.removeAt(indexAsli);
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Data ${mahasiswa.nama} dihapus'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () {
              setState(() {
                final posisi = indexAsli.clamp(0, _daftarMahasiswa.length);
                _daftarMahasiswa.insert(posisi, mahasiswa);
              });
            },
          ),
        ),
      );
  }

  // READ Detail: Menampilkan detail lengkap mahasiswa
  void _tampilkanDetail(Mahasiswa mahasiswa) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Row(
                children: [
                  _AvatarInisial(nama: mahasiswa.nama, radius: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mahasiswa.nama,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NIM: ${mahasiswa.nim}',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 16),
              _BarisDetail(
                icon: Icons.school_outlined,
                label: 'Jurusan',
                nilai: mahasiswa.jurusan,
              ),
              const SizedBox(height: 12),
              _BarisDetail(
                icon: Icons.calendar_today_outlined,
                label: 'Semester',
                nilai: 'Semester ${mahasiswa.semester}',
              ),
              const SizedBox(height: 12),
              _BarisDetail(
                icon: Icons.grade_outlined,
                label: 'IPK',
                nilai: mahasiswa.ipk.toStringAsFixed(2),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _konfirmasiHapus(mahasiswa);
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.error,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _bukaFormMahasiswa(dataLama: mahasiswa);
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dataTampil = _hasilFilter;
    final pilihanFilter = ['Semua', ...daftarJurusan];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Mahasiswa',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
            Text(
              'Aplikasi CRUD Sederhana',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          if (_kataKunci.isNotEmpty || _filterJurusan != 'Semua')
            IconButton(
              tooltip: 'Reset Filter',
              icon: const Icon(Icons.filter_alt_off_outlined),
              onPressed: () {
                setState(() {
                  _searchController.clear();
                  _kataKunci = '';
                  _filterJurusan = 'Semua';
                });
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Kartu Ringkasan Statistik
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: _KartuStatistik(
                    label: 'Total',
                    nilai: '${_daftarMahasiswa.length}',
                    icon: Icons.people_outline,
                    warna: const Color(0xFF1D4ED8),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _KartuStatistik(
                    label: 'Rata IPK',
                    nilai: _rataRataIpk.toStringAsFixed(2),
                    icon: Icons.star_outline_rounded,
                    warna: const Color(0xFF047857),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _KartuStatistik(
                    label: 'Jurusan',
                    nilai: '$_jumlahJurusanAktif',
                    icon: Icons.school_outlined,
                    warna: const Color(0xFF7C3AED),
                  ),
                ),
              ],
            ),
          ),

          // Kolom Pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _kataKunci = value),
              decoration: InputDecoration(
                hintText: 'Cari nama, NIM, atau jurusan...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kataKunci.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _kataKunci = '');
                        },
                      ),
              ),
            ),
          ),

          // Filter Chip Jurusan
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: pilihanFilter.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final jurusan = pilihanFilter[index];
                final dipilih = _filterJurusan == jurusan;
                return ChoiceChip(
                  label: Text(jurusan),
                  selected: dipilih,
                  onSelected: (_) {
                    setState(() => _filterJurusan = jurusan);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Daftar Mahasiswa
          Expanded(
            child: dataTampil.isEmpty
                ? _TampilanKosong(
                    adaPencarian:
                        _kataKunci.isNotEmpty || _filterJurusan != 'Semua',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: dataTampil.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final m = dataTampil[index];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _tampilkanDetail(m),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                _AvatarInisial(nama: m.nama),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.nama,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${m.nim} • ${m.jurusan}',
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          _BadgeInfo(
                                            teks: 'Smt ${m.semester}',
                                            warna: const Color(0xFF1D4ED8),
                                          ),
                                          _BadgeInfo(
                                            teks:
                                                'IPK ${m.ipk.toStringAsFixed(2)}',
                                            warna: m.ipk >= 3.5
                                                ? const Color(0xFF047857)
                                                : const Color(0xFFB45309),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Aksi',
                                  onSelected: (aksi) {
                                    if (aksi == 'edit') {
                                      _bukaFormMahasiswa(dataLama: m);
                                    } else if (aksi == 'hapus') {
                                      _konfirmasiHapus(m);
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit_outlined, size: 18),
                                          SizedBox(width: 10),
                                          Text('Edit'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'hapus',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete_outline,
                                            size: 18,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Hapus',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaFormMahasiswa(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}

/// Form tambah / edit data mahasiswa dalam Bottom Sheet
class _FormMahasiswaSheet extends StatefulWidget {
  final Mahasiswa? dataLama;
  final Set<String> nimYangSudahAda;

  const _FormMahasiswaSheet({this.dataLama, required this.nimYangSudahAda});

  @override
  State<_FormMahasiswaSheet> createState() => _FormMahasiswaSheetState();
}

class _FormMahasiswaSheetState extends State<_FormMahasiswaSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nimController;
  late final TextEditingController _namaController;
  late final TextEditingController _semesterController;
  late final TextEditingController _ipkController;
  late String _jurusanTerpilih;

  bool get _modeEdit => widget.dataLama != null;

  @override
  void initState() {
    super.initState();
    final data = widget.dataLama;
    _nimController = TextEditingController(text: data?.nim ?? '');
    _namaController = TextEditingController(text: data?.nama ?? '');
    _semesterController = TextEditingController(
      text: data != null ? '${data.semester}' : '1',
    );
    _ipkController = TextEditingController(
      text: data != null ? data.ipk.toStringAsFixed(2) : '',
    );
    _jurusanTerpilih = data?.jurusan ?? daftarJurusan.first;
  }

  @override
  void dispose() {
    _nimController.dispose();
    _namaController.dispose();
    _semesterController.dispose();
    _ipkController.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    final ipkTeks = _ipkController.text.trim().replaceAll(',', '.');
    final mahasiswa = Mahasiswa(
      id: widget.dataLama?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      nim: _nimController.text.trim(),
      nama: _namaController.text.trim(),
      jurusan: _jurusanTerpilih,
      semester: int.parse(_semesterController.text.trim()),
      ipk: double.parse(ipkTeks),
    );

    Navigator.pop(context, mahasiswa);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Text(
                _modeEdit ? 'Edit Data Mahasiswa' : 'Tambah Data Mahasiswa',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nimController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  hintText: 'Contoh: 230101001',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (value) {
                  final nim = (value ?? '').trim();
                  if (nim.isEmpty) return 'NIM wajib diisi';
                  if (nim.length < 5) return 'NIM minimal 5 digit';
                  if (widget.nimYangSudahAda.contains(nim)) {
                    return 'NIM sudah terdaftar';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  hintText: 'Masukkan nama mahasiswa',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Nama wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _jurusanTerpilih,
                decoration: const InputDecoration(
                  labelText: 'Jurusan',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                items: daftarJurusan
                    .map(
                      (jurusan) => DropdownMenuItem(
                        value: jurusan,
                        child: Text(jurusan),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _jurusanTerpilih = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _semesterController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Semester',
                        hintText: '1 - 14',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      validator: (value) {
                        final angka = int.tryParse((value ?? '').trim());
                        if (angka == null || angka < 1 || angka > 14) {
                          return 'Isi 1 - 14';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _ipkController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _simpan(),
                      decoration: const InputDecoration(
                        labelText: 'IPK',
                        hintText: '0.00 - 4.00',
                        prefixIcon: Icon(Icons.grade_outlined),
                      ),
                      validator: (value) {
                        final teks = (value ?? '').trim().replaceAll(',', '.');
                        final angka = double.tryParse(teks);
                        if (angka == null || angka < 0 || angka > 4) {
                          return 'Isi 0.00 - 4.00';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _simpan,
                icon: Icon(_modeEdit ? Icons.save_outlined : Icons.add),
                label: Text(_modeEdit ? 'Simpan Perubahan' : 'Simpan Data'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuStatistik extends StatelessWidget {
  final String label;
  final String nilai;
  final IconData icon;
  final Color warna;

  const _KartuStatistik({
    required this.label,
    required this.nilai,
    required this.icon,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: warna),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nilai,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarInisial extends StatelessWidget {
  final String nama;
  final double radius;

  const _AvatarInisial({required this.nama, this.radius = 22});

  String get _inisial {
    final bagian = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (bagian.isEmpty) return '?';
    if (bagian.length == 1) return bagian.first[0].toUpperCase();
    return '${bagian[0][0]}${bagian[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme.primary;
    return CircleAvatar(
      radius: radius,
      backgroundColor: warna.withValues(alpha: 0.12),
      foregroundColor: warna,
      child: Text(
        _inisial,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: radius * 0.65),
      ),
    );
  }
}

class _BadgeInfo extends StatelessWidget {
  final String teks;
  final Color warna;

  const _BadgeInfo({required this.teks, required this.warna});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        teks,
        style: TextStyle(
          color: warna,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _BarisDetail extends StatelessWidget {
  final IconData icon;
  final String label;
  final String nilai;

  const _BarisDetail({
    required this.icon,
    required this.label,
    required this.nilai,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Text('$label:', style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            nilai,
            style: const TextStyle(fontWeight: FontWeight.w600),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _TampilanKosong extends StatelessWidget {
  final bool adaPencarian;

  const _TampilanKosong({required this.adaPencarian});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              adaPencarian ? Icons.search_off_rounded : Icons.inbox_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              adaPencarian
                  ? 'Data tidak ditemukan'
                  : 'Belum ada data mahasiswa',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              adaPencarian
                  ? 'Coba ubah kata kunci atau filter jurusan.'
                  : 'Tekan tombol "Tambah" untuk menambahkan data baru.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

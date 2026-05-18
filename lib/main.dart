import 'package:flutter/material.dart';

// --- 1. DATA MODEL ---
class Mahasiswa {
  final String nim;
  final String nama;
  final String jurusan;
  Mahasiswa({required this.nim, required this.nama, required this.jurusan});
}

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StudentApps Rijalul Afwan',
      home: MainWrapper(),
    ));

// --- 2. MAIN WRAPPER (TUGAS 4: LIFTING STATE UP) ---
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});
  @override
  _MainWrapperState createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  // Database sementara aplikasi disimpan di sini
  final List<Mahasiswa> _dataMahasiswa = [];

  void _simpanMahasiswa(Mahasiswa mhs) {
    setState(() => _dataMahasiswa.add(mhs));
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      daftar: _dataMahasiswa, 
      onTambah: _simpanMahasiswa
    );
  }
}

// --- 3. HOME SCREEN (DAFTAR MAHASISWA) ---
class HomeScreen extends StatelessWidget {
  final List<Mahasiswa> daftar;
  final Function(Mahasiswa) onTambah;

  const HomeScreen({super.key, required this.daftar, required this.onTambah});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudentApps - Rijalul Afwan'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: daftar.isEmpty
          ? const Center(child: Text('Belum ada data mahasiswa.'))
          : ListView.builder(
              itemCount: daftar.length,
              itemBuilder: (context, i) => ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(daftar[i].nama),
                subtitle: Text('NIM: ${daftar[i].nim}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                // TUGAS 3: NAVIGASI KE DETAIL
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (context) => DetailScreen(mhs: daftar[i]))),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () => Navigator.push(context, MaterialPageRoute(
          builder: (context) => FormScreen(onSubmit: onTambah))),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// --- 4. FORM SCREEN (TUGAS 1 & 2: VALIDASI & DROPDOWN) ---
class FormScreen extends StatefulWidget {
  final Function(Mahasiswa) onSubmit;
  const FormScreen({super.key, required this.onSubmit});

  @override
  _FormScreenState createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nimC = TextEditingController();
  final _namaC = TextEditingController();
  String? _jurusanDipilih;

  // Daftar Jurusan
  final List<String> _listJurusan = [
    'Teknik Informatika', 
    'Sistem Informasi', 
    'Manajemen Informatika'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Mahasiswa')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // TUGAS 1: VALIDASI NIM (NUMERIC ONLY)
            TextFormField(
              controller: _nimC,
              decoration: const InputDecoration(
                labelText: 'NIM',
                hintText: 'Masukkan angka saja',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'NIM wajib diisi!';
                if (RegExp(r'[^0-9]').hasMatch(v)) return 'NIM harus berupa angka!';
                return null;
              },
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _namaC,
              decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Nama wajib diisi!' : null,
            ),
            const SizedBox(height: 15),
            // TUGAS 2: DROPDOWN JURUSAN
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Pilih Jurusan', border: OutlineInputBorder()),
              value: _jurusanDipilih,
              items: _listJurusan.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
              onChanged: (v) => setState(() => _jurusanDipilih = v),
              validator: (v) => v == null ? 'Silakan pilih jurusan!' : null,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                padding: const EdgeInsets.symmetric(vertical: 15)
              ),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  widget.onSubmit(Mahasiswa(
                    nim: _nimC.text, 
                    nama: _namaC.text, 
                    jurusan: _jurusanDipilih!
                  ));
                  Navigator.pop(context);
                }
              },
              child: const Text('SIMPAN DATA', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 5. DETAIL SCREEN (TUGAS 3: HALAMAN DETAIL) ---
class DetailScreen extends StatelessWidget {
  final Mahasiswa mhs;
  const DetailScreen({super.key, required this.mhs});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Mahasiswa')),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
            const SizedBox(height: 20),
            Text(mhs.nama, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Divider(),
            Text('NIM: ${mhs.nim}', style: const TextStyle(fontSize: 18)),
            Text('Jurusan: ${mhs.jurusan}', style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

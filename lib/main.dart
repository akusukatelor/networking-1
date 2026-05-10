import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(ModNetworking());
}

class ModNetworking extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tutorial 5.1 - Networking',
      theme: ThemeData(
        primarySwatch: Colors.green, // Tema utama hijau sesuai materi
        useMaterial3: true,
      ),
      home: MyHome(),
    );
  }
}

class MyHome extends StatefulWidget {
  @override
  _MyHomeState createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
  // List untuk menampung data hasil parsing JSON
  List data = [];

  // Fungsi Asinkron untuk mengambil data dari server (API)
  Future<void> ambilData() async {
    // URL API USGS dengan limit 20 data terbaru
    var url = "https://earthquake.usgs.gov/fdsnws/event/1/query?format=geojson&starttime=2024-01-01&endtime=2024-01-02&limit=20";
    
    try {
      // Melakukan HTTP GET request
      var response = await http.get(Uri.parse(url));

      // Mengecek jika request berhasil (status code 200)
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        var features = decodeData['features'];

        // Memperbarui state agar UI di-render ulang dengan data baru
        setState(() {
          data = features.map((feature) {
            return {
              'desc': feature['properties']['title'],
              'type': feature['properties']['type'],
            };
          }).toList();
        });
      } else {
        print("Gagal mengambil data. Status code: ${response.statusCode}");
      }
    } catch (e) {
      print("Terjadi kesalahan: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    // Menjalankan fungsi ambilData saat widget pertama kali dibuat
    ambilData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Daftar Gempa Bumi",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: data.isEmpty
          ? Center(child: CircularProgressIndicator()) // Tampilkan loading jika data masih kosong
          : ListView.builder(
              itemCount: data.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      child: Icon(Icons.waves, color: Colors.white),
                    ),
                    title: Text(
                      data[index]['desc'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      "Kategori: ${data[index]['type']}",
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    trailing: Icon(Icons.chevron_right, color: Colors.green),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: ambilData, 
        child: Icon(Icons.refresh),
        backgroundColor: Colors.green,
      ),
    );
  }
}
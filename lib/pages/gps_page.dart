import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class GpsPage extends StatefulWidget {
  const GpsPage({super.key});

  @override
  State<GpsPage> createState() => _GpsPageState();
}

class _GpsPageState extends State<GpsPage> {
  String hasil = 'Mendeteksi lokasi...';
  bool _sedangMemuat = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ambilLokasi());
  }

  Future<void> ambilLokasi() async {
    setState(() { hasil = 'Mendeteksi lokasi...'; _sedangMemuat = true; });

    try {
      bool aktif = await Geolocator.isLocationServiceEnabled();
      if (!aktif) {
        setState(() { hasil = 'GPS belum aktif.'; _sedangMemuat = false; });
        return;
      }

      LocationPermission izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) izin = await Geolocator.requestPermission();
      if (izin == LocationPermission.denied || izin == LocationPermission.deniedForever) {
        setState(() { hasil = 'Izin lokasi ditolak.'; _sedangMemuat = false; });
        return;
      }

      Position posisi = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
      );

      setState(() {
        hasil = '📍 Lokasi:\nLat: ${posisi.latitude}\nLong: ${posisi.longitude}\nAkurasi: ${posisi.accuracy.toStringAsFixed(1)}m';
        _sedangMemuat = false;
      });
    } catch (e) {
      setState(() { hasil = 'Gagal mengambil lokasi:\n$e'; _sedangMemuat = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_sedangMemuat ? Icons.location_searching : Icons.location_on, size: 100, color: Colors.red),
          const SizedBox(height: 20),
          Container(
            width: 320, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
            child: Text(hasil, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
          ),
          const SizedBox(height: 20),
          _sedangMemuat ? const CircularProgressIndicator() : ElevatedButton.icon(
            onPressed: ambilLokasi, icon: const Icon(Icons.refresh), label: const Text('Refresh Lokasi'),
          ),
        ],
      ),
    );
  }
}
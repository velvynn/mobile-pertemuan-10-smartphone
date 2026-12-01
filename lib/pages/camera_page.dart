import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  File? _fotoTersimpan;
  bool _sedangMemproses = false;

  @override
  void initState() {
    super.initState();
    _inisialisasiKamera();
  }

  Future<void> _inisialisasiKamera() async {
    try {
      _cameras = await availableCameras();
      
      if (_cameras == null || _cameras!.isEmpty) {
        debugPrint('Tidak ada kamera yang terdeteksi');
        return;
      }

      _controller = CameraController(
        _cameras!.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error inisialisasi kamera: $e');
    }
  }

  Future<void> _ambilFoto() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    
    setState(() => _sedangMemproses = true);

    try {
      final XFile foto = await _controller!.takePicture();
      
      final folder = await getApplicationDocumentsDirectory();
      final pathBaru = '${folder.path}/foto_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final File fileBaru = File(pathBaru);
      await fileBaru.writeAsBytes(await foto.readAsBytes());

      setState(() {
        _fotoTersimpan = fileBaru;
        _sedangMemproses = false;
      });
    } catch (e) {
      debugPrint('Error ambil foto: $e');
      setState(() => _sedangMemproses = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: _tampilkanPreview(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20, top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (_fotoTersimpan != null)
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _fotoTersimpan = null;
                    });
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Ambil Ulang'),
                ),
              
              if (_fotoTersimpan == null && _isCameraInitialized)
                GestureDetector(
                  onTap: _sedangMemproses ? null : _ambilFoto,
                  child: Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.blue, width: 4),
                      color: Colors.white,
                    ),
                    child: _sedangMemproses
                        ? const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.camera_alt, color: Colors.blue, size: 30),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tampilkanPreview() {
    if (!_isCameraInitialized || _controller == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 10),
            Text('Menyiapkan Kamera...', style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    if (_fotoTersimpan != null) {
      // MENGGUNAKAN IMAGE.MEMORY AGAR BISA JALAN DI WEB
      return FutureBuilder<Uint8List>(
        future: _fotoTersimpan!.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
          if (snapshot.hasData) {
            return Image.memory(
              snapshot.data!,
              fit: BoxFit.contain, 
              width: double.infinity
            );
          }
          return const Center(child: Text('Gagal memuat gambar', style: TextStyle(color: Colors.white)));
        },
      );
    }

    return CameraPreview(_controller!);
  }
}
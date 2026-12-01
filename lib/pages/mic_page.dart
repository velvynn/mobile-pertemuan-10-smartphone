import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class MicPage extends StatefulWidget {
  const MicPage({super.key});

  @override
  State<MicPage> createState() => _MicPageState();
}

class _MicPageState extends State<MicPage> {
  final AudioRecorder recorder = AudioRecorder();
  bool sedangMerekam = false;
  String status = 'Siap merekam suara.';

  Future<void> mulaiRekam() async {
    final izin = await recorder.hasPermission();
    if (!izin) { setState(() => status = 'Izin mikrofon tidak diberikan.'); return; }

    final folder = await getApplicationDocumentsDirectory();
    final path = '${folder.path}/rekaman_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await recorder.start(const RecordConfig(), path: path);
    setState(() { sedangMerekam = true; status = '🔴 Sedang merekam...'; });
  }

  Future<void> berhentiRekam() async {
    final path = await recorder.stop();
    setState(() {
      sedangMerekam = false;
      status = path == null ? 'Rekaman tidak tersedia.' : '✅ Rekaman disimpan:\n$path';
    });
  }

  @override
  void dispose() {
    recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(sedangMerekam ? Icons.mic : Icons.mic_none, size: 100, color: sedangMerekam ? Colors.red : Colors.blue),
          const SizedBox(height: 20),
          Container(
            width: 320, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
            child: Text(status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: sedangMerekam ? berhentiRekam : mulaiRekam,
            icon: Icon(sedangMerekam ? Icons.stop : Icons.play_arrow),
            label: Text(sedangMerekam ? 'Berhenti Merekam' : 'Mulai Merekam'),
            style: ElevatedButton.styleFrom(
              backgroundColor: sedangMerekam ? Colors.red : Colors.blue, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}
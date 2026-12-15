import 'package:flutter/material.dart';
import 'ai_service.dart';
import 'video_editor.dart';

void main() => runApp(const TikTokEditorApp());

class TikTokEditorApp extends StatelessWidget {
  const TikTokEditorApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TikTok Editor',
      theme: ThemeData(primarySwatch: Colors.pink),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _status = 'Prêt';
  String? _resultPath;

  Future<void> _pickAndAnalyze() async {
    setState(() => _status = 'Sélection de la vidéo...');
    final path = await VideoEditor.pickVideo();
    if (path == null) {
      setState(() => _status = 'Annulé');
      return;
    }
    setState(() => _status = 'Analyse IA en cours...');
    try {
      final plan = await AiService.analyzeVideo(path);
      setState(() => _status = 'Application des effets...');
      final out = await VideoEditor.applyPlan(path, plan);
      setState(() {
        _resultPath = out;
        _status = 'Terminé !';
      });
    } catch (e) {
      setState(() => _status = 'Erreur : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TikTok Editor')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.video_library, size: 80, color: Colors.pink),
              const SizedBox(height: 24),
              Text(_status, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _pickAndAnalyze,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Choisir une vidéo'),
              ),
              if (_resultPath != null) ...[
                const SizedBox(height: 16),
                Text('Vidéo générée :\n$_resultPath', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

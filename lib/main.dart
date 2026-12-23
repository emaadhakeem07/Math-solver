import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'solver.dart';

void main() => runApp(const MaterialApp(home: HomePage()));

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final _controller = TextEditingController();
  File? _image;
  String _answer = '';

  Future<void> _scan(ImageSource source) async {
    try {
      final photo = await ImagePicker().pickImage(source: source);
      if (photo == null) return;

      setState(() {
        _image = File(photo.path);
        _answer = 'Reading...';
      });

      final result = await _recognizer.processImage(
        InputImage.fromFilePath(photo.path),
      );

      var found = '';
      for (final block in result.blocks) {
        for (final line in block.lines) {
          if (found.isEmpty && line.text.contains(RegExp(r'[0-9]')) && line.text.contains(RegExp(r'[+\-*/=×÷^−–]'))) {
            found = line.text;
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _controller.text = clean(found);
        _answer = found.isEmpty ? 'No maths found: ${result.text}' : solve(found);
      });
    } catch (e) {
      debugPrint('SCAN ERROR: $e');
      if (mounted) setState(() => _answer = 'Error: $e');
    }
  }

  @override
  void dispose() {
    _recognizer.close();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Math Solver')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_image != null) Image.file(_image!, height: 250),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Detected (edit if wrong)',
              border: OutlineInputBorder(),
            ),
            onChanged: (text) => setState(() => _answer = solve(text)),
          ),
          const SizedBox(height: 16),
          Text(_answer,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _scan(ImageSource.camera),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Take photo'),
          ),
          TextButton(
            onPressed: () => _scan(ImageSource.gallery),
            child: const Text('Pick from gallery'),
          ),
        ],
      ),
    );
  }
}
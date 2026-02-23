import 'dart:io';
import 'package:project_sign/services/detection_services.dart';
import 'package:project_sign/utils/labels.dart';
import 'package:project_sign/widget/bounding_box.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<DetectionScreen> {
  final DetectionService _service = DetectionService();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  List<Map<String, dynamic>> _detections = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _service.loadModel();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() {
      _selectedImage = File(picked.path);
      _detections = [];
      _isLoading = true;
    });

    final results = await _service.detect(picked.path);

    setState(() {
      _detections = results;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign Language Detection")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _pickImage,
              child: const Text("Pilih Gambar"),
            ),
            const SizedBox(height: 20),
            if (_selectedImage != null)
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        Center(
                          child: Image.file(
                            _selectedImage!,
                            fit: BoxFit.contain,
                          ),
                        ),
                        CustomPaint(
                          size: Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          ),
                          painter: BoundingBoxPainter(
                            _detections,
                            labels,
                            _selectedImage!,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            const SizedBox(height: 20),
            if (_isLoading) const CircularProgressIndicator(),
            if (!_isLoading && _detections.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: _detections.length,
                  itemBuilder: (context, index) {
                    final detection = _detections[index];
                    final label = labels[detection["classIndex"]];
                    final confidence =
                        (detection["confidence"] * 100).toStringAsFixed(2);

                    return ListTile(
                      title: Text(label),
                      subtitle: Text("Confidence: $confidence%"),
                    );
                  },
                ),
              ),
            if (!_isLoading && _detections.isEmpty && _selectedImage != null)
              const Text("Tidak ada objek terdeteksi"),
          ],
        ),
      ),
    );
  }
}

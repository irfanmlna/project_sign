import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class BoundingBoxPainter extends CustomPainter {
  final List<Map<String, dynamic>> detections;
  final List<String> labels;
  final File imageFile;

  BoundingBoxPainter(this.detections, this.labels, this.imageFile);

  @override
  void paint(Canvas canvas, Size size) {
    final bytes = imageFile.readAsBytesSync();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return;

    double imageW = decoded.width.toDouble();
    double imageH = decoded.height.toDouble();

    // 🔥 Hitung scale seperti BoxFit.contain
    double scale = (size.width / imageW)
        .clamp(0, size.height / imageH);

    double scaledW = imageW * scale;
    double scaledH = imageH * scale;

    double dx = (size.width - scaledW) / 2;
    double dy = (size.height - scaledH) / 2;

    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (var det in detections) {
      final box = det["box"];
      final confidence = det["confidence"];
      final label = labels[det["classIndex"]];

      double x1 = box[0] * scale + dx;
      double y1 = box[1] * scale + dy;
      double x2 = box[2] * scale + dx;
      double y2 = box[3] * scale + dy;

      Rect rect = Rect.fromLTRB(x1, y1, x2, y2);
      canvas.drawRect(rect, paint);

      final textPainter = TextPainter(
        text: TextSpan(
          text:
              "$label ${(confidence * 100).toStringAsFixed(1)}%",
          style: const TextStyle(
            color: Colors.red,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();
      textPainter.paint(canvas, Offset(x1, y1 - 20));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
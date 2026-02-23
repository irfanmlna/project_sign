import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class DetectionService {
  Interpreter? _interpreter;
  int inputSize = 320;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/model_isyarat.tflite',
      options: InterpreterOptions()..threads = 4,
    );

    print("Model loaded");
    print("Input shape: ${_interpreter!.getInputTensor(0).shape}");
    print("Output shape: ${_interpreter!.getOutputTensor(0).shape}");
  }

  double sigmoid(double x) {
    return 1 / (1 + math.exp(-x));
  }

  Future<List<Map<String, dynamic>>> detect(String imagePath) async {
    final bytes = File(imagePath).readAsBytesSync();
    img.Image? original = img.decodeImage(bytes);
    if (original == null) return [];

    int originalW = original.width;
    int originalH = original.height;

    img.Image resized =
        img.copyResize(original, width: inputSize, height: inputSize);

    var input = List.generate(
      1,
      (_) => List.generate(
        inputSize,
        (y) => List.generate(
          inputSize,
          (x) {
            final pixel = resized.getPixel(x, y);
            return [
              pixel.r / 255.0,
              pixel.g / 255.0,
              pixel.b / 255.0,
            ];
          },
        ),
      ),
    );

    var output = List.generate(
      1,
      (_) => List.generate(
        10,
        (_) => List.filled(2100, 0.0),
      ),
    );

    _interpreter!.run(input, output);

    final result = output[0];

    // 🔥 DEBUG PRINT DI SINI
    print("Raw objectness sample: ${result[4][0]}");
    print("Raw x sample: ${result[0][0]}");

    int numClasses = 5;
    int numDetections = 2100;

    List<Map<String, dynamic>> detections = [];

    for (int i = 0; i < numDetections; i++) {
      double objectness = sigmoid(result[4][i]);
      if (objectness < 0.15) continue;

      int classIndex = 0;
      double maxClassScore = 0;

      for (int c = 0; c < numClasses; c++) {
        double classScore = sigmoid(result[5 + c][i]);
        if (classScore > maxClassScore) {
          maxClassScore = classScore;
          classIndex = c;
        }
      }

      double confidence = objectness * maxClassScore;
      if (confidence < 0.15) continue;

      // 🔥 BBOX TANPA SIGMOID (sementara untuk debug)
      double x = result[0][i] * inputSize;
      double y = result[1][i] * inputSize;
      double w = result[2][i] * inputSize;
      double h = result[3][i] * inputSize;

      double x1 = (x - w / 2) * (originalW / inputSize);
      double y1 = (y - h / 2) * (originalH / inputSize);
      double x2 = (x + w / 2) * (originalW / inputSize);
      double y2 = (y + h / 2) * (originalH / inputSize);

      detections.add({
        "confidence": confidence,
        "classIndex": classIndex,
        "box": [x1, y1, x2, y2],
      });
    }

    detections.sort((a, b) => b["confidence"].compareTo(a["confidence"]));

    print("Detections found: ${detections.length}");

    if (detections.isEmpty) return [];

    return [detections.first];
  }

  void dispose() {
    _interpreter?.close();
  }
}

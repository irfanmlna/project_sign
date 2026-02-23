// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:image/image.dart' as img;
// import 'package:project_sign/screens/history_screen.dart';
// import 'package:tflite_flutter/tflite_flutter.dart';

// class TranslationScreen extends StatefulWidget {
//   const TranslationScreen({super.key});

//   @override
//   State<TranslationScreen> createState() => _TranslationScreenState();
// }

// class _TranslationScreenState extends State<TranslationScreen> {
//   late CameraController _cameraController;
//   late Interpreter _interpreter;

//   bool _isDetecting = false;
//   bool _isCameraInitialized = false;

//   final int inputSize = 640;
//   List<String> labels = [];
//   List<Detection> detections = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadModel();
//     _loadLabels();
//     _initCamera();
//   }

//   Future<void> _loadModel() async {
//     print("LOADING MODEL...");

//     try {
//       _interpreter = await Interpreter.fromAsset("assets/best_float16.tflite");

//       print("MODEL LOADED ✅");
//       print("INPUT: ${_interpreter.getInputTensor(0).shape}");
//       print("OUTPUT: ${_interpreter.getOutputTensor(0).shape}");
//     } catch (e) {
//       print("MODEL LOAD ERROR ❌: $e");
//     }
//   }

//   Future<void> _loadLabels() async {
//     final data =
//         await DefaultAssetBundle.of(context).loadString("assets/labels.txt");
//     labels = data.split('\n');
//   }

//   Future<void> _initCamera() async {
//     final cameras = await availableCameras();
//     _cameraController = CameraController(cameras[0], ResolutionPreset.medium,
//         enableAudio: false);
//     await _cameraController.initialize();

//     _cameraController.startImageStream((image) {
//       if (!_isDetecting) {
//         _isDetecting = true;
//         _runModel(image);
//       }
//     });

//     setState(() => _isCameraInitialized = true);
//   }

//   Future<void> _runModel(CameraImage cameraImage) async {
//     print("DETECTION FUNCTION CALLED");
//     img.Image rgbImage = _convertYUV420(cameraImage);
//     img.Image resized =
//         img.copyResize(rgbImage, width: inputSize, height: inputSize);

//     var input = List.generate(
//       1,
//       (_) => List.generate(
//         inputSize,
//         (y) => List.generate(
//           inputSize,
//           (x) {
//             final pixel = resized.getPixel(x, y);
//             final r = pixel.r.toDouble();
//             final g = pixel.g.toDouble();
//             final b = pixel.b.toDouble();

//             return [
//               r / 255.0,
//               g / 255.0,
//               b / 255.0,
//             ];
//           },
//         ),
//       ),
//     );

//     var output = List.filled(1 * 10 * 8400, 0.0).reshape([1, 10, 8400]);

//     print("BEFORE RUN");

//     try {
//       _interpreter.run(input, output);
//       print("AFTER RUN");
//     } catch (e, stack) {
//       print("RUN ERROR ❌: $e");
//       print(stack);
//     }

//     print("First box cx: ${output[0][0][0]}");
//     print("First box cy: ${output[0][1][0]}");
//     print("First box w : ${output[0][2][0]}");
//     print("First box h : ${output[0][3][0]}");

//     print("Class Hello prob: ${output[0][4][0]}");
//     print("Class IloveYou prob: ${output[0][5][0]}");

//     detections = _decodeYOLO(output[0]);
//     print("Detections: ${detections.length}");

//     setState(() {});
//     _isDetecting = false;
//   }

//   List<Detection> _decodeYOLO(List<List<List<double>>> output) {
//     List<Detection> results = [];

//     final int channels = output[0].length; // 10
//     final int boxes = output[0][0].length; // 8400
//     final int numClasses = channels - 5;

//     for (int i = 0; i < boxes; i++) {
//       double objConf = output[0][4][i];
//       if (objConf < 0.3) continue;

//       int classIndex = 0;
//       double maxClass = 0;

//       for (int c = 0; c < numClasses; c++) {
//         double clsScore = output[0][5 + c][i];
//         if (clsScore > maxClass) {
//           maxClass = clsScore;
//           classIndex = c;
//         }
//       }

//       double score = objConf * maxClass;
//       if (score < 0.000001) continue;

//       double cx = output[0][0][i];
//       double cy = output[0][1][i];
//       double w = output[0][2][i];
//       double h = output[0][3][i];

//       results.add(
//         Detection(cx, cy, w, h, labels[classIndex], score),
//       );
//     }

//     return results;
//   }

//   img.Image _convertYUV420(CameraImage image) {
//     final width = image.width;
//     final height = image.height;
//     final img.Image imgImage = img.Image(width: width, height: height);

//     final plane0 = image.planes[0];
//     final plane1 = image.planes[1];
//     final plane2 = image.planes[2];

//     for (int y = 0; y < height; y++) {
//       for (int x = 0; x < width; x++) {
//         final uvIndex = (x ~/ 2) + (y ~/ 2) * plane1.bytesPerRow;
//         final index = y * plane0.bytesPerRow + x;

//         final yp = plane0.bytes[index];
//         final up = plane1.bytes[uvIndex];
//         final vp = plane2.bytes[uvIndex];

//         int r = (yp + vp * 1436 / 1024 - 179).round();
//         int g =
//             (yp - up * 46549 / 131072 + 44 - vp * 93604 / 131072 + 91).round();
//         int b = (yp + up * 1814 / 1024 - 227).round();

//         imgImage.setPixel(
//           x,
//           y,
//           img.ColorRgb8(
//             r.clamp(0, 255),
//             g.clamp(0, 255),
//             b.clamp(0, 255),
//           ),
//         );
//       }
//     }
//     return imgImage;
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!_isCameraInitialized) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }

//     return Scaffold(
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         elevation: 0,
//         backgroundColor: const Color(0xFF2F3551),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//         title: const Text(
//           'Sign Translation',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.history, color: Colors.white),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => const HistoryScreen(),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           CameraPreview(_cameraController),
//           CustomPaint(
//             painter: BoxPainter(detections),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _cameraController.dispose();
//     _interpreter.close();
//     super.dispose();
//   }
// }

// class Detection {
//   final double x, y, w, h;
//   final String label;
//   final double score;

//   Detection(this.x, this.y, this.w, this.h, this.label, this.score);
// }

// class BoxPainter extends CustomPainter {
//   final List<Detection> detections;
//   BoxPainter(this.detections);

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = Colors.green
//       ..strokeWidth = 3
//       ..style = PaintingStyle.stroke;

//     for (var d in detections) {
//       final rect = Rect.fromLTWH(
//         d.x * size.width,
//         d.y * size.height,
//         d.w * size.width,
//         d.h * size.height,
//       );
//       canvas.drawRect(rect, paint);

//       final textPainter = TextPainter(
//         text: TextSpan(
//           text: "${d.label} ${(d.score * 100).toStringAsFixed(1)}%",
//           style: const TextStyle(color: Colors.green, fontSize: 16),
//         ),
//         textDirection: TextDirection.ltr,
//       )..layout();

//       textPainter.paint(canvas, rect.topLeft);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }

// // import 'dart:typed_data';
// // import 'package:camera/camera.dart';
// // import 'package:flutter/material.dart';
// // import 'package:tflite_flutter/tflite_flutter.dart';

// // class TranslationScreen extends StatefulWidget {
// //   const TranslationScreen({super.key});

// //   @override
// //   State<TranslationScreen> createState() => _TranslationScreenState();
// // }

// // class _TranslationScreenState extends State<TranslationScreen> {
// //   late CameraController _cameraController;
// //   late Interpreter _interpreter;

// //   bool _isCameraInitialized = false;
// //   bool _isDetecting = false;

// //   final int inputSize = 640; // Smaller = faster
// //   final int frameSkip = 5;
// //   int frameCount = 0;

// //   List<String> labels = ["Hello", "I Love You"]; // Change to your labels
// //   List<Detection> detections = [];

// //   @override
// //   void initState() {
// //     super.initState();
// //     _initialize();
// //   }

// //   Future<void> _initialize() async {
// //     await _loadModel();
// //     await _initCamera();
// //   }

// //   Future<void> _loadModel() async {
// //     _interpreter = await Interpreter.fromAsset(
// //       "assets/best_float16.tflite",
// //       options: InterpreterOptions()..threads = 4,
// //     );

// //     print("INPUT: ${_interpreter.getInputTensor(0).shape}");
// //     print("OUTPUT: ${_interpreter.getOutputTensor(0).shape}");
// //   }

// //   Future<void> _initCamera() async {
// //     final cameras = await availableCameras();

// //     _cameraController = CameraController(
// //       cameras[0],
// //       ResolutionPreset.medium,
// //       enableAudio: false,
// //     );

// //     await _cameraController.initialize();

// //     _cameraController.startImageStream((image) {
// //       if (_isDetecting) return;

// //       frameCount++;
// //       if (frameCount % frameSkip != 0) return;

// //       _isDetecting = true;

// //       Future.microtask(() async {
// //         await _runModel(image);
// //       });
// //     });

// //     setState(() => _isCameraInitialized = true);
// //   }

// //   Future<void> _runModel(CameraImage image) async {
// //     try {
// //       final input = _preprocess(image);

// //       final outputShape = _interpreter.getOutputTensor(0).shape;
// //       final int numDetections = outputShape[1]; // 300

// //       var output = List.generate(
// //         1,
// //         (_) => List.generate(
// //           numDetections,
// //           (_) => List.filled(6, 0.0),
// //         ),
// //       );

// //       _interpreter.run(
// //         input.reshape([1, inputSize, inputSize, 3]),
// //         output,
// //       );

// //       List<Detection> results = [];

// //       for (var det in output[0]) {
// //         double score = det[4];
// //         if (score < 0.4) continue;

// //         double x1 = det[0];
// //         double y1 = det[1];
// //         double x2 = det[2];
// //         double y2 = det[3];
// //         int classId = det[5].toInt();

// //         results.add(
// //           Detection(
// //             x1,
// //             y1,
// //             x2 - x1,
// //             y2 - y1,
// //             labels[classId],
// //             score,
// //           ),
// //         );
// //       }

// //       if (mounted) {
// //         setState(() => detections = results);
// //       }
// //     } catch (e) {
// //       print("ERROR: $e");
// //     }

// //     _isDetecting = false;
// //   }

// //   /// Very fast grayscale preprocessing
// //   Float32List _preprocess(CameraImage image) {
// //     final Float32List input = Float32List(inputSize * inputSize * 3);

// //     final plane = image.planes[0];

// //     int pixelIndex = 0;

// //     for (int i = 0; i < inputSize * inputSize; i++) {
// //       double value = plane.bytes[i % plane.bytes.length] / 255.0;

// //       input[pixelIndex++] = value;
// //       input[pixelIndex++] = value;
// //       input[pixelIndex++] = value;
// //     }

// //     return input;
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (!_isCameraInitialized) {
// //       return const Scaffold(
// //         body: Center(child: CircularProgressIndicator()),
// //       );
// //     }

// //     return Scaffold(
// //       appBar: AppBar(title: const Text("YOLO Sign Detection")),
// //       body: Stack(
// //         children: [
// //           CameraPreview(_cameraController),
// //           Positioned.fill(
// //             child: CustomPaint(
// //               painter: BoxPainter(detections),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     _cameraController.dispose();
// //     _interpreter.close();
// //     super.dispose();
// //   }
// // }

// // class Detection {
// //   final double x, y, w, h;
// //   final String label;
// //   final double score;

// //   Detection(this.x, this.y, this.w, this.h, this.label, this.score);
// // }

// // class BoxPainter extends CustomPainter {
// //   final List<Detection> detections;

// //   BoxPainter(this.detections);

// //   @override
// //   void paint(Canvas canvas, Size size) {
// //     final paint = Paint()
// //       ..color = Colors.green
// //       ..strokeWidth = 3
// //       ..style = PaintingStyle.stroke;

// //     for (var d in detections) {
// //       final rect = Rect.fromLTRB(
// //         d.x * size.width,
// //         d.y * size.height,
// //         (d.x + d.w) * size.width,
// //         (d.y + d.h) * size.height,
// //       );

// //       canvas.drawRect(rect, paint);

// //       final textPainter = TextPainter(
// //         text: TextSpan(
// //           text: "${d.label} ${(d.score * 100).toStringAsFixed(1)}%",
// //           style: const TextStyle(
// //             color: Colors.green,
// //             fontSize: 16,
// //             fontWeight: FontWeight.bold,
// //           ),
// //         ),
// //         textDirection: TextDirection.ltr,
// //       )..layout();

// //       textPainter.paint(canvas, rect.topLeft);
// //     }
// //   }

// //   @override
// //   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// // }

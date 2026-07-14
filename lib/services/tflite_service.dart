// lib/services/tflite_service.dart
//
// Uses tflite_flutter: ^0.12.0
// This version works on Windows WITHOUT any setup scripts or manual downloads.
// The native library is downloaded automatically during "flutter pub get".
//
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteService {
  Interpreter? _medicinalInterpreter;
  Interpreter? _diseaseInterpreter;

  static const List<String> medicinalClasses = [
    'Aloevera', 'Amla', 'Amruta_Balli', 'Ashwagandha', 'Castor',
    'Doddapatre', 'Hibiscus', 'Honge', 'Mango', 'Neem',
    'Pappaya', 'Raktachandini', 'Tulasi',
  ];

  static const List<String> diseaseClasses = [
    'Apple___Black_rot', 'Apple___Cedar_apple_rust', 'Apple___healthy',
    'Cherry_(including_sour)___Powdery_mildew',
    'Cherry_(including_sour)___healthy',
    'Corn_(maize)___Common_rust_', 'Corn_(maize)___Northern_Leaf_Blight',
    'Corn_(maize)___healthy', 'Grape___Black_rot',
    'Grape___Leaf_blight_(Isariopsis_Leaf_Spot)', 'Grape___healthy',
    'Orange___Haunglongbing_(Citrus_greening)', 'Peach___Bacterial_spot',
    'Peach___healthy', 'Pepper,_bell___Bacterial_spot',
    'Pepper,_bell___healthy', 'Potato___Early_blight',
    'Potato___Late_blight', 'Potato___healthy',
    'Strawberry___Leaf_scorch', 'Strawberry___healthy',
    'Tomato___Bacterial_spot', 'Tomato___Early_blight',
    'Tomato___healthy',
  ];

  // ── Load interpreters ───────────────────────────────────────────────────

  Future<void> _ensureMedicinal() async {
    if (_medicinalInterpreter != null) return;
    _medicinalInterpreter = await Interpreter.fromAsset(
      'assets/models/medicinal_best_model.tflite',
    );
  }

  Future<void> _ensureDisease() async {
    if (_diseaseInterpreter != null) return;
    _diseaseInterpreter = await Interpreter.fromAsset(
      'assets/models/leaf_disease_model.tflite',
    );
  }

  // ── Image preprocessing ─────────────────────────────────────────────────
  // Resize to 224x224, normalize 0.0-1.0, return [1][224][224][3]

  List<List<List<List<double>>>> _preprocess(File imageFile) {
    final bytes = imageFile.readAsBytesSync();
    img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('Cannot decode image.');
    final resized = img.copyResize(decoded, width: 224, height: 224);

    return List.generate(1, (_) =>
      List.generate(224, (y) =>
        List.generate(224, (x) {
          final p = resized.getPixel(x, y);
          return [p.r / 255.0, p.g / 255.0, p.b / 255.0];
        }),
      ),
    );
  }

  // ── Run inference ────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> predictMedicinal(File imageFile) async {
    await _ensureMedicinal();
    final input = _preprocess(imageFile);
    final output = [List<double>.filled(medicinalClasses.length, 0.0)];
    _medicinalInterpreter!.run(input, output);
    return _topResult(output[0], medicinalClasses);
  }

  Future<Map<String, dynamic>> predictDisease(File imageFile) async {
    await _ensureDisease();
    final input = _preprocess(imageFile);
    final output = [List<double>.filled(diseaseClasses.length, 0.0)];
    _diseaseInterpreter!.run(input, output);
    return _topResult(output[0], diseaseClasses);
  }

  // ── Helper ───────────────────────────────────────────────────────────────

  Map<String, dynamic> _topResult(List<double> scores, List<String> classes) {
    int maxIdx = 0;
    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > scores[maxIdx]) maxIdx = i;
    }
    return {'class': classes[maxIdx], 'confidence': scores[maxIdx]};
  }

  void dispose() {
    _medicinalInterpreter?.close();
    _diseaseInterpreter?.close();
    _medicinalInterpreter = null;
    _diseaseInterpreter = null;
  }
}

// lib/screens/disease/disease_scan_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../../app_theme.dart';
import '../../services/tflite_service.dart';
import '../../services/auth_service.dart';
import '../../services/history_service.dart';
import '../../services/email_service.dart';
import '../../services/notification_service.dart';
import '../../models/prediction_model.dart';
import '../../constants/disease_data.dart';
import '../../widgets/glow_button.dart';
import 'disease_result_screen.dart';

class DiseaseScanScreen extends StatefulWidget {
  const DiseaseScanScreen({super.key});

  @override
  State<DiseaseScanScreen> createState() => _DiseaseScanScreenState();
}

class _DiseaseScanScreenState extends State<DiseaseScanScreen>
    with SingleTickerProviderStateMixin {
  File? _image;
  bool _analyzing = false;
  String _statusText = '';
  final _picker = ImagePicker();
  final _tflite = TFLiteService();
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (picked != null) {
        setState(() {
          _image = File(picked.path);
          _statusText = '';
        });
      }
    } catch (e) {
      _showError('Could not open gallery. Please check permissions.');
    }
  }

  Future<void> _analyze() async {
    if (_image == null) return;
    setState(() {
      _analyzing = true;
      _statusText = 'Loading AI model...';
    });

    try {
      setState(() => _statusText = 'Detecting disease...');
      final result = await _tflite.predictDisease(_image!);
      setState(() => _statusText = 'Saving result...');

      final user = await AuthService().getCurrentUser();
      final info = diseaseInfo[result['class']] ?? {};

      final prediction = PredictionModel(
        id: const Uuid().v4(),
        userId: user?.id ?? 'guest',
        type: 'disease',
        predictedClass: result['class'],
        confidence: result['confidence'],
        imagePath: _image!.path,
        timestamp: DateTime.now(),
      );

      await HistoryService().savePrediction(prediction);

      final isHealthy = info['status'] == 'healthy';
      await NotificationService.showPredictionNotification(
        title: isHealthy ? '✅ Healthy Leaf!' : '⚠️ Disease Detected!',
        body:
            '${info['displayName'] ?? result['class']} — ${(result['confidence'] * 100).toStringAsFixed(1)}%',
      );

      if (user != null) {
        await EmailService.sendPredictionAlert(
          toEmail: user.email,
          username: user.username,
          type: 'Leaf Disease',
          prediction: info['displayName'] ?? result['class'],
          confidence: result['confidence'],
          details: info,
          timestamp: DateTime.now(),
        );
      }

      if (mounted) {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, anim, __) => DiseaseResultScreen(
              predictedClass: result['class'],
              confidence: result['confidence'],
              imageFile: _image!,
              info: info,
            ),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    } catch (e) {
      _showError('Analysis failed: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppTheme.errorRed,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        iconTheme: const IconThemeData(color: AppTheme.neonAmber),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.neonAmber.withAlpha(31),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.bug_report_rounded,
                  color: AppTheme.neonAmber, size: 16),
            ),
            const SizedBox(width: 10),
            Text('Leaf Disease Scan',
                style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Info banner
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.neonAmber.withAlpha(18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.neonAmber.withAlpha(51)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.photo_library_rounded,
                        color: AppTheme.neonAmber, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Upload a clear leaf photo from gallery • Detects 24 disease classes',
                        style:
                            TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms),

              const SizedBox(height: 16),

              // Image preview
              Expanded(
                child: GestureDetector(
                  onTap: _image == null ? _pickFromGallery : null,
                  child: AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (_, child) => Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppTheme.neonAmber.withOpacity(
                              _image == null
                                  ? 0.2 + _pulseCtrl.value * 0.2
                                  : 0.25),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonAmber.withOpacity(
                                _image == null
                                    ? 0.05 + _pulseCtrl.value * 0.08
                                    : 0.08),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: child,
                    ),
                    child: _image != null
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image.file(_image!, fit: BoxFit.cover),
                              ),
                              if (_analyzing)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: Container(
                                    color: Colors.black.withAlpha(166),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const CircularProgressIndicator(
                                            color: AppTheme.neonAmber,
                                            strokeWidth: 3),
                                        const SizedBox(height: 16),
                                        Text(_statusText,
                                            style: const TextStyle(
                                                color: AppTheme.neonAmber,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14)),
                                      ],
                                    ),
                                  ),
                                ),
                              if (!_analyzing)
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: GestureDetector(
                                    onTap: _pickFromGallery,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          color: Colors.black.withAlpha(128),
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                      child: const Icon(
                                          Icons.change_circle_rounded,
                                          color: Colors.white,
                                          size: 20),
                                    ),
                                  ),
                                ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppTheme.neonAmber.withAlpha(20),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppTheme.neonAmber.withAlpha(51)),
                                ),
                                child: const Text('🍃',
                                    style: TextStyle(fontSize: 48)),
                              ),
                              const SizedBox(height: 20),
                              Text('Upload Leaf Image',
                                  style: GoogleFonts.spaceGrotesk(
                                      color: AppTheme.textPrimary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 32),
                                child: Text(
                                  'Tap here or use the button below\nto choose a leaf photo from gallery',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 14,
                                      height: 1.5),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppTheme.neonAmber.withAlpha(26),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text('TAP TO SELECT IMAGE',
                                    style: TextStyle(
                                        color: AppTheme.neonAmber,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        letterSpacing: 1.5)),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Single gallery button
              GlowButton(
                label: 'Choose from Gallery',
                icon: Icons.photo_library_rounded,
                onTap: _pickFromGallery,
                color: AppTheme.neonAmber,
              ),

              if (_image != null && !_analyzing) ...[
                const SizedBox(height: 12),
                GlowButton(
                  label: 'Detect Disease 🔬',
                  onTap: _analyze,
                  isLoading: _analyzing,
                  color: AppTheme.neonGreen,
                ).animate().scale(duration: 300.ms, curve: Curves.elasticOut),
              ],

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

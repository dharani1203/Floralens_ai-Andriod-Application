// lib/screens/medicinal/medicinal_result_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_theme.dart';

class MedicinalResultScreen extends StatelessWidget {
  final String predictedClass;
  final double confidence;
  final File imageFile;
  final Map<String, dynamic> info;
  final bool fromHistory;

  const MedicinalResultScreen({
    super.key,
    required this.predictedClass,
    required this.confidence,
    required this.imageFile,
    required this.info,
    this.fromHistory = false,
  });

  Color get _confidenceColor {
    if (confidence >= 0.85) return AppTheme.neonGreen;
    if (confidence >= 0.65) return AppTheme.neonAmber;
    return AppTheme.errorRed;
  }

  @override
  Widget build(BuildContext context) {
    final confPct = (confidence * 100).toStringAsFixed(1);
    final imageExists = imageFile.existsSync();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          // ── Hero image header ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Stack(
              children: [
                SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(32)),
                    child: imageExists
                        ? Image.file(imageFile, fit: BoxFit.cover)
                        : Container(
                            color: AppTheme.bgCard2,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(info['emoji'] ?? '🌿',
                                    style: const TextStyle(fontSize: 64)),
                                const SizedBox(height: 12),
                                const Text('Image no longer on device',
                                    style: TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 13)),
                              ],
                            ),
                          ),
                  ),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(32)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withAlpha(204),
                        ],
                        stops: const [0.4, 1.0],
                      ),
                    ),
                  ),
                ),
                // Back button
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(102),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.white.withAlpha(38)),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ),
                // From history badge
                if (fromHistory)
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.neonLime.withAlpha(204),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.history_rounded,
                                  color: AppTheme.bg, size: 12),
                              SizedBox(width: 4),
                              Text('From History',
                                  style: TextStyle(
                                      color: AppTheme.bg,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                // Result overlay card
                Positioned(
                  bottom: 20,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(153),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppTheme.neonGreen.withAlpha(89)),
                      boxShadow: [
                        BoxShadow(
                            color: AppTheme.neonGreen.withAlpha(38),
                            blurRadius: 20),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(info['emoji'] ?? '🌿',
                            style: const TextStyle(fontSize: 36)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                predictedClass.replaceAll('_', ' '),
                                style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.neonGreen,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                info['scientific'] ?? '',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: _confidenceColor.withAlpha(51),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: _confidenceColor.withAlpha(102)),
                              ),
                              child: Text('$confPct%',
                                  style: TextStyle(
                                      color: _confidenceColor,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16)),
                            ),
                            const SizedBox(height: 4),
                            const Text('confidence',
                                style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 10)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Alert banner ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: fromHistory
                      ? AppTheme.neonLime.withAlpha(18)
                      : AppTheme.neonGreen.withAlpha(18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: fromHistory
                          ? AppTheme.neonLime.withAlpha(51)
                          : AppTheme.neonGreen.withAlpha(51)),
                ),
                child: Row(
                  children: [
                    Icon(
                      fromHistory
                          ? Icons.history_rounded
                          : Icons.mark_email_read_rounded,
                      color: fromHistory
                          ? AppTheme.neonLime
                          : AppTheme.neonGreen,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fromHistory
                            ? 'Viewing from prediction history'
                            : 'Result saved to history • Email alert sent',
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms),
            ),
          ),

          // ── Info cards ────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _infoCard('🌿', 'Medicinal Uses',
                    info['uses'] ?? 'N/A', AppTheme.neonGreen, 0),
                const SizedBox(height: 12),
                _infoCard('💊', 'How to Use',
                    info['howToUse'] ?? 'N/A', AppTheme.neonCyan, 100),
                const SizedBox(height: 12),
                _infoCard('✅', 'Safe Consumption',
                    info['safeConsumption'] ?? 'N/A', AppTheme.neonLime, 200),
                const SizedBox(height: 12),
                _infoCard(
                  '⚠️',
                  'Drawbacks & Unsafe Consumption',
                  '${info['drawbacks'] ?? ''}\n\n${info['unsafeConsumption'] ?? ''}'
                      .trim(),
                  AppTheme.neonAmber,
                  300,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.errorRed.withAlpha(15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppTheme.errorRed.withAlpha(51)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          color: AppTheme.errorRed, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Disclaimer: For educational purposes only. Always consult a qualified healthcare professional before using any medicinal plant.',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                              height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 400.ms),
                const SizedBox(height: 90),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String emoji, String title, String content,
      Color color, int delayMs) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withAlpha(64)),
        boxShadow: [
          BoxShadow(color: color.withAlpha(20), blurRadius: 16),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withAlpha(31),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppTheme.divider, height: 1),
          const SizedBox(height: 12),
          Text(
            content.trim().isEmpty ? 'Information not available.' : content,
            style: const TextStyle(
                color: AppTheme.textPrimary, fontSize: 14, height: 1.6),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(
            duration: 500.ms, delay: Duration(milliseconds: delayMs))
        .slideY(
            begin: 0.1,
            duration: 500.ms,
            delay: Duration(milliseconds: delayMs));
  }
}

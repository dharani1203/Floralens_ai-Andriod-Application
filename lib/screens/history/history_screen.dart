// lib/screens/history/history_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../app_theme.dart';
import '../../models/prediction_model.dart';
import '../../services/history_service.dart';
import '../../constants/plant_data.dart';
import '../../constants/disease_data.dart';
import '../medicinal/medicinal_result_screen.dart';
import '../disease/disease_result_screen.dart';

class HistoryScreen extends StatefulWidget {
  final String userId;
  const HistoryScreen({super.key, required this.userId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<PredictionModel> _all = [];
  bool _loading = true;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await HistoryService().getAllHistory(widget.userId);
    setState(() {
      _all = data;
      _loading = false;
    });
  }

  List<PredictionModel> get _filtered {
    switch (_filter) {
      case 'medicinal':
        return _all.where((h) => h.type == 'medicinal').toList();
      case 'disease':
        return _all.where((h) => h.type == 'disease').toList();
      default:
        return _all;
    }
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Clear History',
            style: GoogleFonts.spaceGrotesk(
                color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: const Text(
          'Delete all prediction history? This cannot be undone.',
          style: TextStyle(color: AppTheme.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(
                    color: AppTheme.errorRed, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await HistoryService().clearHistory(widget.userId);
      _load();
    }
  }

  /// Navigate to the full result screen for a history entry
  void _openResult(PredictionModel p) {
    // Try to load image — if the file no longer exists on device, show a placeholder
    final imageFile = File(p.imagePath);

    if (p.type == 'medicinal') {
      final info = plantInfo[p.predictedClass] ?? {};
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MedicinalResultScreen(
            predictedClass: p.predictedClass,
            confidence: p.confidence,
            imageFile: imageFile,
            info: info,
            fromHistory: true,
          ),
        ),
      );
    } else {
      final info = diseaseInfo[p.predictedClass] ?? {};
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DiseaseResultScreen(
            predictedClass: p.predictedClass,
            confidence: p.confidence,
            imageFile: imageFile,
            info: info,
            fromHistory: true,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        iconTheme: const IconThemeData(color: AppTheme.neonLime),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.neonLime.withAlpha(31),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.history_rounded,
                  color: AppTheme.neonLime, size: 16),
            ),
            const SizedBox(width: 10),
            Text('Prediction History',
                style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
        actions: [
          if (_all.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded,
                  color: AppTheme.errorRed, size: 22),
              onPressed: _confirmClear,
              tooltip: 'Clear all history',
            ),
        ],
      ),
      body: Column(
        children: [
          // Stats row
          if (!_loading && _all.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  _statChip('${_all.length}', 'Total', AppTheme.neonLime),
                  const SizedBox(width: 8),
                  _statChip(
                      '${_all.where((h) => h.type == "medicinal").length}',
                      'Plants',
                      AppTheme.neonGreen),
                  const SizedBox(width: 8),
                  _statChip(
                      '${_all.where((h) => h.type == "disease").length}',
                      'Diseases',
                      AppTheme.neonAmber),
                ],
              ).animate().fadeIn(duration: 400.ms),
            ),

          // Filter tabs
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                _tab('all', 'All'),
                const SizedBox(width: 8),
                _tab('medicinal', '🌿 Plants'),
                const SizedBox(width: 8),
                _tab('disease', '🔬 Diseases'),
              ],
            ),
          ),

          // List
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.neonLime))
                : _filtered.isEmpty
                    ? _buildEmpty()
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: AppTheme.neonLime,
                        backgroundColor: AppTheme.bgCard,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _HistoryCard(
                            prediction: _filtered[i],
                            onTap: () => _openResult(_filtered[i]),
                          )
                              .animate()
                              .fadeIn(
                                  duration: 300.ms,
                                  delay: Duration(milliseconds: i * 40))
                              .slideX(begin: 0.05),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📭', style: TextStyle(fontSize: 54)),
            const SizedBox(height: 16),
            Text('No predictions yet',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Start scanning plants to see history here',
                textAlign: TextAlign.center,
                style:
                    TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          ],
        ),
      );

  Widget _statChip(String value, String label, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withAlpha(51)),
          ),
          child: Column(
            children: [
              Text(value,
                  style: TextStyle(
                      color: color, fontSize: 18, fontWeight: FontWeight.w800)),
              Text(label,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      );

  Widget _tab(String value, String label) {
    final active = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppTheme.neonLime.withAlpha(31) : AppTheme.bgCard2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: active
                  ? AppTheme.neonLime.withAlpha(102)
                  : AppTheme.divider),
        ),
        child: Text(label,
            style: TextStyle(
              color: active ? AppTheme.neonLime : AppTheme.textSecondary,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              fontSize: 13,
            )),
      ),
    );
  }
}

// ── History card widget ───────────────────────────────────────────────────────

class _HistoryCard extends StatelessWidget {
  final PredictionModel prediction;
  final VoidCallback onTap;

  const _HistoryCard({required this.prediction, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isMedicinal = prediction.type == 'medicinal';
    final color = isMedicinal ? AppTheme.neonGreen : AppTheme.neonAmber;
    final icon =
        isMedicinal ? Icons.local_florist_rounded : Icons.bug_report_rounded;
    final label = isMedicinal ? 'Medicinal' : 'Disease';
    final confPct = (prediction.confidence * 100).toStringAsFixed(1);

    Color confColor = AppTheme.neonGreen;
    if (prediction.confidence < 0.85) confColor = AppTheme.neonAmber;
    if (prediction.confidence < 0.65) confColor = AppTheme.errorRed;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(51)),
          boxShadow: [
            BoxShadow(color: color.withAlpha(15), blurRadius: 12),
          ],
        ),
        child: Row(
          children: [
            // Color bar
            Container(
              width: 4,
              height: 72,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),

            // Icon
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ),

            // Text info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prediction.predictedClass
                          .replaceAll('_', ' ')
                          .replaceAll('(', '')
                          .replaceAll(')', ''),
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('MMM dd, yyyy  •  hh:mm a')
                          .format(prediction.timestamp),
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),

            // Right side
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('$confPct%',
                      style: TextStyle(
                          color: confColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 15)),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withAlpha(31),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(label,
                        style: TextStyle(
                            color: color,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),

            // Tap arrow indicator
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Icon(Icons.chevron_right_rounded,
                  color: AppTheme.textSecondary, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

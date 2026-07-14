// lib/widgets/history_tile.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/prediction_model.dart';
import '../app_theme.dart';

class HistoryTile extends StatelessWidget {
  final PredictionModel prediction;

  const HistoryTile({super.key, required this.prediction});

  @override
  Widget build(BuildContext context) {
    final isMedicinal = prediction.type == 'medicinal';
    final color = isMedicinal ? AppTheme.neonGreen : AppTheme.neonAmber;
    final icon = isMedicinal ? Icons.local_florist : Icons.bug_report_rounded;
    final label = isMedicinal ? 'Medicinal' : 'Disease';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: glowDecoration(glowColor: color, radius: 14),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withAlpha(31),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prediction.predictedClass.replaceAll('_', ' '),
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('MMM dd, yyyy • hh:mm a').format(prediction.timestamp),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withAlpha(31),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${(prediction.confidence * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

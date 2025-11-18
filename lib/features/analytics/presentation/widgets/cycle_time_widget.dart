import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class CycleTimeWidget extends StatelessWidget {
  final double cycleTime;

  const CycleTimeWidget({
    super.key,
    required this.cycleTime,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cycle Time Analysis',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            // Progress Indicator
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: _calculateProgress(cycleTime),
                    strokeWidth: 20,
                    backgroundColor: AppColors.textHint.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getColorForCycleTime(cycleTime),
                    ),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      cycleTime.toStringAsFixed(2),
                      style: AppTextStyles.h2.copyWith(
                        color: _getColorForCycleTime(cycleTime),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'seconds',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Performance Indicator
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getColorForCycleTime(cycleTime).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _getColorForCycleTime(cycleTime).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getIconForCycleTime(cycleTime),
                    color: _getColorForCycleTime(cycleTime),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getStatusForCycleTime(cycleTime),
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: _getColorForCycleTime(cycleTime),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getDescriptionForCycleTime(cycleTime),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Benchmarks
            _buildBenchmark('Optimal', '< 5.0s', Colors.green),
            _buildBenchmark('Good', '5.0s - 8.0s', Colors.blue),
            _buildBenchmark('Fair', '8.0s - 12.0s', Colors.orange),
            _buildBenchmark('Slow', '> 12.0s', Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildBenchmark(String label, String range, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$label: $range',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  double _calculateProgress(double cycleTime) {
    // Assuming max cycle time is 15 seconds for visualization
    return (cycleTime / 15.0).clamp(0.0, 1.0);
  }

  Color _getColorForCycleTime(double cycleTime) {
    if (cycleTime < 5.0) return Colors.green;
    if (cycleTime < 8.0) return Colors.blue;
    if (cycleTime < 12.0) return Colors.orange;
    return Colors.red;
  }

  IconData _getIconForCycleTime(double cycleTime) {
    if (cycleTime < 5.0) return Icons.check_circle;
    if (cycleTime < 8.0) return Icons.thumb_up;
    if (cycleTime < 12.0) return Icons.warning;
    return Icons.error;
  }

  String _getStatusForCycleTime(double cycleTime) {
    if (cycleTime < 5.0) return 'Optimal Performance';
    if (cycleTime < 8.0) return 'Good Performance';
    if (cycleTime < 12.0) return 'Fair Performance';
    return 'Needs Attention';
  }

  String _getDescriptionForCycleTime(double cycleTime) {
    if (cycleTime < 5.0) return 'Operating at peak efficiency';
    if (cycleTime < 8.0) return 'Operating within normal range';
    if (cycleTime < 12.0) return 'Consider optimization';
    return 'Immediate attention required';
  }
}

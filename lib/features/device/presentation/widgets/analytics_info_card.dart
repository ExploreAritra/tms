import 'package:flutter/material.dart';
import 'package:tms_app/app/theme/app_colors.dart';

class AnalyticsInfoCard extends StatelessWidget {
  final String title;
  final String? value;
  final String? subtitle;
  final bool isStatusCard;
  final Color? statusColor;
  final IconData? statusIcon;
  final Widget? customChild;

  const AnalyticsInfoCard({
    super.key,
    required this.title,
    this.value,
    this.subtitle,
    this.isStatusCard = false,
    this.statusColor,
    this.statusIcon,
    this.customChild,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: customChild != null ? EdgeInsets.zero : const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: isStatusCard ? _buildStatusCard(context) : _buildInfoCard(context),
    );
  }

  /// --- Normal analytics info card ---
  Widget _buildInfoCard(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value ?? '-',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textAlternate,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white70,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ]
      ],
    );
  }

  /// --- Status card for Machine / Geo-Fence / Map ---
  Widget _buildStatusCard(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (customChild != null)
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(16), child: customChild!))
        else ...[
          Icon(
            statusIcon ?? Icons.circle,
            color: statusColor ?? Colors.green,
            size: 38,
          ),
          const SizedBox(height: 8),
        ],
        title.isNotEmpty
            ? Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}

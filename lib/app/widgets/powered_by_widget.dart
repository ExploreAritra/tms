import 'package:flutter/material.dart';
import 'package:tms_app/app/theme/app_text_styles.dart';

class PoweredByWidget extends StatelessWidget {
  const PoweredByWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('powered by',
              style: AppTextStyles.bodyMedium
                  .copyWith(fontWeight: FontWeight.w600)),
          Opacity(
            opacity: 0.8,
            child: Image.asset(
              'assets/images/rgbsi_logo.png',
              height: 34,
            ),
          ),
        ],
      ),
    );
  }
}

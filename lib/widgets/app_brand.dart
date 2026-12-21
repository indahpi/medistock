import 'package:flutter/material.dart';

import '../themes/app_colors.dart';

class AppBrand extends StatelessWidget {
  const AppBrand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        height: 54,
        width: 54,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.medication_outlined,
          color: Colors.white,
          size: 30,
        ),
      ),
      const SizedBox(width: 12),
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MediStock',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
          ),
          Text('Inventaris apotek', style: TextStyle(color: AppColors.muted)),
        ],
      ),
    ],
  );
}
import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';

class ReasonBadge extends StatelessWidget {
  final String reason;
  const ReasonBadge({super.key, required this.reason});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: AppColors.accentInfo.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.accentInfo),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(reason,
                style: AppText.overline.copyWith(color: Colors.white),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

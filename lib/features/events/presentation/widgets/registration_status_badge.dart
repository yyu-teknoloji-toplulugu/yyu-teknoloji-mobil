import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/events_repository.dart';

/// Etkinlik kayıt durumunu (`Kayıtlı`, `Katıldı`, `İptal`) gösteren rozet.
class RegistrationStatusBadge extends StatelessWidget {
  const RegistrationStatusBadge({
    super.key,
    required this.status,
  });

  final EventRegistrationStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData icon) = switch (status) {
      EventRegistrationStatus.registered => (
          AppColors.primary.withValues(alpha: 0.12),
          AppColors.primary,
          Icons.confirmation_number_outlined,
        ),
      EventRegistrationStatus.attended => (
          AppColors.success.withValues(alpha: 0.14),
          AppColors.success,
          Icons.verified_rounded,
        ),
      EventRegistrationStatus.cancelled => (
          AppColors.error.withValues(alpha: 0.12),
          AppColors.error,
          Icons.cancel_outlined,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

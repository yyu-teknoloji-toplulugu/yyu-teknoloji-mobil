import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../data/mock_app_state.dart';

/// Üst AppBar sağ bölümündeki okunmamış rozetli Bildirim Merkezi butonu.
class NotificationIconButton extends ConsumerWidget {
  const NotificationIconButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return Semantics(
      button: true,
      label: unreadCount > 0
          ? 'Bildirimler, $unreadCount okunmamış'
          : 'Bildirimler',
      child: Padding(
        padding: const EdgeInsets.only(right: AppSpacing.md),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push('/notifications'),
            borderRadius: AppRadii.button,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.gray50,
                        borderRadius: AppRadii.button,
                        border: Border.all(color: AppColors.gray200),
                      ),
                      child: const Icon(
                        Icons.notifications_outlined,
                        size: 22,
                        color: AppColors.navy900,
                      ),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 19,
                            minHeight: 19,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: AppRadii.pill,
                            border: Border.all(
                              color: AppColors.white,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            unreadCount > 9 ? '9+' : '$unreadCount',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

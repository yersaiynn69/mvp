import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/trip.dart';
import '../../state/app_state.dart';
import '../../utils/app_colors.dart';
import '../../utils/url_utils.dart';
import '../widgets/app_layout.dart';
import '../widgets/main_bottom_navigation.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Consumer<AppState>(
          builder: (context, state, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text(
                  'Здравствуйте${state.phoneNumber != null ? ',' : ''}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.muted,
                      ),
                ),
                Text(
                  state.phoneNumber ?? 'Инво Такси',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => context.go('/trip/new'),
                  icon: const Icon(Icons.local_taxi),
                  label: const Text('Заказать поездку'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => launchExternalUrl(
                    context,
                    url: 'tel:+78001234567',
                    fallbackMessage:
                        'Не удалось открыть номер. Позвоните вручную +7 800 123-45-67.',
                  ),
                  icon: const Icon(Icons.call),
                  label: const Text('Позвонить диспетчеру'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    side: const BorderSide(color: AppColors.accent),
                    foregroundColor: AppColors.accent,
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Ближайшая поездка',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (state.activeTrip != null)
                  _ActiveTripCard(trip: state.activeTrip!)
                else
                  _EmptyTripPlaceholder(onCreateTrip: () => context.go('/trip/new')),
                const SizedBox(height: 24),
                Text(
                  'Быстрые действия',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.timer,
                        label: 'Ожидание',
                        onTap: state.activeTrip == null
                            ? null
                            : () => context.go('/trip/waiting'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.receipt_long,
                        label: 'История',
                        onTap: () => context.go('/trips'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ActiveTripCard extends StatelessWidget {
  const _ActiveTripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go('/trip/waiting'),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: trip.status.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    trip.status.label,
                    style: TextStyle(
                      color: trip.status.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  trip.formattedDateTime,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _TripAddressRow(
              icon: Icons.radio_button_checked,
              title: 'Откуда',
              subtitle: trip.from,
            ),
            const SizedBox(height: 12),
            _TripAddressRow(
              icon: Icons.location_on,
              title: 'Куда',
              subtitle: trip.to,
            ),
            if (trip.comment?.isNotEmpty ?? false) ...[
              const SizedBox(height: 12),
              Text(
                'Комментарий:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(trip.comment ?? ''),
            ],
          ],
        ),
      ),
    );
  }
}

class _TripAddressRow extends StatelessWidget {
  const _TripAddressRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyTripPlaceholder extends StatelessWidget {
  const _EmptyTripPlaceholder({required this.onCreateTrip});

  final VoidCallback onCreateTrip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'У вас пока нет активных поездок',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Создайте заявку, и она появится здесь.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: onCreateTrip,
            child: const Text('Создать заявку'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: enabled ? Colors.white : Colors.white.withOpacity(0.5),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: enabled ? AppColors.accent.withOpacity(0.2) : Colors.grey.shade300,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: enabled ? AppColors.accent : Colors.grey,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: enabled ? AppColors.textPrimary : Colors.grey,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}


import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/trip.dart';
import '../../state/app_state.dart';
import '../../utils/app_colors.dart';
import '../../utils/url_utils.dart';
import '../widgets/app_layout.dart';

class TripWaitingScreen extends StatefulWidget {
  const TripWaitingScreen({super.key});

  @override
  State<TripWaitingScreen> createState() => _TripWaitingScreenState();
}

class _TripWaitingScreenState extends State<TripWaitingScreen> {
  Timer? _timer;
  Duration _remaining = AppState.waitingLimit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = context.read<AppState>();
      if (appState.activeTrip != null) {
        appState.markActiveTripAsWaiting();
      }
      _recalculateRemaining();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    });
  }

  void _tick() {
    if (!mounted) {
      return;
    }
    _recalculateRemaining();
  }

  void _recalculateRemaining() {
    final appState = context.read<AppState>();
    final start = appState.waitingStartedAt ?? DateTime.now();
    final elapsed = DateTime.now().difference(start);
    final remaining = AppState.waitingLimit - elapsed;

    if (remaining <= Duration.zero) {
      setState(() => _remaining = Duration.zero);
      appState.markActiveTripAsExpired();
      _timer?.cancel();
    } else {
      setState(() => _remaining = remaining);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = duration.inHours;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Consumer<AppState>(
          builder: (context, state, _) {
            final trip = state.activeTrip;
            if (trip == null) {
              return const Center(
                child: Text('Нет активной поездки. Создайте новую заявку.'),
              );
            }

            final waitingFinished = trip.status == TripStatus.expired;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  waitingFinished
                      ? 'Время ожидания истекло'
                      : 'Такси прибыло. У вас 20 минут, чтобы выйти',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 24),
                _TimerIndicator(
                  durationLabel: _formatDuration(_remaining),
                  progress: waitingFinished
                      ? 0
                      : _remaining.inSeconds / AppState.waitingLimit.inSeconds,
                ),
                const SizedBox(height: 32),
                _TripDetails(trip: trip),
                const SizedBox(height: 24),
                _MapPlaceholder(),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () => launchExternalUrl(
                    context,
                    url: 'tel:${trip.driverPhone ?? '+78001234567'}',
                  ),
                  icon: const Icon(Icons.phone),
                  label: Text(
                    trip.driverPhone != null
                        ? 'Позвонить водителю'
                        : 'Позвонить диспетчеру',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => launchExternalUrl(
                    context,
                    url: 'tel:+78001234567',
                  ),
                  icon: const Icon(Icons.support_agent),
                  label: const Text('Диспетчер'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TimerIndicator extends StatelessWidget {
  const _TimerIndicator({
    required this.durationLabel,
    required this.progress,
  });

  final String durationLabel;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.6;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress.clamp(0, 1),
              strokeWidth: 14,
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                durationLabel,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'до завершения ожидания',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.muted,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TripDetails extends StatelessWidget {
  const _TripDetails({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_car),
              const SizedBox(width: 8),
              Text(
                trip.formattedDateTime,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.radio_button_checked, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  trip.from,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  trip.to,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFE0E6ED),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white),
      ),
      child: const Center(
        child: Text(
          'Здесь будет карта',
          style: TextStyle(color: AppColors.muted),
        ),
      ),
    );
  }
}


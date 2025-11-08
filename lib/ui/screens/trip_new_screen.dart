import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../utils/app_colors.dart';
import '../widgets/app_layout.dart';

class TripNewScreen extends StatefulWidget {
  const TripNewScreen({super.key});

  @override
  State<TripNewScreen> createState() => _TripNewScreenState();
}

class _TripNewScreenState extends State<TripNewScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _needEscort = false;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      locale: const Locale('ru'),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  DateTime _computeSchedule() {
    final date = _selectedDate ?? DateTime.now();
    final time = _selectedTime ?? TimeOfDay(hour: date.hour, minute: date.minute);
    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final schedule = _computeSchedule();

    context.read<AppState>().createTrip(
          from: _fromController.text.trim(),
          to: _toController.text.trim(),
          dateTime: schedule,
          comment: _commentController.text.trim().isEmpty
              ? null
              : _commentController.text.trim(),
          needEscort: _needEscort,
        );

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Заявка отправлена'),
        content: const Text(
          'Диспетчер свяжется с вами, чтобы подтвердить детали поездки.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Готово'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('d MMMM yyyy', 'ru');
    final timeFormatter = DateFormat('HH:mm');

    return AppPageScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Новая поездка',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _fromController,
                decoration: const InputDecoration(labelText: 'Откуда'),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Укажите адрес отправления' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _toController,
                decoration: const InputDecoration(labelText: 'Куда'),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Укажите адрес назначения' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _DateTimeTile(
                      icon: Icons.calendar_today,
                      label: 'Дата',
                      value: _selectedDate == null
                          ? 'Выбрать'
                          : dateFormatter.format(_selectedDate!),
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateTimeTile(
                      icon: Icons.access_time,
                      label: 'Время',
                      value: _selectedTime == null
                          ? 'Выбрать'
                          : timeFormatter.format(
                              DateTime(
                                0,
                                1,
                                1,
                                _selectedTime!.hour,
                                _selectedTime!.minute,
                              ),
                            ),
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _needEscort,
                title: const Text('Нужен сопровождающий'),
                subtitle: const Text('Водитель поможет с посадкой и выходит на адрес'),
                onChanged: (value) => setState(() => _needEscort = value),
                activeColor: AppColors.accent,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _commentController,
                decoration: const InputDecoration(
                  labelText: 'Комментарий для диспетчера',
                  hintText: 'Подъехать ко второму подъезду, позвонить за 10 минут...',
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Отправить заявку диспетчеру'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateTimeTile extends StatelessWidget {
  const _DateTimeTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E6ED)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../widgets/app_layout.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();

  bool _codeSent = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _requestCode() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _codeSent = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Код отправлен в SMS (для MVP введите любой код из 4+ цифр)'),
      ),
    );
  }

  void _confirmCode() {
    final codeValid = _codeController.text.trim().length >= 4;
    if (!codeValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите код из четырёх и более цифр')),
      );
      return;
    }

    context.read<AppState>().authenticate(_phoneController.text.trim());
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Text(
                'Вход',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Введите номер телефона. Мы отправим код подтверждения.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Телефон',
                  hintText: '+7 (___) ___-__-__',
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Введите номер телефона';
                  }
                  if (trimmed.length < 10) {
                    return 'Кажется, номер слишком короткий';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (_codeSent)
                TextFormField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Код подтверждения',
                    hintText: 'Введите код из SMS',
                  ),
                ),
              const Spacer(),
              if (_codeSent)
                ElevatedButton(
                  onPressed: _confirmCode,
                  child: const Text('Продолжить'),
                )
              else
                ElevatedButton(
                  onPressed: _requestCode,
                  child: const Text('Получить код'),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/welcome'),
                child: const Text('Назад к приветствию'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


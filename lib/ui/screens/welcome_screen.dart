import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/app_layout.dart';
import '../../utils/app_colors.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  final List<_OnboardingSlide> _slides = const [
    _OnboardingSlide(
      title: 'Поездки с заботой',
      description:
          'Инво Такси — социальный транспорт с обученными водителями и сопровождением. Помогаем добраться в больницу, на учёбу и по важным делам.',
      assetName: null,
    ),
    _OnboardingSlide(
      title: 'Комфорт и безопасность',
      description:
          'Автомобили с пандусами и креплениями для колясок. Водители проходят обучение и медицинский контроль.',
      assetName: null,
    ),
    _OnboardingSlide(
      title: 'Всегда на связи',
      description:
          'Диспетчер поддерживает вас на каждом этапе поездки. Мы заранее напоминаем о заказе и помогаем, если планы меняются.',
      assetName: null,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (_currentIndex < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      context.go('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (slide.assetName != null)
                        Expanded(
                          child: Image.asset(
                            slide.assetName!,
                            fit: BoxFit.contain,
                          ),
                        )
                      else
                        const Spacer(),
                      Text(
                        slide.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontSize: 28,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        slide.description,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                      const Spacer(),
                    ],
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentIndex == index ? 20 : 8,
                  decoration: BoxDecoration(
                    color: _currentIndex == index
                        ? AppColors.accent
                        : Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _handleNext,
              child: Text(
                _currentIndex == _slides.length - 1 ? 'Начать' : 'Далее',
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go('/auth'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
              ),
              child: const Text('Уже есть аккаунт? Войти'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.description,
    this.assetName,
  });

  final String title;
  final String description;
  final String? assetName;
}


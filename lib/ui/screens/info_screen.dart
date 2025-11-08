import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../utils/app_colors.dart';
import '../../utils/url_utils.dart';
import '../widgets/app_layout.dart';
import '../widgets/main_bottom_navigation.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ListView(
          children: [
            Text(
              'О сервисе',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            _InfoCard(
              title: 'Миссия',
              text:
                  'Инво Такси помогает людям с ограниченной мобильностью добираться до важных мест. Мы работаем в сотрудничестве с городскими службами и НКО.',
              icon: Icons.favorite,
            ),
            const SizedBox(height: 16),
            _InfoCard(
              title: 'Наш подход',
              text:
                  'Каждая поездка планируется вместе с диспетчером. Водители проходят специальные тренинги, а автомобили оснащены пандусами и креплениями.',
              icon: Icons.handshake,
            ),
            const SizedBox(height: 16),
            _InfoCard(
              title: 'Поддержка города',
              text:
                  'Сервис работает при поддержке городского департамента транспорта и фондов социальной поддержки. Для некоторых категорий граждан поездки бесплатны.',
              icon: Icons.apartment,
            ),
            const SizedBox(height: 24),
            Text(
              'Контакты',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _ContactTile(
              icon: Icons.phone,
              title: 'Диспетчерская',
              value: '+7 800 123-45-67',
              onTap: () => launchExternalUrl(context, url: 'tel:+78001234567'),
            ),
            _ContactTile(
              icon: Icons.mail_outline,
              title: 'Почта поддержки',
              value: 'care@invotaxi.ru',
              onTap: () => launchExternalUrl(context, url: 'mailto:care@invotaxi.ru'),
            ),
            _ContactTile(
              icon: Icons.chat_bubble_outline,
              title: 'WhatsApp',
              value: '+7 900 321-45-67',
              onTap: () => launchExternalUrl(
                context,
                url: 'https://wa.me/79003214567',
              ),
            ),
            _ContactTile(
              icon: Icons.send_outlined,
              title: 'Telegram',
              value: '@invo_support',
              onTap: () => launchExternalUrl(
                context,
                url: 'https://t.me/invo_support',
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.go('/contacts'),
              child: const Text('Подробнее о контактах'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.text,
    required this.icon,
  });

  final String title;
  final String text;
  final IconData icon;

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
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.accent),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.accent.withOpacity(0.15),
        child: Icon(icon, color: AppColors.accent),
      ),
      title: Text(title),
      subtitle: Text(value),
      onTap: onTap,
      trailing: const Icon(Icons.chevron_right),
    );
  }
}


import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/url_utils.dart';
import '../widgets/app_layout.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ListView(
          children: [
            Text(
              'Контакты',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            _ContactCard(
              title: 'Круглосуточная диспетчерская',
              description:
                  'Оформление заявок, изменение времени поездки, экстренные вопросы по текущим вызовам.',
              actions: [
                _ContactAction(
                  label: '+7 800 123-45-67',
                  icon: Icons.call,
                  onTap: () => launchExternalUrl(context, url: 'tel:+78001234567'),
                ),
                _ContactAction(
                  label: 'Написать в WhatsApp',
                  icon: Icons.chat_bubble_outline,
                  onTap: () => launchExternalUrl(
                    context,
                    url: 'https://wa.me/79003214567',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ContactCard(
              title: 'Офис поддержки',
              description:
                  'Работаем в будни с 9:00 до 18:00. Помогаем подключиться к сервису и рассказываем о льготах.',
              actions: [
                _ContactAction(
                  label: 'care@invotaxi.ru',
                  icon: Icons.mail_outline,
                  onTap: () => launchExternalUrl(
                    context,
                    url: 'mailto:care@invotaxi.ru',
                  ),
                ),
                _ContactAction(
                  label: 'г. Инвоград, ул. Заботы, 12',
                  icon: Icons.place_outlined,
                  onTap: () => launchExternalUrl(
                    context,
                    url:
                        'https://yandex.ru/maps/?text=%D0%B8%D0%BD%D0%B2%D0%BE%D0%B3%D1%80%D0%B0%D0%B4%20%D1%83%D0%BB%20%D0%B7%D0%B0%D0%B1%D0%BE%D1%82%D1%8B%2012',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ContactCard(
              title: 'Мы в социальных сетях',
              description:
                  'Следите за обновлениями, делитесь отзывами и предлагайте идеи. Мы открыты к диалогу.',
              actions: [
                _ContactAction(
                  label: 'vk.com/invo_taxi',
                  icon: Icons.group_outlined,
                  onTap: () => launchExternalUrl(
                    context,
                    url: 'https://vk.com/invo_taxi',
                  ),
                ),
                _ContactAction(
                  label: 't.me/invo_support',
                  icon: Icons.send_outlined,
                  onTap: () => launchExternalUrl(
                    context,
                    url: 'https://t.me/invo_support',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => launchExternalUrl(
                context,
                url: 'mailto:care@invotaxi.ru?subject=Обратная%20связь',
              ),
              icon: const Icon(Icons.email_outlined),
              label: const Text('Написать нам'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.title,
    required this.description,
    required this.actions,
  });

  final String title;
  final String description;
  final List<_ContactAction> actions;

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
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ...actions
              .map(
                (action) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton.icon(
                    onPressed: action.onTap,
                    icon: Icon(action.icon),
                    label: Text(action.label),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent.withOpacity(0.15),
                      foregroundColor: AppColors.accent,
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }
}

class _ContactAction {
  const _ContactAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}


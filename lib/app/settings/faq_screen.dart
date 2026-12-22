import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  String? _openId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = _faqItems(l10n);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.faqTitle)),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 32),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          if (item.isSection) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Text(
                item.title.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            );
          }
          final expanded = _openId == item.id;
          return Column(
            children: [
              ExpansionTile(
                key: ValueKey('${item.id}-$expanded'),
                initiallyExpanded: expanded,
                leading: Icon(
                  item.icon,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(
                  item.title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                onExpansionChanged: (open) {
                  setState(() => _openId = open ? item.id : null);
                },
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item.body,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.72),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 1, indent: 16),
            ],
          );
        },
      ),
    );
  }
}

class _FaqItem {
  const _FaqItem.section(this.title)
    : id = title,
      body = '',
      icon = LucideIcons.circle,
      isSection = true;

  const _FaqItem.qa({
    required this.id,
    required this.title,
    required this.body,
    required this.icon,
  }) : isSection = false;

  final String id;
  final String title;
  final String body;
  final IconData icon;
  final bool isSection;
}

List<_FaqItem> _faqItems(AppLocalizations l10n) {
  return [
    _FaqItem.section(l10n.faqUsageSection),
    _FaqItem.qa(
      id: 'search',
      title: l10n.faqSearchQ,
      body: l10n.faqSearchA,
      icon: LucideIcons.search,
    ),
    _FaqItem.qa(
      id: 'language',
      title: l10n.faqLanguageQ,
      body: l10n.faqLanguageA,
      icon: LucideIcons.languages,
    ),
    _FaqItem.qa(
      id: 'offline',
      title: l10n.faqOfflineQ,
      body: l10n.faqOfflineA,
      icon: LucideIcons.wifiOff,
    ),
    _FaqItem.qa(
      id: 'audio',
      title: l10n.faqAudioQ,
      body: l10n.faqAudioA,
      icon: LucideIcons.music,
    ),
    _FaqItem.qa(
      id: 'projection',
      title: l10n.faqProjectionQ,
      body: l10n.faqProjectionA,
      icon: LucideIcons.monitor,
    ),
    _FaqItem.qa(
      id: 'reminders',
      title: l10n.faqRemindersQ,
      body: l10n.faqRemindersA,
      icon: LucideIcons.bell,
    ),
    _FaqItem.qa(
      id: 'announcements',
      title: l10n.faqAnnouncementsQ,
      body: l10n.faqAnnouncementsA,
      icon: LucideIcons.megaphone,
    ),
    _FaqItem.qa(
      id: 'typography',
      title: l10n.faqTypographyQ,
      body: l10n.faqTypographyA,
      icon: LucideIcons.type,
    ),
  ];
}

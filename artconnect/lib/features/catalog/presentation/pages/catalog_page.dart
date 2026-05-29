import 'package:flutter/material.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            '\u041a\u0430\u0442\u0430\u043b\u043e\u0433',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '\u041f\u043e\u0434\u0431\u043e\u0440\u043a\u0438 \u0438 \u0444\u043e\u0440\u043c\u0430\u0442\u044b \u0434\u043b\u044f \u0431\u044b\u0441\u0442\u0440\u043e\u0433\u043e \u043f\u043e\u0438\u0441\u043a\u0430 \u0438\u0434\u0435\u0439 \u043d\u0430 \u0432\u0435\u0447\u0435\u0440.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          const _SearchField(),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              _FilterChip(
                label: '\u0412\u044b\u0441\u0442\u0430\u0432\u043a\u0438',
                isActive: true,
              ),
              _FilterChip(label: '\u0422\u0435\u0430\u0442\u0440'),
              _FilterChip(label: '\u0411\u0430\u043b\u0435\u0442'),
              _FilterChip(
                label: '\u041a\u043e\u043d\u0446\u0435\u0440\u0442\u044b',
              ),
              _FilterChip(label: '\u041b\u0435\u043a\u0446\u0438\u0438'),
            ],
          ),
          const SizedBox(height: 18),
          const _CatalogSection(
            title:
                '\u041f\u043e\u043f\u0443\u043b\u044f\u0440\u043d\u043e\u0435',
            items: [
              _CatalogTileData(
                title:
                    '\u0418\u043c\u043f\u0440\u0435\u0441\u0441\u0438\u043e\u043d\u0438\u0441\u0442\u044b \u0438 \u043c\u043e\u0434\u0430',
                subtitle: '\u0412\u044b\u0441\u0442\u0430\u0432\u043a\u0430',
                accent: Color(0xFFFFE0D7),
              ),
              _CatalogTileData(
                title:
                    '\u0412\u0435\u0447\u0435\u0440 \u043c\u0430\u043b\u043e\u0439 \u0441\u0446\u0435\u043d\u044b',
                subtitle: '\u0422\u0435\u0430\u0442\u0440',
                accent: Color(0xFFDCEBFF),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const _CatalogSection(
            title:
                '\u041f\u043e \u043d\u0430\u0441\u0442\u0440\u043e\u0435\u043d\u0438\u044e',
            items: [
              _CatalogTileData(
                title:
                    '\u0421\u043f\u043e\u043a\u043e\u0439\u043d\u044b\u0439 \u0432\u0435\u0447\u0435\u0440',
                subtitle:
                    '\u041a\u0430\u043c\u0435\u0440\u043d\u044b\u0435 \u0441\u043e\u0431\u044b\u0442\u0438\u044f',
                accent: Color(0xFFE8E2FF),
              ),
              _CatalogTileData(
                title:
                    '\u0425\u043e\u0447\u0435\u0442\u0441\u044f \u044f\u0440\u043a\u043e',
                subtitle:
                    '\u041d\u043e\u0432\u044b\u0435 \u0432\u043f\u0435\u0447\u0430\u0442\u043b\u0435\u043d\u0438\u044f',
                accent: Color(0xFFFFF0C9),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText:
            '\u041d\u0430\u0439\u0442\u0438 \u0441\u043e\u0431\u044b\u0442\u0438\u0435',
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, this.isActive = false});

  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isActive ? colorScheme.primary : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isActive ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isActive ? Colors.white : colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _CatalogSection extends StatelessWidget {
  const _CatalogSection({required this.title, required this.items});

  final String title;
  final List<_CatalogTileData> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CatalogTile(data: item),
          ),
        ),
      ],
    );
  }
}

class _CatalogTile extends StatelessWidget {
  const _CatalogTile({required this.data});

  final _CatalogTileData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: data.accent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.auto_awesome_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  data.subtitle,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _CatalogTileData {
  const _CatalogTileData({
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final Color accent;
}

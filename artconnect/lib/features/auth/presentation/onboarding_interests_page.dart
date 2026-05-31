import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/layout/adaptive_page.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/art_connect_api_client.dart';
import '../domain/auth_session.dart';
import '../domain/interest_item.dart';

class OnboardingInterestsPage extends StatefulWidget {
  const OnboardingInterestsPage({
    required this.apiClient,
    required this.onCompleted,
    this.onBack,
    super.key,
  });

  final ArtConnectApiClient apiClient;
  final ValueChanged<AuthSession> onCompleted;
  final VoidCallback? onBack;

  @override
  State<OnboardingInterestsPage> createState() =>
      _OnboardingInterestsPageState();
}

class _OnboardingInterestsPageState extends State<OnboardingInterestsPage> {
  late Future<List<InterestItem>> _future;
  final Set<String> _selectedIds = {};
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _future = widget.apiClient.fetchInterests();
  }

  Future<void> _save() async {
    if (_selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Р’С‹Р±РµСЂРёС‚Рµ С…РѕС‚СЏ Р±С‹ РѕРґРёРЅ РёРЅС‚РµСЂРµСЃ.')),
      );
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final session = await widget.apiClient.saveInterests(
        _selectedIds.toList(growable: false),
      );
      widget.onCompleted(session);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.surface,
              const Color(0xFFFFF6F2),
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: AdaptivePage(
            maxWidth: 700,
            child: FutureBuilder<List<InterestItem>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return _ErrorCard(
                    error: '${snapshot.error}',
                    onRetry: () {
                      setState(() {
                        _future = widget.apiClient.fetchInterests();
                      });
                    },
                  );
                }

                final interests = snapshot.data ?? const [];

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (widget.onBack != null)
                            IconButton(
                              onPressed: widget.onBack,
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                              ),
                            )
                          else
                            const SizedBox(width: 48),
                          const Spacer(),
                          _StepChip(label: 'РЁР°Рі 2 РёР· 3'),
                          const Spacer(flex: 2),
                          const SizedBox(width: 48),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Р’С‹Р±РµСЂРёС‚Рµ РёРЅС‚РµСЂРµСЃС‹',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'РњС‹ РїРѕРєР°Р¶РµРј Р±РѕР»СЊС€Рµ РїРѕРґС…РѕРґСЏС‰РёС… СЃРѕР±С‹С‚РёР№ Рё РїРѕРјРѕР¶РµРј СЃРѕР±СЂР°С‚СЊ РїРµСЂСЃРѕРЅР°Р»СЊРЅСѓСЋ Р»РµРЅС‚Сѓ.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      _InterestHero(colorScheme: colorScheme),
                      const SizedBox(height: 20),
                      _SelectionSummary(
                        selectedCount: _selectedIds.length,
                        totalCount: interests.length,
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cardWidth = _cardWidthFor(constraints.maxWidth);
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: interests
                                .map(
                                  (interest) => SizedBox(
                                    width: cardWidth,
                                    child: _InterestCard(
                                      interest: interest,
                                      selected: _selectedIds.contains(interest.id),
                                      onTap: () {
                                        setState(() {
                                          if (_selectedIds.contains(interest.id)) {
                                            _selectedIds.remove(interest.id);
                                          } else {
                                            _selectedIds.add(interest.id);
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: _submitting ? null : _save,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: _submitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Р”Р°Р»СЊС€Рµ'),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'РРЅС‚РµСЂРµСЃС‹ РјРѕР¶РЅРѕ Р±СѓРґРµС‚ РёР·РјРµРЅРёС‚СЊ РїРѕР·Р¶Рµ РІ РїСЂРѕС„РёР»Рµ.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  double _cardWidthFor(double maxWidth) {
    if (maxWidth >= 620) {
      return (maxWidth - 24) / 3;
    }
    return (maxWidth - 12) / 2;
  }
}

class _InterestCard extends StatelessWidget {
  const _InterestCard({
    required this.interest,
    required this.selected,
    required this.onTap,
  });

  final InterestItem interest;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFFFECE7)
                : colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? colorScheme.primary : colorScheme.outlineVariant,
              width: selected ? 1.6 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? const Color(0x22FF5A52)
                    : const Color(0x0C000000),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _InterestGlyph(interest: interest, selected: selected),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                interest.name,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _interestHint(interest),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InterestGlyph extends StatelessWidget {
  const _InterestGlyph({
    required this.interest,
    required this.selected,
  });

  final InterestItem interest;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final assetPath = _interestAsset(interest);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: selected ? colorScheme.primaryContainer : const Color(0xFFFFF1ED),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SvgPicture.asset(
          assetPath,
          fit: BoxFit.contain,
          semanticsLabel: interest.name,
        ),
      ),
    );
  }
}

class _InterestHero extends StatelessWidget {
  const _InterestHero({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFF2ED),
            colorScheme.surfaceContainerLowest,
            const Color(0xFFFFE9E2),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 22,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 14,
            top: 14,
            child: _AssetBadge(
              assetPath: 'assets/ceramics.svg',
              width: 70,
              height: 70,
            ),
          ),
          Positioned(
            right: 14,
            top: 18,
            child: _AssetBadge(
              assetPath: 'assets/textile.svg',
              width: 58,
              height: 58,
            ),
          ),
          Positioned(
            left: 28,
            bottom: 16,
            child: _InterestCaption(
              icon: Icons.auto_awesome_rounded,
              label: 'Р РµРєРѕРјРµРЅРґР°С†РёРё',
            ),
          ),
          Positioned(
            right: 28,
            bottom: 16,
            child: _InterestCaption(
              icon: Icons.favorite_outline,
              label: 'РџРѕ РІРєСѓСЃСѓ',
            ),
          ),
          Center(
            child: Container(
              width: 116,
              height: 116,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                shape: BoxShape.circle,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: SvgPicture.asset(
                'assets/master_classes.svg',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InterestCaption extends StatelessWidget {
  const _InterestCaption({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _AssetBadge extends StatelessWidget {
  const _AssetBadge({
    required this.assetPath,
    this.width,
    this.height,
  });

  final String assetPath;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        shape: BoxShape.circle,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: SvgPicture.asset(
        assetPath,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _SelectionSummary extends StatelessWidget {
  const _SelectionSummary({
    required this.selectedCount,
    required this.totalCount,
  });

  final int selectedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      children: [
        Text(
          'Р’С‹Р±СЂР°РЅРѕ: $selectedCount РёР· $totalCount',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        Text(
          'РњРѕР¶РЅРѕ РІС‹Р±СЂР°С‚СЊ РЅРµСЃРєРѕР»СЊРєРѕ',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_outlined,
                size: 36,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'РќРµ СѓРґР°Р»РѕСЃСЊ Р·Р°РіСЂСѓР·РёС‚СЊ РёРЅС‚РµСЂРµСЃС‹',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                error,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onRetry,
                child: const Text('РџРѕРІС‚РѕСЂРёС‚СЊ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _interestAsset(InterestItem interest) {
  final slug = interest.slug.toLowerCase();
  final name = interest.name.toLowerCase();

  if (slug.contains('ceramic') || name.contains('керами')) {
    return 'assets/ceramics.svg';
  }
  if (slug.contains('textile') || name.contains('текстил')) {
    return 'assets/textile.svg';
  }
  if (slug.contains('drawing') || slug.contains('art') || name.contains('рис')) {
    return 'assets/painting.svg';
  }
  if (slug.contains('music') || name.contains('музык')) {
    return 'assets/balalaika.svg';
  }
  if (slug.contains('photo') || name.contains('фото')) {
    return 'assets/main_people.svg';
  }
  if (slug.contains('dance') || name.contains('танц')) {
    return 'assets/main_people.svg';
  }
  if (slug.contains('food') || name.contains('еда') || name.contains('кулинар')) {
    return 'assets/fairs.svg';
  }
  if (slug.contains('theater') || name.contains('театр')) {
    return 'assets/festivals.svg';
  }
  if (slug.contains('tour') || name.contains('экскур')) {
    return 'assets/tree.svg';
  }
  if (slug.contains('lecture') || slug.contains('lectur') || name.contains('лекц')) {
    return 'assets/lectures.svg';
  }
  if (slug.contains('master') || name.contains('мастер')) {
    return 'assets/master_classes.svg';
  }
  return 'assets/main_ticket.svg';
}


String _interestHint(InterestItem interest) {
  final slug = interest.slug.toLowerCase();

  if (slug.contains('ceramic')) {
    return '\u0413\u043b\u0438\u043d\u0430, \u0444\u043e\u0440\u043c\u0430 \u0438 \u0442\u0451\u043f\u043b\u044b\u0435 \u043c\u0430\u0441\u0442\u0435\u0440\u0441\u043a\u0438\u0435';
  }
  if (slug.contains('textile')) {
    return '\u0422\u043a\u0430\u043d\u0438, \u0443\u0437\u043e\u0440\u044b \u0438 \u0440\u0443\u0447\u043d\u044b\u0435 \u0442\u0435\u0445\u043d\u0438\u043a\u0438';
  }
  if (slug.contains('drawing') || slug.contains('art')) {
    return '\u0420\u0438\u0441\u043e\u0432\u0430\u043d\u0438\u0435, \u043a\u043e\u043c\u043f\u043e\u0437\u0438\u0446\u0438\u044f \u0438 \u0432\u0438\u0437\u0443\u0430\u043b\u044c\u043d\u044b\u0439 \u0441\u0442\u0438\u043b\u044c';
  }
  if (slug.contains('music')) {
    return '\u041a\u043e\u043d\u0446\u0435\u0440\u0442\u044b \u0438 \u043c\u0443\u0437\u044b\u043a\u0430\u043b\u044c\u043d\u044b\u0435 \u0432\u0435\u0447\u0435\u0440\u0430';
  }
  if (slug.contains('photo')) {
    return '\u0424\u043e\u0442\u043e-\u043f\u0440\u043e\u0433\u0443\u043b\u043a\u0438 \u0438 \u0432\u0438\u0437\u0443\u0430\u043b\u044c\u043d\u044b\u0435 \u043f\u0440\u0430\u043a\u0442\u0438\u043a\u0438';
  }
  if (slug.contains('dance')) {
    return '\u0414\u0432\u0438\u0436\u0435\u043d\u0438\u0435, \u0440\u0438\u0442\u043c \u0438 \u0441\u0446\u0435\u043d\u0430';
  }
  if (slug.contains('food') || slug.contains('culinar')) {
    return '\u0412\u043a\u0443\u0441\u044b, \u0434\u0435\u0433\u0443\u0441\u0442\u0430\u0446\u0438\u0438 \u0438 \u0433\u0430\u0441\u0442\u0440\u043e-\u0444\u043e\u0440\u043c\u0430\u0442\u044b';
  }
  if (slug.contains('theater')) {
    return '\u0421\u043f\u0435\u043a\u0442\u0430\u043a\u043b\u0438, \u043f\u043e\u0441\u0442\u0430\u043d\u043e\u0432\u043a\u0438 \u0438 \u0441\u0446\u0435\u043d\u0438\u0447\u0435\u0441\u043a\u0438\u0439 \u043c\u0438\u0440';
  }
  if (slug.contains('tour')) {
    return '\u041c\u0430\u0440\u0448\u0440\u0443\u0442\u044b, \u0433\u043e\u0440\u043e\u0434\u0430 \u0438 \u043d\u043e\u0432\u044b\u0435 \u043c\u0435\u0441\u0442\u0430';
  }
  if (slug.contains('lecture')) {
    return '\u041f\u043e\u0434\u0431\u043e\u0440\u043a\u0438 \u043b\u0435\u043a\u0446\u0438\u0439 \u0438 \u0432\u0441\u0442\u0440\u0435\u0447 \u043f\u043e \u0442\u0435\u043c\u0435';
  }
  if (slug.contains('master')) {
    return '\u041f\u0440\u0430\u043a\u0442\u0438\u043a\u0430, \u043e\u0431\u0449\u0435\u043d\u0438\u0435 \u0438 \u0442\u0432\u043e\u0440\u0447\u0435\u0441\u0442\u0432\u043e \u0440\u0443\u043a\u0430\u043c\u0438';
  }
  return '\u041f\u043e\u0434\u0431\u043e\u0440\u043a\u0438 \u0438 \u0441\u043e\u0431\u044b\u0442\u0438\u044f \u043f\u043e \u044d\u0442\u043e\u043c\u0443 \u043d\u0430\u043f\u0440\u0430\u0432\u043b\u0435\u043d\u0438\u044e';
}

import 'package:flutter/material.dart';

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
        const SnackBar(content: Text('Выберите хотя бы один интерес.')),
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
      if (!mounted) return;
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
                          _StepChip(label: 'Шаг 2 из 3'),
                          const Spacer(flex: 2),
                          const SizedBox(width: 48),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Выберите интересы',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Так мы сможем подобрать наиболее подходящие рекомендации.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 20),

                      // Grid of tiles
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
                                    child: _InterestTile(
                                      label: interest.name,
                                      assetPath: _interestAsset(interest),
                                      selected: _selectedIds.contains(
                                        interest.id,
                                      ),
                                      onTap: () {
                                        setState(() {
                                          if (_selectedIds.contains(
                                            interest.id,
                                          )) {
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

                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE54F4F), Color(0xFFB41A1A)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: FilledButton(
                          onPressed: _submitting ? null : _save,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            backgroundColor: const Color.fromARGB(
                              240,
                              205,
                              0,
                              16,
                            ),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _submitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Далее',
                                  style: TextStyle(color: Colors.white),
                                ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Интересы можно будет изменить позже в профиле.',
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
    if (maxWidth >= 620) return (maxWidth - 24) / 3;
    return (maxWidth - 12) / 2;
  }
}

class _InterestTile extends StatelessWidget {
  const _InterestTile({
    required this.label,
    required this.assetPath,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String assetPath;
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
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          padding: const EdgeInsets.all(14),
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFF2F1) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0C000000),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF9F8),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(assetPath, fit: BoxFit.contain),
                  ),
                  if (selected)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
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
                'Не удалось загрузить интересы',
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
              FilledButton(onPressed: onRetry, child: const Text('Повторить')),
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
    return 'assets/ceramics.png';
  }
  if (slug.contains('textile') || name.contains('текстил')) {
    return 'assets/textile.png';
  }
  if (slug.contains('drawing') ||
      slug.contains('art') ||
      name.contains('рис')) {
    return 'assets/painting.png';
  }
  if (slug.contains('music') || name.contains('музык')) {
    return 'assets/balalaika.png';
  }
  if (slug.contains('photo') || name.contains('фото')) {
    return 'assets/main_people.png';
  }
  if (slug.contains('dance') || name.contains('танц')) {
    return 'assets/main_people.png';
  }
  if (slug.contains('food') ||
      name.contains('еда') ||
      name.contains('кулинар')) {
    return 'assets/fairs.png';
  }
  if (slug.contains('theater') || name.contains('театр')) {
    return 'assets/festivals.png';
  }
  if (slug.contains('tour') || name.contains('экскур')) {
    return 'assets/tree.png';
  }
  if (slug.contains('lecture') ||
      slug.contains('lectur') ||
      name.contains('лекц')) {
    return 'assets/lectures.png';
  }
  if (slug.contains('master') || name.contains('мастер')) {
    return 'assets/master_classes.png';
  }
  return 'assets/main_ticket.png';
}

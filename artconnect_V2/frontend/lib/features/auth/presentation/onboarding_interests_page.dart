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
    super.key,
  });

  final ArtConnectApiClient apiClient;
  final ValueChanged<AuthSession> onCompleted;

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

    return Scaffold(
      body: SafeArea(
        child: AdaptivePage(
          child: FutureBuilder<List<InterestItem>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('${snapshot.error}'));
              }

              final interests = snapshot.data ?? const [];

              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ваши интересы',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Выберите направления, чтобы мы собрали персональную ленту событий.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: interests
                            .map((interest) {
                              final selected = _selectedIds.contains(
                                interest.id,
                              );
                              return FilterChip(
                                label: Text(interest.name),
                                selected: selected,
                                onSelected: (value) {
                                  setState(() {
                                    if (value) {
                                      _selectedIds.add(interest.id);
                                    } else {
                                      _selectedIds.remove(interest.id);
                                    }
                                  });
                                },
                              );
                            })
                            .toList(growable: false),
                      ),
                    ),
                    FilledButton(
                      onPressed: _submitting ? null : _save,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Продолжить'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

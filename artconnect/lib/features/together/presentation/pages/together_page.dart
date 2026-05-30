import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/art_connect_api_client.dart';
import '../../../home/presentation/widgets/remote_image.dart';
import '../../../profile/domain/profile_data.dart';
import '../../domain/together_dashboard.dart';

class TogetherPage extends StatefulWidget {
  const TogetherPage({required this.apiClient, super.key});

  final ArtConnectApiClient apiClient;

  @override
  State<TogetherPage> createState() => _TogetherPageState();
}

class _TogetherPageState extends State<TogetherPage> {
  late Future<TogetherDashboard> _future;
  late final ArtConnectApiClient _apiClient;
  final Map<String, bool> _eventToggles = {};

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient;
    _future = _apiClient.fetchTogetherDashboard();
  }

  Future<void> _reload() async {
    final next = _apiClient.fetchTogetherDashboard();
    setState(() {
      _future = next;
    });
    await next;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 4,
      child: SafeArea(
        child: FutureBuilder<TogetherDashboard>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _ErrorState(
                title: 'Не удалось загрузить раздел "Вместе"',
                details: '${snapshot.error}',
                onRetry: _reload,
              );
            }

            final data = snapshot.data!;
            _syncToggles(data);

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Row(
                    children: [
                      Text(
                        'Вместе',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _reload,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: _TogetherTabs(),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: TabBarView(
                    children: [
                      _CandidateDeck(
                        candidates: data.candidates,
                        onLike: _likeCandidate,
                        onSkip: _skipCandidate,
                        onDetails: _openPublicProfile,
                      ),
                      _CompactCandidatesList(
                        candidates: data.likes,
                        onDetails: _openPublicProfile,
                      ),
                      _EventsList(
                        events: data.going,
                        eventToggles: _eventToggles,
                        onToggle: _toggleCompanySearch,
                      ),
                      _EventsList(
                        events: data.favorites,
                        eventToggles: _eventToggles,
                        onToggle: _toggleCompanySearch,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _syncToggles(TogetherDashboard data) {
    for (final event in [...data.going, ...data.favorites]) {
      _eventToggles.putIfAbsent(event.id, () => event.lookingForCompany);
    }
  }

  Future<void> _toggleCompanySearch(String id, bool value) async {
    try {
      await _apiClient.setCompanySearch(id, isLookingForCompany: value);
      setState(() {
        _eventToggles[id] = value;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _likeCandidate(String cardId) async {
    try {
      await _apiClient.likeTogetherCard(cardId);
      await _reload();
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _skipCandidate(String cardId) async {
    try {
      await _apiClient.skipTogetherCard(cardId);
      await _reload();
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _openPublicProfile(TogetherCandidate candidate) async {
    if (candidate.userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Профиль пользователя недоступен.')),
      );
      return;
    }

    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) =>
          _PublicProfileSheet(apiClient: _apiClient, userId: candidate.userId),
    );
    if (changed == true && mounted) {
      await _reload();
    }
  }
}

class _TogetherTabs extends StatelessWidget {
  const _TogetherTabs();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final borderRadius = BorderRadius.circular(28);

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      child: SizedBox(
        height: 46,
        child: TabBar(
          automaticIndicatorColorAdjustment: false,
          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
          indicator: ShapeDecoration(
            color: colorScheme.primary,
            shape: const StadiumBorder(),
          ),
          indicatorPadding: const EdgeInsets.all(5),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          dividerHeight: 0,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          splashBorderRadius: borderRadius,
          labelColor: Colors.white,
          unselectedLabelColor: colorScheme.onSurfaceVariant,
          labelStyle: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
          unselectedLabelStyle: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          tabs: const [
            Tab(text: 'Анкеты'),
            Tab(text: 'Лайки'),
            Tab(text: 'Иду'),
            Tab(text: 'Избранное'),
          ],
        ),
      ),
    );
  }
}

class _CandidateDeck extends StatelessWidget {
  const _CandidateDeck({
    required this.candidates,
    required this.onLike,
    required this.onSkip,
    required this.onDetails,
  });

  final List<TogetherCandidate> candidates;
  final Future<void> Function(String cardId) onLike;
  final Future<void> Function(String cardId) onSkip;
  final ValueChanged<TogetherCandidate> onDetails;

  @override
  Widget build(BuildContext context) {
    if (candidates.isEmpty) {
      return const _EmptyState(text: 'Пока нет новых анкет.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth >= 900
            ? 760.0
            : constraints.maxWidth;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              children: [
                _HeroCandidateCard(
                  candidate: candidates.first,
                  onLike: () => onLike(candidates.first.id),
                  onSkip: () => onSkip(candidates.first.id),
                  onDetails: () => onDetails(candidates.first),
                ),
                if (candidates.length > 1) ...[
                  const SizedBox(height: 14),
                  ...candidates
                      .skip(1)
                      .take(2)
                      .map(
                        (candidate) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _MiniCandidateCard(
                            candidate: candidate,
                            onTap: () => onDetails(candidate),
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CompactCandidatesList extends StatelessWidget {
  const _CompactCandidatesList({
    required this.candidates,
    required this.onDetails,
  });

  final List<TogetherCandidate> candidates;
  final ValueChanged<TogetherCandidate> onDetails;

  @override
  Widget build(BuildContext context) {
    if (candidates.isEmpty) {
      return const _EmptyState(text: 'Лайков пока нет.');
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      itemBuilder: (context, index) {
        final candidate = candidates[index];
        return _MiniCandidateCard(
          candidate: candidate,
          onTap: () => onDetails(candidate),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemCount: candidates.length,
    );
  }
}

class _HeroCandidateCard extends StatelessWidget {
  const _HeroCandidateCard({
    required this.candidate,
    required this.onLike,
    required this.onSkip,
    required this.onDetails,
  });

  final TogetherCandidate candidate;
  final VoidCallback onLike;
  final VoidCallback onSkip;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final imageAspectRatio = constraints.maxWidth >= 620 ? 1.45 : 0.86;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                color: Color(0x15000000),
                blurRadius: 22,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: imageAspectRatio,
                        child: RemoteImage(imageUrl: candidate.imageUrl),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.58),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _candidateTitle(candidate),
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                                if (candidate.isOnline) ...[
                                  const SizedBox(width: 6),
                                  const CircleAvatar(
                                    radius: 4,
                                    backgroundColor: Color(0xFF68D76D),
                                  ),
                                ],
                              ],
                            ),
                            if (candidate.city.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                candidate.city,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            if (candidate.tags.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: candidate.tags
                                    .map(
                                      (tag) =>
                                          _SoftChip(label: tag, dark: true),
                                    )
                                    .toList(growable: false),
                              ),
                            ],
                            if (candidate.bio.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(
                                candidate.bio,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        label: 'Пропустить',
                        icon: Icons.close_rounded,
                        onTap: onSkip,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionButton(
                        label: 'Подробнее',
                        icon: Icons.info_outline_rounded,
                        onTap: onDetails,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionButton(
                        label: 'Интересно',
                        icon: Icons.favorite_rounded,
                        isPrimary: true,
                        onTap: onLike,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MiniCandidateCard extends StatelessWidget {
  const _MiniCandidateCard({required this.candidate, required this.onTap});

  final TogetherCandidate candidate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _colorFromHex(candidate.highlightColorHex);

    final borderRadius = BorderRadius.circular(22);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 84,
                    height: 84,
                    child: RemoteImage(imageUrl: candidate.imageUrl),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _candidateTitle(candidate),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (candidate.eventTitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          candidate.eventTitle,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      if (candidate.statusLabel.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _StatusChip(
                          label: candidate.statusLabel,
                          color: statusColor,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EventsList extends StatelessWidget {
  const _EventsList({
    required this.events,
    required this.eventToggles,
    required this.onToggle,
  });

  final List<TogetherEvent> events;
  final Map<String, bool> eventToggles;
  final void Function(String id, bool value) onToggle;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const _EmptyState(text: 'Здесь пока пусто.');
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      itemBuilder: (context, index) {
        final event = events[index];
        return _EventCard(
          event: event,
          lookingForCompany: eventToggles[event.id] ?? event.lookingForCompany,
          onToggle: (value) => onToggle(event.id, value),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemCount: events.length,
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.lookingForCompany,
    required this.onToggle,
  });

  final TogetherEvent event;
  final bool lookingForCompany;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: RemoteImage(imageUrl: event.imageUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.dateLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            event.location,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _StatusChip(
                      label: event.chipLabel,
                      color: _colorFromHex(event.chipColorHex),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _TinyOutlinedAction(label: event.primaryActionLabel),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TinyOutlinedAction(label: event.secondaryActionLabel),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                value: lookingForCompany,
                onChanged: onToggle,
                activeThumbColor: colorScheme.primary,
                activeTrackColor: colorScheme.primaryContainer,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PublicProfileSheet extends StatefulWidget {
  const _PublicProfileSheet({required this.apiClient, required this.userId});

  final ArtConnectApiClient apiClient;
  final String userId;

  @override
  State<_PublicProfileSheet> createState() => _PublicProfileSheetState();
}

class _PublicProfileSheetState extends State<_PublicProfileSheet> {
  late Future<PublicUserProfile> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = widget.apiClient.fetchPublicProfile(widget.userId);
  }

  Future<void> _report() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _ReportDialog(),
    );
    if (reason == null) {
      return;
    }
    setState(() {
      _busy = true;
    });
    try {
      await widget.apiClient.reportUser(widget.userId, reason: reason);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Жалоба отправлена.')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _block() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Заблокировать пользователя'),
        content: const Text('Вы больше не будете видеть друг друга.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Заблокировать'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    setState(() {
      _busy = true;
    });
    try {
      await widget.apiClient.blockUser(widget.userId);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _openContact(ProfileContact contact) async {
    if (contact.url.isEmpty) {
      return;
    }
    final ok = await launchUrlString(
      contact.url,
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть ссылку.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 14,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: FutureBuilder<PublicUserProfile>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _ErrorState(
                title: 'Не удалось открыть профиль',
                details: '${snapshot.error}',
                onRetry: () async {
                  final next = widget.apiClient.fetchPublicProfile(
                    widget.userId,
                  );
                  setState(() {
                    _future = next;
                  });
                  await next;
                },
              );
            }

            final profile = snapshot.data!;
            final theme = Theme.of(context);
            final hasAvatar = profile.avatarUrl.isNotEmpty;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Профиль',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _busy ? null : _report,
                      icon: const Icon(Icons.flag_outlined),
                    ),
                    IconButton(
                      onPressed: _busy ? null : _block,
                      icon: const Icon(Icons.block_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hasAvatar)
                            ClipOval(
                              child: SizedBox(
                                width: 82,
                                height: 82,
                                child: RemoteImage(imageUrl: profile.avatarUrl),
                              ),
                            )
                          else
                            CircleAvatar(
                              radius: 41,
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHighest,
                              child: Icon(
                                Icons.person_outline_rounded,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.title,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (profile.cityName.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    profile.cityName,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                                if (profile.isMaster) ...[
                                  const SizedBox(height: 8),
                                  const _PublicChip(label: 'Мастер'),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (profile.about.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(
                          profile.about,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.4,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (profile.interests.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: profile.interests
                              .map((item) => _PublicChip(label: item))
                              .toList(growable: false),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        'Контакты',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (!profile.hasMutualInterest)
                        Text(
                          'Контакты доступны после взаимного интереса.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        )
                      else if (profile.contacts.isEmpty)
                        Text(
                          'Контакты не заполнены.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: profile.contacts
                              .map(
                                (contact) => OutlinedButton.icon(
                                  onPressed: () => _openContact(contact),
                                  icon: const Icon(Icons.link_rounded),
                                  label: Text(contact.label),
                                ),
                              )
                              .toList(growable: false),
                        ),
                      if (profile.masterProfile != null) ...[
                        const SizedBox(height: 20),
                        Text(
                          profile.masterProfile!.studioTitle.isEmpty
                              ? 'Мастер'
                              : profile.masterProfile!.studioTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (profile.masterProfile!.portfolioUrl.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () => launchUrlString(
                              profile.masterProfile!.portfolioUrl,
                              mode: LaunchMode.externalApplication,
                            ),
                            icon: const Icon(Icons.open_in_new_rounded),
                            label: const Text('Портфолио'),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _controller.text.trim();
    if (reason.isEmpty) {
      setState(() {
        _error = 'Укажите причину жалобы.';
      });
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Пожаловаться'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Причина'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Отправить')),
      ],
    );
  }
}

class _PublicChip extends StatelessWidget {
  const _PublicChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: isPrimary ? colorScheme.primary : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isPrimary
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isPrimary ? Colors.white : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isPrimary
                      ? Colors.white
                      : colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TinyOutlinedAction extends StatelessWidget {
  const _TinyOutlinedAction({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF3F3A35),
          ),
        ),
      ),
    );
  }
}

class _SoftChip extends StatelessWidget {
  const _SoftChip({required this.label, this.dark = false});

  final String label;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: dark
            ? Colors.white.withValues(alpha: 0.18)
            : Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: dark ? Colors.white : Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.title,
    required this.details,
    required this.onRetry,
  });

  final String title;
  final String details;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              details,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}

Color _colorFromHex(String value) {
  final normalized = value.replaceFirst('#', '');
  final buffer = StringBuffer();
  if (normalized.length == 6) {
    buffer.write('ff');
  }
  buffer.write(normalized);
  final parsed = int.tryParse(buffer.toString(), radix: 16);
  if (parsed == null) {
    return const Color(0xFFE8E8ED);
  }
  return Color(parsed);
}

String _candidateTitle(TogetherCandidate candidate) {
  if (candidate.age <= 0) {
    return candidate.name;
  }
  return '${candidate.name}, ${candidate.age}';
}

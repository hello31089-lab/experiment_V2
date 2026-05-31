import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../core/layout/adaptive_page.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/art_connect_api_client.dart';
import '../../domain/models/event_item.dart';
import '../widgets/remote_image.dart';

class EventDetailsPage extends StatefulWidget {
  const EventDetailsPage({
    this.event,
    this.eventId,
    required this.apiClient,
    super.key,
  }) : assert(event != null || eventId != null);

  final EventItem? event;
  final String? eventId;
  final ArtConnectApiClient apiClient;

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  EventItem? _event;
  bool _busy = false;
  bool _loadingEvent = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _event = widget.event;
    if (widget.event == null) {
      _loadingEvent = true;
      _loadEventById(widget.eventId!);
    } else {
      _loadDetails();
    }
  }

  Future<void> _loadDetails() async {
    final event = _event;
    if (event == null) {
      return;
    }

    try {
      final details = await widget.apiClient.fetchEventDetail(event.id);
      if (mounted) {
        setState(() {
          _event = details;
        });
      }
    } on ApiException {
      // Keep passed event if detail request fails.
    }
  }

  Future<void> _loadEventById(String eventId) async {
    try {
      final details = await widget.apiClient.fetchEventDetail(eventId);
      if (mounted) {
        setState(() {
          _event = details;
          _loadingEvent = false;
          _loadError = null;
        });
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _loadingEvent = false;
          _loadError = error.message;
        });
      }
    }
  }

  Future<void> _toggleFavorite() async {
    await _runAction(() async {
      final event = _event!;
      _event = await widget.apiClient.setFavorite(
        event.id,
        isFavorite: !event.isFavorite,
      );
    });
  }

  Future<void> _toggleCompanySearch() async {
    await _runAction(() async {
      final event = _event!;
      _event = await widget.apiClient.setCompanySearch(
        event.id,
        isLookingForCompany: !event.isLookingForCompany,
      );
    });
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _busy = true;
    });

    try {
      await action();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingEvent && _event == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_loadError != null && _event == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Не удалось загрузить мероприятие',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _loadError!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: widget.eventId == null
                        ? null
                        : () {
                            setState(() {
                              _loadingEvent = true;
                              _loadError = null;
                            });
                            _loadEventById(widget.eventId!);
                          },
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final event = _event!;
    final facts = [
      if (event.matchText != null && event.matchText!.isNotEmpty)
        _FactColumn(value: event.matchText!, label: 'Идут'),
      if (event.likesText != null && event.likesText!.isNotEmpty)
        _FactColumn(value: event.likesText!, label: 'Ищут компанию'),
    ];

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: colorScheme.surface,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: _busy ? null : _toggleFavorite,
                    icon: Icon(
                      event.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: event.heroTag,
                    child: RemoteImage(imageUrl: event.imageUrl),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.10),
                          Colors.black.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AdaptivePage(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (event.subtitle.isNotEmpty)
                          _SoftBadge(label: event.subtitle),
                        if (event.priceLabel != null)
                          _SoftBadge(label: event.priceLabel!, isAccent: true),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      event.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.calendar_month_rounded,
                      text: event.schedule,
                    ),
                    const SizedBox(height: 10),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: event.location,
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 18,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '\u041e \u043c\u0435\u0440\u043e\u043f\u0440\u0438\u044f\u0442\u0438\u0438',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            event.description ??
                                '\u041e\u043f\u0438\u0441\u0430\u043d\u0438\u0435 \u0441\u043a\u043e\u0440\u043e \u043f\u043e\u044f\u0432\u0438\u0442\u0441\u044f.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                          if (event.tags.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: event.tags
                                  .map((tag) => _SoftBadge(label: tag))
                                  .toList(growable: false),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (facts.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x12000000),
                              blurRadius: 18,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          children: facts
                              .map((fact) => Expanded(child: fact))
                              .toList(growable: false),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _busy
                      ? null
                      : () {
                          final ticketUrl = event.ticketUrl;
                          if (ticketUrl != null && ticketUrl.isNotEmpty) {
                            launchUrlString(
                              ticketUrl,
                              mode: LaunchMode.externalApplication,
                            );
                          } else {
                            _toggleCompanySearch();
                          }
                        },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    event.ticketUrl != null && event.ticketUrl!.isNotEmpty
                        ? 'Купить билет'
                        : event.primaryActionLabel,
                  ),
                ),
              ),
              if (event.secondaryActionLabel.isNotEmpty) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy ? null : _toggleCompanySearch,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      event.isLookingForCompany
                          ? 'Не ищу компанию'
                          : event.secondaryActionLabel,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _FactColumn extends StatelessWidget {
  const _FactColumn({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SoftBadge extends StatelessWidget {
  const _SoftBadge({required this.label, this.isAccent = false});

  final String label;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isAccent ? colorScheme.primaryContainer : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isAccent
              ? colorScheme.primaryContainer
              : colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: isAccent ? colorScheme.primary : colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

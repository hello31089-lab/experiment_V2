import 'package:flutter/material.dart';

import '../../../../core/network/art_connect_api_client.dart';
import '../../../notifications/presentation/notifications_page.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    required this.selectedCityName,
    required this.onSelectCity,
    required this.onRequestLocation,
    required this.apiClient,
    this.isLocating = false,
    this.unreadNotifications = 0,
    this.onNotificationsClosed,
    super.key,
  });

  final String selectedCityName;
  final VoidCallback? onSelectCity;
  final VoidCallback? onRequestLocation;
  final ArtConnectApiClient apiClient;
  final bool isLocating;
  final int unreadNotifications;
  final Future<void> Function()? onNotificationsClosed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '\u041a\u0443\u0434\u0430 \u043f\u043e\u0439\u0434\u0435\u043c '
                  '\u0441\u0435\u0433\u043e\u0434\u043d\u044f\u003f',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              _HeaderIconButton(
                icon: Icons.notifications_none_rounded,
                badgeCount: unreadNotifications,
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => NotificationsPage(apiClient: apiClient),
                    ),
                  );
                  final onClosed = onNotificationsClosed;
                  if (context.mounted && onClosed != null) {
                    await onClosed();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onSelectCity,
                    child: Ink(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              selectedCityName,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          if (onSelectCity != null) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 48,
                height: 48,
                child: IconButton(
                  onPressed: isLocating ? null : onRequestLocation,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  icon: isLocating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, size: 20),
                  tooltip:
                      '\u041e\u043f\u0440\u0435\u0434\u0435\u043b\u0438\u0442\u044c '
                      '\u0433\u043e\u0440\u043e\u0434',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.onPressed,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: onPressed,
            icon: Icon(icon, size: 22),
            style: IconButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              padding: EdgeInsets.zero,
            ),
            tooltip: '',
          ),
          if (badgeCount > 0)
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  badgeCount > 9 ? '9+' : '$badgeCount',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

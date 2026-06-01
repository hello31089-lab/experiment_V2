import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/layout/adaptive_page.dart';
import '../../../../core/network/art_connect_api_client.dart';
import '../../domain/models/city_item.dart';
import '../../domain/models/event_item.dart';
import '../widgets/city_picker_sheet.dart';
import '../widgets/event_card.dart';
import '../widgets/featured_event_banner.dart';
import '../widgets/home_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({required this.apiClient, super.key});

  final ArtConnectApiClient apiClient;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<_HomeFeed> _future;
  CityItem? _selectedCity;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _future = _loadFeed();
  }

  Future<_HomeFeed> _loadFeed() async {
    final cities = await widget.apiClient.fetchCities();
    final savedCity = await widget.apiClient.fetchCurrentCity();
    final currentCity = savedCity ?? _defaultCity(cities);
    _selectedCity ??= currentCity;

    final cityId = _selectedCity?.id;
    final banners = await widget.apiClient.fetchHomeBanners(cityId: cityId);
    final events = await widget.apiClient.fetchHomeEvents(cityId: cityId);
    final summary = await widget.apiClient.fetchNotificationsSummary();

    return _HomeFeed(
      cities: cities,
      selectedCity: _selectedCity ?? currentCity,
      banners: banners,
      events: events,
      unreadNotifications: summary.unreadCount,
    );
  }

  Future<void> _reload() async {
    final next = _loadFeed();
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _openCityPicker(
    List<CityItem> cities,
    CityItem selectedCity,
  ) async {
    if (cities.isEmpty) {
      _showMessage('Список городов недоступен.');
      return;
    }

    final pickedCity = await showModalBottomSheet<CityItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) {
        return FractionallySizedBox(
          heightFactor: 0.84,
          child: CityPickerSheet(cities: cities, selectedCity: selectedCity),
        );
      },
    );

    if (pickedCity == null) {
      return;
    }

    await widget.apiClient.saveCurrentCity(pickedCity.id);
    setState(() {
      _selectedCity = pickedCity;
    });
    await _reload();
  }

  Future<void> _requestLocation(List<CityItem> cities) async {
    if (cities.isEmpty) {
      _showMessage('Список городов недоступен.');
      return;
    }

    setState(() {
      _isLocating = true;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage('Включите геолокацию на устройстве.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showMessage('Без разрешения не получится определить город.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Разрешение на геолокацию заблокировано. Разрешите в настройках.',
        );
        // Попробуем открыть настройки приложения, если доступно
        try {
          await Geolocator.openAppSettings();
        } catch (_) {
          // ignore
        }
        return;
      }

      // Попробуем сначала получить последнее известное положение — это быстрее
      Position? position = await Geolocator.getLastKnownPosition();

      // Если нет — запросим текущее положение с ограничением по времени
      if (position == null) {
        try {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.best,
            ),
          ).timeout(const Duration(seconds: 8));
        } catch (_) {
          // таймаут или другие ошибки — будем обрабатывать ниже
        }
      }

      if (position == null) {
        _showMessage('Не удалось получить позицию устройства.');
        return;
      }

      final nearestCity = _findNearestCity(
        cities: cities,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      await widget.apiClient.saveCurrentCity(nearestCity.id);
      if (!mounted) return;

      setState(() {
        _selectedCity = nearestCity;
      });
      await _reload();
      _showMessage('Город определён: ${nearestCity.name}');
    } catch (e) {
      _showMessage('Не удалось определить город.');
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  CityItem _findNearestCity({
    required List<CityItem> cities,
    required double latitude,
    required double longitude,
  }) {
    CityItem nearest = cities.first;
    var nearestDistance = double.infinity;

    for (final city in cities) {
      if (city.latitude == null || city.longitude == null) {
        continue;
      }

      final distance = Geolocator.distanceBetween(
        latitude,
        longitude,
        city.latitude!,
        city.longitude!,
      );

      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearest = city;
      }
    }

    return nearest;
  }

  CityItem? _defaultCity(List<CityItem> cities) {
    if (cities.isEmpty) {
      return null;
    }

    return cities.firstWhere(
      (city) => city.isDefault,
      orElse: () => cities.first,
    );
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<_HomeFeed>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _HomeErrorState(
                details: '${snapshot.error}',
                onRetry: _reload,
              );
            }

            final data = snapshot.data!;
            _selectedCity = data.selectedCity;

            return Column(
              children: [
                HomeHeader(
                  selectedCityName:
                      data.selectedCity?.name ?? 'Город не выбран',
                  onSelectCity: data.selectedCity == null
                      ? null
                      : () => _openCityPicker(data.cities, data.selectedCity!),
                  onRequestLocation: data.cities.isEmpty
                      ? null
                      : () => _requestLocation(data.cities),
                  isLocating: _isLocating,
                  unreadNotifications: data.unreadNotifications,
                  apiClient: widget.apiClient,
                  onNotificationsClosed: _reload,
                ),
                if (data.banners.isNotEmpty) ...[
                  FeaturedEventsCarousel(
                    events: data.banners,
                    apiClient: widget.apiClient,
                  ),
                  const SizedBox(height: 8),
                ],
                Expanded(
                  child: data.events.isEmpty
                      ? const Center(child: Text('Событий пока нет.'))
                      : AdaptiveEventList(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          itemCount: data.events.length,
                          itemBuilder: (context, index) {
                            return EventCard(
                              event: data.events[index],
                              apiClient: widget.apiClient,
                            );
                          },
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

class _HomeFeed {
  const _HomeFeed({
    required this.cities,
    required this.selectedCity,
    required this.banners,
    required this.events,
    required this.unreadNotifications,
  });

  final List<CityItem> cities;
  final CityItem? selectedCity;
  final List<EventItem> banners;
  final List<EventItem> events;
  final int unreadNotifications;
}

class _HomeErrorState extends StatelessWidget {
  const _HomeErrorState({required this.details, required this.onRetry});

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
              'Не удалось загрузить главную',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(details, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}

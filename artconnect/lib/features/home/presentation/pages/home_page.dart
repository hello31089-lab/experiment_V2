import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/home_mock_data.dart';
import '../widgets/city_picker_sheet.dart';
import '../widgets/event_card.dart';
import '../widgets/featured_event_banner.dart';
import '../widgets/home_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late HomeCity _selectedCity;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _selectedCity = HomeMockData.cities.first;
  }

  Future<void> _openCityPicker() async {
    final pickedCity = await showModalBottomSheet<HomeCity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) {
        return FractionallySizedBox(
          heightFactor: 0.84,
          child: CityPickerSheet(
            cities: HomeMockData.cities,
            selectedCity: _selectedCity,
          ),
        );
      },
    );

    if (pickedCity == null) {
      return;
    }

    setState(() {
      _selectedCity = pickedCity;
    });
  }

  Future<void> _requestLocation() async {
    setState(() {
      _isLocating = true;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage(
          '\u0412\u043a\u043b\u044e\u0447\u0438\u0442\u0435 '
          '\u0433\u0435\u043e\u043b\u043e\u043a\u0430\u0446\u0438\u044e '
          '\u043d\u0430 \u0442\u0435\u043b\u0435\u0444\u043e\u043d\u0435.',
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage(
          '\u0411\u0435\u0437 \u0440\u0430\u0437\u0440\u0435\u0448\u0435\u043d\u0438\u044f '
          '\u043d\u0435 \u043f\u043e\u043b\u0443\u0447\u0438\u0442\u0441\u044f '
          '\u043e\u043f\u0440\u0435\u0434\u0435\u043b\u0438\u0442\u044c '
          '\u0433\u043e\u0440\u043e\u0434.',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          '\u0414\u043e\u0441\u0442\u0443\u043f \u043a '
          '\u0433\u0435\u043e\u043b\u043e\u043a\u0430\u0446\u0438\u0438 '
          '\u0437\u0430\u043f\u0440\u0435\u0449\u0435\u043d. '
          '\u0420\u0430\u0437\u0440\u0435\u0448\u0438\u0442\u0435 '
          '\u0435\u0433\u043e \u0432 \u043d\u0430\u0441\u0442\u0440\u043e\u0439\u043a\u0430\u0445.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      final nearestCity = _findNearestCity(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _selectedCity = nearestCity;
      });

      _showMessage(
        '\u0413\u043e\u0440\u043e\u0434 \u043e\u043f\u0440\u0435\u0434\u0435\u043b\u0435\u043d: '
        '${nearestCity.name}',
      );
    } catch (_) {
      _showMessage(
        '\u041d\u0435 \u0443\u0434\u0430\u043b\u043e\u0441\u044c '
        '\u043e\u043f\u0440\u0435\u0434\u0435\u043b\u0438\u0442\u044c '
        '\u0433\u043e\u0440\u043e\u0434.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  HomeCity _findNearestCity({
    required double latitude,
    required double longitude,
  }) {
    HomeCity nearestCity = HomeMockData.cities.first;
    double nearestDistance = double.infinity;

    for (final city in HomeMockData.cities) {
      final distance = Geolocator.distanceBetween(
        latitude,
        longitude,
        city.latitude,
        city.longitude,
      );

      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearestCity = city;
      }
    }

    return nearestCity;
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
    final cityFeaturedEvents = HomeMockData.featuredEvents
        .where((event) => event.location == _selectedCity.name)
        .toList(growable: false);
    final featuredEvents = cityFeaturedEvents.length > 1
        ? cityFeaturedEvents
        : HomeMockData.featuredEvents;
    final events = HomeMockData.events;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HomeHeader(
              selectedCityName: _selectedCity.name,
              onSelectCity: _openCityPicker,
              onRequestLocation: _requestLocation,
              isLocating: _isLocating,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                children: [
                  FeaturedEventsCarousel(events: featuredEvents),
                  const SizedBox(height: 14),
                  for (final event in events) ...[
                    EventCard(event: event),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

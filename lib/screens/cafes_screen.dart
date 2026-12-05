import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../cafe.dart';

class CafesScreen extends StatefulWidget {
  const CafesScreen({super.key});

  @override
  State<CafesScreen> createState() => _CafesScreenState();
}

class _CafesScreenState extends State<CafesScreen> {
  Position? position;
  String? error;
  bool approximate = false;
  bool _locationOff = false;
  bool _canOpenSettings = false;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  // The lecture's function: all four checks. Only the last line changed (timeLimit).
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, '
              'we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  Future<void> _locate() async {
    try {
      final p = await _determinePosition();
      final acc = await Geolocator.getLocationAccuracy();
      if (!mounted) return;
      setState(() {
        position = p;
        approximate = acc == LocationAccuracyStatus.reduced;
      });
    } on TimeoutException {
      // must come BEFORE the general catch
      if (!mounted) return;
      setState(() {
        error = 'No fix in 15 s. Try near a window.';
        _locationOff = false;
        _canOpenSettings = false;
      });
    } catch (e) {
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      final perm = await Geolocator.checkPermission();
      if (!mounted) return;
      setState(() {
        error = '$e'; // the Future.error text
        _locationOff = !serviceOn;
        _canOpenSettings = !serviceOn || perm == LocationPermission.deniedForever;
      });
    }
  }

  void _tryAgain() {
    setState(() {
      position = null;
      error = null;
    });
    _locate();
  }

  void _openSettings() {
    if (_locationOff) {
      Geolocator.openLocationSettings();
    } else {
      Geolocator.openAppSettings();
    }
  }

  double _distanceTo(Cafe c) => Geolocator.distanceBetween(
      position!.latitude, position!.longitude, c.lat, c.lng); // metres

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (position == null && error == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_off, size: 40),
              const SizedBox(height: 12),
              Text(error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                  onPressed: _tryAgain, child: const Text('Try again')),
              if (_canOpenSettings)
                TextButton(
                    onPressed: _openSettings,
                    child: const Text('Open settings')),
            ],
          ),
        ),
      );
    } else {
      final sorted = [...cafes]
        ..sort((a, b) => _distanceTo(a).compareTo(_distanceTo(b)));

      body = Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Accuracy: ± ${position!.accuracy.round()} m',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          if (approximate)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(8),
              color: Colors.orange.shade100,
              child: const Text(
                  'Approximate location is on. Check In needs Precise location.'),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: sorted.length,
              itemBuilder: (context, i) {
                final c = sorted[i];
                final m = _distanceTo(c);
                final km = (m / 1000).toStringAsFixed(2);
                return ListTile(
                  leading: const Icon(Icons.local_cafe),
                  title: Text(c.name),
                  subtitle: Text('$km km away'),
                  trailing: ElevatedButton(
                    onPressed: !approximate && m <= 100
                        ? () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('Checked in at ${c.name}')),
                    )
                        : null, // disabled
                    child: const Text('Check In'),
                  ),
                );
              },
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Cafes Near You')),
      body: body,
    );
  }
}

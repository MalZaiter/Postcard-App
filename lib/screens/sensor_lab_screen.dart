import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../calibration_store.dart';

class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  List<double> _offsets = [0.0, 0.0, 0.0];
  bool _calibrating = false;

  // Created once, so setState doesn't resubscribe
  late final Stream<AccelerometerEvent> _accel;
  late final Stream<GyroscopeEvent> _gyro;

  @override
  void initState() {
    super.initState();
    _accel = accelerometerEventStream();
    _gyro = gyroscopeEventStream();
    _loadOffsets();
  }

  Future<void> _loadOffsets() async {
    final offsets = await CalibrationStore.load();
    if (!mounted) return;
    setState(() => _offsets = offsets);
  }

  Future<void> _calibrateSensors() async {
    setState(() => _calibrating = true); // button off

    try {
      final samples = await _accel
          .take(50)
          .timeout(const Duration(seconds: 5))
          .toList();

      double sx = 0, sy = 0, sz = 0;
      for (final s in samples) {
        sx += s.x;
        sy += s.y;
        sz += s.z;
      }
      final n = samples.length;

      final offsets = [sx / n - 0, sy / n - 0, sz / n - 9.81];

      await CalibrationStore.save(offsets);

      if (!mounted) return;
      setState(() => _offsets = offsets);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sensors calibrated successfully!')),
      );
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No sensor data received. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _calibrating = false); // button on
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Lab')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Accelerometer (m/s²)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            StreamBuilder<AccelerometerEvent>(
              stream: _accel,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for accelerometer data...');
                }
                final a = snapshot.data!;
                return Text(
                  'X: ${(a.x - _offsets[0]).toStringAsFixed(2)}  '
                      'Y: ${(a.y - _offsets[1]).toStringAsFixed(2)}  '
                      'Z: ${(a.z - _offsets[2]).toStringAsFixed(2)}',
                );
              },
            ),
            const SizedBox(height: 4),
            Text(
              'Offsets: ${_offsets[0].toStringAsFixed(2)}, '
                  '${_offsets[1].toStringAsFixed(2)}, '
                  '${_offsets[2].toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            const Text(
              'Gyroscope (rad/s)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            StreamBuilder<GyroscopeEvent>(
              stream: _gyro,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for gyroscope data...');
                }
                final g = snapshot.data!;
                return Text(
                  'X: ${g.x.toStringAsFixed(2)}  '
                      'Y: ${g.y.toStringAsFixed(2)}  '
                      'Z: ${g.z.toStringAsFixed(2)}',
                );
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _calibrating ? null : _calibrateSensors,
              child: Text(
                _calibrating ? 'Calibrating...' : 'Calibrate Sensors',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
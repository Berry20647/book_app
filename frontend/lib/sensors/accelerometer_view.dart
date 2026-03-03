import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

class AccelerometerView extends StatefulWidget {
  const AccelerometerView({super.key});

  @override
  State<AccelerometerView> createState() => _AccelerometerViewState();
}

class _AccelerometerViewState extends State<AccelerometerView> {
  AccelerometerEvent? _event;
  final _streamSubscriptions = <StreamSubscription<dynamic>>[];
  bool _autoRotateEnabled = true;
  bool _isLandscape = false;
  static const double _tiltThreshold = 5.0;
  DateTime _lastOrientationChange = DateTime.now();

  @override
  void initState() {
    super.initState();
    _streamSubscriptions.add(
      accelerometerEventStream().listen(
        (AccelerometerEvent event) {
          setState(() {
            _event = event;
          });
          if (_autoRotateEnabled) {
            _handleAutoRotation(event);
          }
        },
        onError: (e) {
          if (!mounted) {
            return;
          }
          showDialog(
            context: context,
            builder: (context) {
              return const AlertDialog(
                title: Text("Sensor Not Found"),
                content: Text(
                  "It seems that your device doesn't support Accelerometer Sensor",
                ),
              );
            },
          );
        },
        cancelOnError: true,
      ),
    );
  }

  void _handleAutoRotation(AccelerometerEvent event) {
    final now = DateTime.now();
    if (now.difference(_lastOrientationChange) <
        const Duration(milliseconds: 500)) return;

    final absX = event.x.abs();
    final absY = event.y.abs();

    if (absX > _tiltThreshold && absX > absY && !_isLandscape) {
      _isLandscape = true;
      _lastOrientationChange = now;
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else if (absY > _tiltThreshold && absY > absX && _isLandscape) {
      _isLandscape = false;
      _lastOrientationChange = now;
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  @override
  void dispose() {
    for (final subscription in _streamSubscriptions) {
      subscription.cancel();
    }
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  String _getOrientation() {
    if (_event == null) return 'Unknown';
    final absX = _event!.x.abs();
    final absY = _event!.y.abs();
    if (absX > _tiltThreshold && absX > absY) return 'Landscape';
    if (absY > _tiltThreshold && absY > absX) return 'Portrait';
    return 'Flat';
  }

  @override
  Widget build(BuildContext context) {
    final orientation = _getOrientation();
    final tiltAngle = _event != null
        ? (atan2(_event!.x, _event!.y) * 180 / pi)
        : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Accelerometer')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      'Accelerometer Data',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    _buildDataRow(
                        'X', _event?.x.toStringAsFixed(2) ?? 'N/A', Colors.red),
                    const SizedBox(height: 8),
                    _buildDataRow('Y', _event?.y.toStringAsFixed(2) ?? 'N/A',
                        Colors.green),
                    const SizedBox(height: 8),
                    _buildDataRow('Z', _event?.z.toStringAsFixed(2) ?? 'N/A',
                        Colors.blue),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      'Auto Screen Rotation',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Transform.rotate(
                      angle: tiltAngle * pi / 180,
                      child: Icon(
                        orientation == 'Landscape'
                            ? Icons.stay_current_landscape
                            : Icons.stay_current_portrait,
                        size: 80,
                        color: _autoRotateEnabled
                            ? Colors.green.shade700
                            : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Orientation: $orientation',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: orientation == 'Landscape'
                            ? Colors.orange
                            : Colors.green.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tilt: ${tiltAngle.toStringAsFixed(1)}°',
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Auto Rotate'),
                      subtitle: Text(
                        _autoRotateEnabled ? 'Enabled' : 'Disabled',
                      ),
                      value: _autoRotateEnabled,
                      activeTrackColor: Colors.green.shade300,
                      onChanged: (value) {
                        setState(() {
                          _autoRotateEnabled = value;
                          if (!value) {
                            _isLandscape = false;
                            SystemChrome.setPreferredOrientations([
                              DeviceOrientation.portraitUp,
                              DeviceOrientation.portraitDown,
                            ]);
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String axis, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              axis,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontFamily: 'monospace'),
        ),
      ],
    );
  }
}

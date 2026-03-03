import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MagnetometerView extends StatefulWidget {
  const MagnetometerView({super.key});

  @override
  State<MagnetometerView> createState() => _MagnetometerViewState();
}

class _MagnetometerViewState extends State<MagnetometerView> {
  MagnetometerEvent? _event;
  final _streamSubscriptions = <StreamSubscription<dynamic>>[];

  @override
  void initState() {
    super.initState();
    _streamSubscriptions.add(
      magnetometerEventStream().listen(
        (MagnetometerEvent event) {
          setState(() {
            _event = event;
          });
        },
        onError: (e) {
          showDialog(
            context: context,
            builder: (context) {
              return const AlertDialog(
                title: Text("Sensor Not Found"),
                content: Text(
                  "It seems that your device doesn't support Magnetometer Sensor",
                ),
              );
            },
          );
        },
        cancelOnError: true,
      ),
    );
  }

  @override
  void dispose() {
    for (final subscription in _streamSubscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Magnetometer')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Magnetometer Data',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'X: ${_event?.x.toStringAsFixed(2) ?? 'N/A'}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'Y: ${_event?.y.toStringAsFixed(2) ?? 'N/A'}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'Z: ${_event?.z.toStringAsFixed(2) ?? 'N/A'}',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

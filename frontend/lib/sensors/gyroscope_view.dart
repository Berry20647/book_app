import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class GyroscopeView extends StatefulWidget {
  const GyroscopeView({super.key});

  @override
  State<GyroscopeView> createState() => _GyroscopeViewState();
}

class _GyroscopeViewState extends State<GyroscopeView> {
  GyroscopeEvent? _event;
  final _streamSubscriptions = <StreamSubscription<dynamic>>[];

  @override
  void initState() {
    super.initState();
    _streamSubscriptions.add(
      gyroscopeEventStream().listen(
        (GyroscopeEvent event) {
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
                  "It seems that your device doesn't support Gyroscope Sensor",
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
      appBar: AppBar(title: const Text('Gyroscope')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Gyroscope Data',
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

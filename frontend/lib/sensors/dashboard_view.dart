import 'package:flutter/material.dart';
import '../app/constant/app_colors.dart';
import '../app/constant/app_text_styles.dart';
import 'accelerometer_view.dart';
import 'barometer_view.dart';
import 'gyroscope_view.dart';
import 'magnetometer_view.dart';

class SensorDashboardView extends StatelessWidget {
  const SensorDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sensors Dashboard', style: AppTextStyles.headingSmall),
        backgroundColor: AppColors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSensorButton(
              context,
              'Accelerometer',
              Icons.speed,
              Colors.blue,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AccelerometerView()),
              ),
            ),
            const SizedBox(height: 12),
            _buildSensorButton(
              context,
              'Gyroscope',
              Icons.rotate_right,
              Colors.orange,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GyroscopeView()),
              ),
            ),
            const SizedBox(height: 12),
            _buildSensorButton(
              context,
              'Magnetometer',
              Icons.explore,
              Colors.purple,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MagnetometerView()),
              ),
            ),
            const SizedBox(height: 12),
            _buildSensorButton(
              context,
              'Barometer',
              Icons.thermostat,
              Colors.teal,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BarometerView()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}

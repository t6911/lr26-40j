import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const OdometerApp());
}

class OdometerApp extends StatelessWidget {
  const OdometerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Odometer (Flutter)',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const OdometerHome(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class OdometerHome extends StatefulWidget {
  const OdometerHome({super.key});

  @override
  State<OdometerHome> createState() => _OdometerHomeState();
}

class _OdometerHomeState extends State<OdometerHome> {
  StreamSubscription<Position>? _positionStreamSub;
  Position? _lastPosition;
  double _distanceMeters = 0.0;
  bool _tracking = false;
  String _status = 'Инициализация...';

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndStart();
  }

  @override
  void dispose() {
    _positionStreamSub?.cancel();
    super.dispose();
  }

  Future<void> _checkPermissionsAndStart() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _status = 'Служба геолокации отключена. Включите GPS.';
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      setState(() {
        _status = 'Разрешение на геолокацию отклонено.';
      });
      _showPermissionDeniedDialog();
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _status = 'Разрешение на геолокацию отклонено навсегда.';
      });
      _showPermissionDeniedDialog(permanent: true);
      return;
    }

    // Разрешение предоставлено — стартуем подписку на позиции
    setState(() {
      _status = 'Отслеживание...';
    });
    _startPositionStream();
  }

  void _startPositionStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 1, // минимум 1 метр между обновлениями
      // timeLimit не задаём, stream будет постоянным
    );

    _positionStreamSub = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((Position position) {
      if (_lastPosition != null) {
        final double delta = Geolocator.distanceBetween(
          _lastPosition!.latitude,
          _lastPosition!.longitude,
          position.latitude,
          position.longitude,
        );
        setState(() {
          _distanceMeters += delta;
        });
      }
      _lastPosition = position;
      setState(() { _tracking = true; });
    }, onError: (e) {
      setState(() {
        _status = 'Ошибка при получении позиций: $e';
      });
    });
  }

  void _stopTracking() {
    _positionStreamSub?.cancel();
    _positionStreamSub = null;
    setState(() {
      _tracking = false;
      _status = 'Остановлено';
    });
  }

  void _resetDistance() {
    setState(() {
      _distanceMeters = 0.0;
      _lastPosition = null;
    });
  }

  void _showPermissionDeniedDialog({bool permanent = false}) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Нет доступа к геолокации'),
          content: Text(permanent
              ? 'Похоже, вы запретили доступ навсегда. Откройте настройки приложения, чтобы разрешить доступ.'
              : 'Пожалуйста, предоставьте разрешение на использование местоположения.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Закрыть'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await Geolocator.openAppSettings();
              },
              child: const Text('Открыть настройки'),
            ),
          ],
        );
      },
    );
  }

  String _formatDistance(double meters) {
    // Отформатируем красиво: если >1000 м — в км
    if (meters >= 1000.0) {
      final km = meters / 1000.0;
      return '${km.toStringAsFixed(2)} km';
    } else {
      return '${meters.toStringAsFixed(2)} m';
    }
  }

  @override
  Widget build(BuildContext context) {
    final distanceText = _formatDistance(_distanceMeters);
    return Scaffold(
      appBar: AppBar(title: const Text('Odometer (Flutter)')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(
              distanceText,
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Статус: $_status'),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _tracking ? _stopTracking : _checkPermissionsAndStart,
                  child: Text(_tracking ? 'Остановить' : 'Старт'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _resetDistance,
                  child: const Text('Сбросить'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(child: Center(child: Text(
              _lastPosition != null
                ? 'Последняя позиция:\nlat ${_lastPosition!.latitude.toStringAsFixed(6)}, lon ${_lastPosition!.longitude.toStringAsFixed(6)}'
                : 'Позиция не получена',
              textAlign: TextAlign.center,
            ))),
          ],
        ),
      ),
    );
  }
}

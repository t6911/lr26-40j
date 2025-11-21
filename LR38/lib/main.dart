import 'dart:async';
import 'dart:io'; // Для проверки платформы
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Для MethodChannel
import 'package:fluttertoast/fluttertoast.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Broadcast App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  static const platform = MethodChannel('com.example.broadcast/channel');
  Timer? _timer; // Для iOS fallback
  bool _isRegistered = false;

  // Твои имя и фамилия (замени)
  final String fullName = 'Картун Ярослав';

  @override
  void initState() {
    super.initState();
    // Автоматическая регистрация при запуске (как в onResume)
    _registerReceiver();
  }

  @override
  void dispose() {
    _unregisterReceiver();
    super.dispose();
  }

  Future<void> _registerReceiver() async {
    if (Platform.isAndroid) {
      try {
        await platform.invokeMethod('registerReceiver');
        setState(() => _isRegistered = true);
        Fluttertoast.showToast(msg: 'Приёмник зарегистрирован');
      } on PlatformException catch (e) {
        Fluttertoast.showToast(msg: 'Ошибка регистрации: ${e.message}');
      }
    } else if (Platform.isIOS) {
      // Fallback для iOS: таймер каждую минуту
      _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
        Fluttertoast.showToast(msg: 'Ваше имя: $fullName');
      });
      setState(() => _isRegistered = true);
      Fluttertoast.showToast(msg: 'Таймер запущен (iOS)');
    }
  }

  Future<void> _unregisterReceiver() async {
    if (Platform.isAndroid) {
      try {
        await platform.invokeMethod('unregisterReceiver');
        setState(() => _isRegistered = false);
        Fluttertoast.showToast(msg: 'Приёмник отменён');
      } on PlatformException catch (e) {
        Fluttertoast.showToast(msg: 'Ошибка отмены: ${e.message}');
      }
    } else if (Platform.isIOS) {
      _timer?.cancel();
      setState(() => _isRegistered = false);
      Fluttertoast.showToast(msg: 'Таймер остановлен (iOS)');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Лабораторная 38 на Flutter')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_isRegistered ? 'Приёмник активен' : 'Приёмник отключён'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isRegistered ? null : _registerReceiver,
              child: const Text('Зарегистрировать приёмник'),
            ),
            ElevatedButton(
              onPressed: _isRegistered ? _unregisterReceiver : null,
              child: const Text('Отменить регистрацию'),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'In-App Widget Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

// ====================================================================
// 1. КЛАСС УПРАВЛЕНИЯ ДАННЫМИ (АНАЛОГ Shared Preferences)
// ====================================================================

class WidgetData extends ChangeNotifier {
  static const String _textKey = 'widget_custom_text';
  String _currentText = 'Начальный текст';

  String get currentText => _currentText;

  // Загружает данные при запуске
  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _currentText = prefs.getString(_textKey) ?? 'Начальный текст';
    notifyListeners();
  }

  // Сохраняет данные и уведомляет слушателей (виджеты)
  Future<void> saveText(String newText) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_textKey, newText);
    _currentText = newText;
    notifyListeners(); // Обновляет все виджеты, слушающие этот класс
  }
}


// ====================================================================
// ГЛАВНЫЙ ЭКРАН (Отображает наш виджет и управляет состоянием)
// ====================================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WidgetData _dataManager = WidgetData();

  @override
  void initState() {
    super.initState();
    // Загружаем сохраненный текст при старте приложения
    _dataManager.loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Демо In-App Виджета')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Это главный экран приложения. Ниже расположен имитация Home Screen Widget:',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              // Передаем менеджер данных нашему виджету
              MyInAppWidget(dataManager: _dataManager),
            ],
          ),
        ),
      ),
    );
  }
}


// ====================================================================
// 2. ВНУТРЕННИЙ ВИДЖЕТ (АНАЛОГ MyWidget)
// ====================================================================

class MyInAppWidget extends StatelessWidget {
  final WidgetData dataManager;
  
  const MyInAppWidget({required this.dataManager, super.key});

  // Функция открытия экрана конфигурации
  void _openConfigScreen(BuildContext context) {
    // Navigator.push имитирует вызов Activity конфигурации
    Navigator.push(
      context,
      MaterialPageRoute(
        // Передаем dataManager для сохранения настроек
        builder: (context) => WidgetConfigScreen(dataManager: dataManager),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to changes in WidgetData
    return ListenableBuilder(
      listenable: dataManager,
      builder: (context, child) {
        // Контейнер имитирует фон виджета на рабочем столе
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.blue.shade700, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // TextView из ЛР40, обновляется с помощью dataManager.currentText
              Text(
                dataManager.currentText,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              // Кнопка, запускающая конфигуратор (MyWidgetConfig)
              ElevatedButton(
                onPressed: () => _openConfigScreen(context),
                child: const Text('Настроить Виджет'),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ====================================================================
// 3. ЭКРАН КОНФИГУРАЦИИ (АНАЛОГ MyWidgetConfig Activity)
// ====================================================================

class WidgetConfigScreen extends StatefulWidget {
  final WidgetData dataManager;

  const WidgetConfigScreen({required this.dataManager, super.key});

  @override
  State<WidgetConfigScreen> createState() => _WidgetConfigScreenState();
}

class _WidgetConfigScreenState extends State<WidgetConfigScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Инициализируем поле ввода текущим текстом виджета
    _textController.text = widget.dataManager.currentText;
  }

  // Соответствует логике кнопки "Применить" в MyWidgetConfig
  Future<void> _applyConfiguration() async {
    // 1. Берем значение из EditText
    final newText = _textController.text.isEmpty ? 'Пустой текст' : _textController.text;

    // 2. Сохраняем его. dataManager.saveText()
    //    сохранит в SharedPreferences и вызовет notifyListeners().
    await widget.dataManager.saveText(newText);

    // 3. Закрываем экран конфигурации и возвращаемся к главному экрану
    //    (аналог finish() в Android Activity).
    if (context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Конфигурация Виджета'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Введите новый текст для виджета:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            // Поле ввода (аналог EditText)
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Текст виджета',
              ),
            ),
            const SizedBox(height: 20),
            // Кнопка "Применить" (аналог configWidgetBtn)
            ElevatedButton(
              onPressed: _applyConfiguration,
              child: const Text('Применить и обновить Виджет'),
            ),
          ],
        ),
      ),
    );
  }
}
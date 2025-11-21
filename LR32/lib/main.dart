import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

// =========================================================================
// 1. МОДЕЛЬ ДАННЫХ (Drink)
// =========================================================================

/// Класс-модель для напитка.
class Drink {
  final int id; 
  final String name; 
  final String description; 
  final int imageResourceId; 

  Drink({
    required this.id,
    required this.name,
    required this.description,
    required this.imageResourceId,
  });

  // Преобразование Map (строки из БД) в объект Drink
  factory Drink.fromMap(Map<String, dynamic> map) {
    return Drink(
      id: map['_id'] as int,
      name: map['NAME'] as String,
      description: map['DESCRIPTION'] as String,
      imageResourceId: map['IMAGE_RESOURCE_ID'] as int,
    );
  }
}

// =========================================================================
// 2. ПОМОЩНИК БАЗЫ ДАННЫХ (CoffeeDatabaseHelper)
// =========================================================================

class CoffeeDatabaseHelper {
  static const String DB_NAME = "coffee.db";
  static const int DB_VERSION = 1;
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = await getDatabasesPath();
    final fullPath = join(path, DB_NAME);
    
    return await openDatabase(
      fullPath,
      version: DB_VERSION,
      onCreate: (db, version) async {
        // 1. Создание таблицы DRINK
        await db.execute(
          "CREATE TABLE DRINK ("
          "_id INTEGER PRIMARY KEY AUTOINCREMENT, "
          "NAME TEXT, "
          "DESCRIPTION TEXT, "
          "IMAGE_RESOURCE_ID INTEGER)"
        );
        
        // 2. Вставка начальных данных
        await _insertDrink(db, "Латте", "Кофейный напиток, на основе молока, представляющий собой трёхслойную смесь из пены, молока и кофе эспрессо.", 54543543);
        await _insertDrink(db, "Капучино", "Кофейный напиток итальянской кухни на основе эспрессо с добавлением в него подогретого вспененного молока.", 654334453);
        await _insertDrink(db, "Раф", "Кофейный напиток, готовится путём добавления нагретых паром сливок с небольшим количеством пены в одиночную порцию эспрессо.", 44324234);
      },
      onUpgrade: (db, oldVersion, newVersion) {
        // Логика обновления схемы
      }
    );
  }

  Future<void> _insertDrink(Database db, String name, String description, int resourceId) async {
    await db.insert(
      'DRINK',
      {
        'NAME': name, 
        'DESCRIPTION': description, 
        'IMAGE_RESOURCE_ID': resourceId
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<List<Drink>> getAllDrinks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('DRINK');

    return List.generate(maps.length, (i) {
      return Drink.fromMap(maps[i]);
    });
  }
}

// =========================================================================
// 3. ОСНОВНОЕ ПРИЛОЖЕНИЕ С ТЕМОЙ
// =========================================================================

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CoffeeApp());
}

class CoffeeApp extends StatelessWidget {
  const CoffeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coffee Menu',
      theme: ThemeData(
        // Используем бирюзовый оттенок (Teal) как основу
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal, // Бирюзовый цвет для основы
          primary: Colors.teal[700]!, // Насыщенный бирюзовый
          secondary: Colors.cyanAccent,
          // background: Colors.teal[50], // Очень светлый бирюзовый фон
          surface: Colors.white, // Фон для карточек и элементов
        ),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.teal[700],
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 4,
          titleTextStyle: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        // Стиль для всех ListTile (используется в Card)
        listTileTheme: const ListTileThemeData(
          contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        )
      ),
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// =========================================================================
// 4. ГЛАВНОЕ МЕНЮ (HomeScreen)
// =========================================================================

/// Начальный экран со списком всех команд
class HomeScreen extends StatelessWidget {
  final List<Map<String, dynamic>> commands = [
    {"title": "Список напитков (из SQLite)", "route": DrinksScreen(), "icon": Icons.coffee},
    {"title": "Меню блюд", "route": DishesScreen(), "icon": Icons.bakery_dining},
    {"title": "Список кофеен", "route": CafesScreen(), "icon": Icons.location_on},
  ];

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    
    return Scaffold(
      appBar: AppBar(title: const Text("Главное меню")),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 16),
        itemCount: commands.length,
        itemBuilder: (context, index) {
          return Card(
            color: Theme.of(context).colorScheme.surface,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Icon(
                commands[index]["icon"] as IconData,
                color: primaryColor,
                size: 30,
              ),
              title: Text(
                commands[index]["title"],
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => commands[index]["route"]),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// =========================================================================
// 5. ЭКРАНЫ С ДАННЫМИ
// =========================================================================

// --- DrinksScreen ---

/// Экран с напитками (загружает данные из SQLite)
class DrinksScreen extends StatefulWidget {
  const DrinksScreen({super.key});

  @override
  State<DrinksScreen> createState() => _DrinksScreenState();
}

class _DrinksScreenState extends State<DrinksScreen> {
  final CoffeeDatabaseHelper _dbHelper = CoffeeDatabaseHelper();
  late Future<List<Drink>> _drinksFuture;

  @override
  void initState() {
    super.initState();
    _drinksFuture = _dbHelper.getAllDrinks();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text("Список напитков (SQLite)")),
      body: FutureBuilder<List<Drink>>(
        future: _drinksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.teal));
          } else if (snapshot.hasError) {
            return Center(child: Text("Ошибка загрузки данных из БД: ${snapshot.error}", style: TextStyle(color: Colors.red)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Нет данных о напитках в базе."));
          } else {
            final drinks = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.only(top: 8),
              itemCount: drinks.length,
              itemBuilder: (context, index) {
                final drink = drinks[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    leading: Icon(
                      Icons.local_cafe,
                      color: primaryColor,
                      size: 28,
                    ),
                    title: Text(drink.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(drink.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DrinkDetailScreen(drink: drink),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}

// --- DrinkDetailScreen ---

class DrinkDetailScreen extends StatelessWidget {
  final Drink drink; 
  const DrinkDetailScreen({super.key, required this.drink});

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(drink.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Описание",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              drink.description,
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
            const Divider(height: 40, thickness: 1, color: Colors.teal),
            
            _buildDetailRow(context, Icons.monetization_on, "Цена", "250 руб."),
            _buildDetailRow(context, Icons.local_drink, "Объем", "300 мл"),
            
            const Divider(height: 40, thickness: 1, color: Colors.teal),

            _buildDetailRow(context, Icons.storage, "ID записи в БД", "${drink.id}"),
            _buildDetailRow(context, Icons.image, "ID ресурса", "${drink.imageResourceId}"),
          ],
        ),
      ),
    );
  }
}

// --- DishesScreen ---

/// Экран с блюдами
class DishesScreen extends StatelessWidget {
  final List<Map<String, String>> dishes = [
    {"name": "Чизкейк", "desc": "Классический десерт с сыром"},
    {"name": "Круассан", "desc": "Французская выпечка с маслом"},
    {"name": "Маффин", "desc": "Шоколадный маффин с начинкой"},
  ];

  DishesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text("Меню блюд")),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 8),
        itemCount: dishes.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: ListTile(
              leading: Icon(
                Icons.cake,
                color: primaryColor,
                size: 28,
              ),
              title: Text(dishes[index]["name"]!, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(dishes[index]["desc"]!),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DishDetailScreen(dish: dishes[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class DishDetailScreen extends StatelessWidget {
  final Map<String, String> dish;
  const DishDetailScreen({super.key, required this.dish});

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(dish["name"]!)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Описание",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              dish["desc"]!,
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
            const Divider(height: 40, thickness: 1, color: Colors.teal),
            
            _buildDetailRow(context, Icons.monetization_on, "Цена", "300 руб."),
            _buildDetailRow(context, Icons.scale, "Вес", "120 г"),
          ],
        ),
      ),
    );
  }
}

// --- CafesScreen ---

/// Экран со списком кофеен
class CafesScreen extends StatelessWidget {
  final List<Map<String, String>> cafes = [
    {"name": "Coffee Point", "address": "ул. Ленина, 12", "time": "8:00 - 22:00"},
    {"name": "Aroma Cafe", "address": "пр. Мира, 45", "time": "9:00 - 23:00"},
    {"name": "Bean House", "address": "ул. Пушкина, 7", "time": "7:30 - 21:00"},
  ];

  CafesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text("Список кофеен")),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 8),
        itemCount: cafes.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: ListTile(
              leading: Icon(
                Icons.store,
                color: primaryColor,
                size: 28,
              ),
              title: Text(cafes[index]["name"]!, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text("${cafes[index]["address"]!}\nВремя работы: ${cafes[index]["time"]!}"),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}
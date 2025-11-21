import 'package:flutter/material.dart';

void main() => runApp(CatChatApp());

class CatChatApp extends StatelessWidget {
  const CatChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CatChat',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Widget _currentScreen = InboxScreen();
  String _title = 'Inbox';

  void _selectScreen(String title, Widget screen) {
    setState(() {
      _title = title;
      _currentScreen = screen;
    });
    Navigator.pop(context); // Закрыть Drawer
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/cat.jpg'),
                  fit: BoxFit.cover, // или BoxFit.fill, если хотите растянуть
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundImage: AssetImage('assets/cat.jpg'),
                    radius: 30,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'CatChat',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    'maxgalitskiy@gmail.com',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            ListTile(
              leading: Icon(Icons.inbox),
              title: Text('Сообщения'),
              onTap: () => _selectScreen('Inbox', InboxScreen()),
            ),
            ListTile(
              leading: Icon(Icons.drafts),
              title: Text('Черновики'),
              onTap: () => _selectScreen('Drafts', DraftsScreen()),
            ),
            ListTile(
              leading: Icon(Icons.send),
              title: Text('Отправленные'),
              onTap: () => _selectScreen('Sent', SentScreen()),
            ),
            ListTile(
              leading: Icon(Icons.delete),
              title: Text('Корзина'),
              onTap: () => _selectScreen('Trash', TrashScreen()),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.help),
              title: Text('Помощь'),
              onTap: () => _selectScreen('Help', HelpScreen()),
            ),
            ListTile(
              leading: Icon(Icons.feedback),
              title: Text('Обратная связь'),
              onTap: () => _selectScreen('Feedback', FeedbackScreen()),
            ),
          ],
        ),
      ),
      body: _currentScreen,
    );
  }
}

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) => Center(child: Text('Inbox'));
}

class DraftsScreen extends StatelessWidget {
  const DraftsScreen({super.key});

  @override
  Widget build(BuildContext context) => Center(child: Text('Drafts'));
}

class SentScreen extends StatelessWidget {
  const SentScreen({super.key});

  @override
  Widget build(BuildContext context) => Center(child: Text('Sent Items'));
}

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) => Center(child: Text('Trash'));
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) => Center(child: Text('Help'));
}

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) => Center(child: Text('Feedback'));
}

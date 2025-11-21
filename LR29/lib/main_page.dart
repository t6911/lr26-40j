import 'package:flutter/material.dart';
import 'package:lr29_ca/add_page.dart';
import 'package:lr29_ca/home_page.dart';
import 'package:lr29_ca/pizza_page.dart';
import 'package:lr29_ca/restourant_page.dart';
import 'package:lr29_ca/snacks_page.dart';
import 'package:share_plus/share_plus.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: 1,
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("PizzaAndSnacks"),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (context) => AddPage()));
              },
              icon: Icon(Icons.add),
            ),
            IconButton(
              onPressed: () {
                Share.share("сделал Картун Ярослав 75мс ");
              },
              icon: Icon(Icons.share),
            ),
          ],
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: "Главная"),
              Tab(text: "Пицца"),
              Tab(text: "Закуски"),
              Tab(text: "Рестораны"),
            ],
          ),
        ),
        body: const TabBarView(
          children: <Widget>[
            HomePage(),
            PizzaPage(),
            SnacksPage(),
            RestourantPage(),
          ],
        ),
      ),
    );
  }
}

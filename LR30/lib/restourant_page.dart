import 'package:flutter/material.dart';

class RestourantPage extends StatelessWidget {
  const RestourantPage({super.key});

  @override
  Widget build(BuildContext context) {
    final stores = ['Пинск', 'Галево', 'Дрогичин'];
    return ListView.builder(
      itemCount: stores.length,
      itemBuilder: (context, index) => ListTile(
        leading: const Icon(Icons.store),
        title: Text(stores[index]),
        trailing: Icon(Icons.arrow_right),
        onTap: () {
          
        },
      ),
    );
  }
}

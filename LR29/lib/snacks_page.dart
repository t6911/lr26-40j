import 'package:flutter/material.dart';

class SnacksPage extends StatelessWidget {
  const SnacksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final snacks = ['Моцарелла-палочки', 'Брикеты из феты', 'Капрезе салат', 'Греческий салат'];
    return ListView.builder(
      itemCount: snacks.length,
      itemBuilder: (context, index) => ListTile(
        leading: const Icon(Icons.free_breakfast),
        title: Text(snacks[index]),
        trailing: Icon(Icons.arrow_right),
        onTap: () {
          
        },
      ),
    );
  }
}

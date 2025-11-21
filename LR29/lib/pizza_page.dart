import 'package:flutter/material.dart';

class PizzaPage extends StatelessWidget {
  const PizzaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pizza = ['Гавайская', 'Пепперони', 'Ранчо', 'Вегетерианская'];
    return ListView.builder(
      itemCount: pizza.length,
      itemBuilder: (context, index) => ListTile(
        leading: const Icon(Icons.local_pizza),
        title: Text(pizza[index]),
        trailing: Icon(Icons.arrow_right),
        onTap: () {
          
        },
      ),
    );
  }
}

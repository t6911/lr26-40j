import 'package:flutter/material.dart';
import 'package:lr30_ca/pizza_card.dart';
import 'package:lr30_ca/pizza_detail.dart';

class PizzaPage extends StatelessWidget {
  final List<Map<String, String>> pizzas = [
    {"name": "Гавайская", "image": "assets/pizza1.jpg"},
    {"name": "Пепперони", "image": "assets/pizza2.jpg"},
    {"name": "Ранчо", "image": "assets/pizza3.jpg"},
    {"name": "Вегетерианская", "image": "assets/pizza4.jpg"},
  ];

  PizzaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // две колонки как в Android GridLayoutManager(2)
        childAspectRatio: 3 / 4,
      ),
      itemCount: pizzas.length,
      itemBuilder: (context, index) {
        final pizza = pizzas[index];
        return PizzaCard(
          name: pizza["name"]!,
          image: pizza["image"]!,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PizzaDetailScreen(pizza: pizza),
              ),
            );
          },
        );
      },
    );
  }
}

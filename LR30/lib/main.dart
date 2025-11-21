import 'package:flutter/material.dart';
import 'package:lr30_ca/main_page.dart';

void main() {
  runApp(const PizzaShop());
}

class PizzaShop extends StatelessWidget {
  const PizzaShop({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MainPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

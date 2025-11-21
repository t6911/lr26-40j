import 'package:flutter/material.dart';

class PizzaDetailScreen extends StatelessWidget {
  final Map<String, String> pizza;
  const PizzaDetailScreen({required this.pizza, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(pizza["name"]!)),
      body: Column(
        children: [
          Center(child: Image.asset(pizza["image"]!, fit: BoxFit.cover)),
          const SizedBox(height: 16),
          Text(
            pizza["name"]!,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
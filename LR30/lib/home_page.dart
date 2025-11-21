import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.loose,
      alignment: Alignment.center,
      children: [
        Image.asset("assets/restaurant.jpg", fit: BoxFit.fill),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Пицца и закуски",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 30, color: Colors.black87),
              ),
              SizedBox(height: 8),
              Text(
                'С тех пор, как мы открыли свои двери в 2022 году, '
                '"Пицца и закуски" заработала репутацию одного из лучших ресторанов Пинского района.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.black87),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

class Calculator extends StatefulWidget {
  const Calculator({super.key});

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  final TextEditingController num1Controller = TextEditingController();
  final TextEditingController num2Controller = TextEditingController();

  int result = 0;

  void addNumbers() {
    setState(() {
      int num1 = int.parse(num1Controller.text);
      int num2 = int.parse(num2Controller.text);

      result = num1 + num2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              key: const Key('firstNumberField'),
              controller: num1Controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'First Number',
              ),
            ),

            TextField(
              key: const Key('secondNumberField'),
              controller: num2Controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Second Number',
              ),
            ),

            ElevatedButton(
              key: const Key('addButton'),
              onPressed: addNumbers,
              child: const Text('Add'),
            ),

            Text(
              'Result: $result',
              key: const Key('resultText'),
            ),
          ],
        ),
      ),
    );
  }
}
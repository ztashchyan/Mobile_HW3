import 'package:flutter/material.dart';


class HomeworkItem extends StatelessWidget {
  final int index;
  final double value;
  final ValueChanged<double> onChanged;
  final VoidCallback? onRemove;


  const HomeworkItem({super.key, required this.index, required this.value, required this.onChanged, this.onRemove});


  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(children: [
          Row(children: [Expanded(child: Text('Homework ${index + 1}')), if (onRemove != null) IconButton(onPressed: onRemove, icon: const Icon(Icons.delete))]),
          Slider(value: value, min: 0, max: 100, divisions: 100, label: value.toStringAsFixed(0), onChanged: onChanged),
          Text('${value.toStringAsFixed(0)}%'),
        ]),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class HomeworkItem extends StatefulWidget {
  final int index;
  final double initialValue;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;

  const HomeworkItem({
    super.key,
    required this.index,
    required this.initialValue,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<HomeworkItem> createState() => _HomeworkItemState();
}

class _HomeworkItemState extends State<HomeworkItem> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toStringAsFixed(1));
  }

  @override
  void didUpdateWidget(covariant HomeworkItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // update field if value changed in state
    if (double.parse(_controller.text) != widget.initialValue) {
      _controller.text = widget.initialValue.toStringAsFixed(1);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _clampParse(String s) {
    final parsed = double.tryParse(s.replaceAll(',', '.')) ?? 0.0;
    if (parsed.isNaN || parsed.isInfinite) return 0.0;
    if (parsed < 0) return 0.0;
    if (parsed > 100) return 100.0;
    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 14, child: Text((widget.index + 1).toString())),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '0-100'),
            onChanged: (v) => widget.onChanged(v),
            onEditingComplete: () {
              final clamped = _clampParse(_controller.text);
              _controller.text = clamped.toStringAsFixed(1);
              widget.onChanged(_controller.text);
              FocusScope.of(context).unfocus();
            },
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          tooltip: 'Remove',
          onPressed: widget.onRemove,
          icon: const Icon(Icons.remove_circle_outline),
        ),
      ],
    );
  }
}

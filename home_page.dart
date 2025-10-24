
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'homework_item.dart';
import 'storage_service.dart';

class GradeHomePage extends StatefulWidget {
  const GradeHomePage({super.key});

  @override
  State<GradeHomePage> createState() => _GradeHomePageState();
}

class _GradeHomePageState extends State<GradeHomePage> {
  // persistence keys
  static const _kAttendance = 'attendance';
  static const _kHomeworks = 'homeworks';
  static const _kPresentation = 'presentation';
  static const _kMid1 = 'mid1';
  static const _kMid2 = 'mid2';
  static const _kFinalProject = 'finalProject';

  final _formKey = GlobalKey<FormState>();

  double attendance = 100;
  List<double> homeworks = List<double>.filled(4, 100);
  double presentation = 100;
  double mid1 = 100;
  double mid2 = 100;
  double finalProject = 100;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final s = await StorageService.instance;

    setState(() {
      attendance = s.getDouble(_kAttendance) ?? 100;
      presentation = s.getDouble(_kPresentation) ?? 100;
      mid1 = s.getDouble(_kMid1) ?? 100;
      mid2 = s.getDouble(_kMid2) ?? 100;
      finalProject = s.getDouble(_kFinalProject) ?? 100;

      final hwJson = s.getString(_kHomeworks);
      if (hwJson != null) {
        try {
          final list = jsonDecode(hwJson) as List<dynamic>;
          homeworks = list.map((e) => (e as num).toDouble()).toList();
          while (homeworks.length < 4) homeworks.add(100);
          if (homeworks.length > 4) homeworks = homeworks.sublist(0, 4);
        } catch (_) {
          homeworks = List<double>.filled(4, 100);
        }
      }

      _loading = false;
    });
  }

  Future<void> _saveAll() async {
    final s = await StorageService.instance;
    await s.setDouble(_kAttendance, attendance);
    await s.setDouble(_kPresentation, presentation);
    await s.setDouble(_kMid1, mid1);
    await s.setDouble(_kMid2, mid2);
    await s.setDouble(_kFinalProject, finalProject);
    await s.setString(_kHomeworks, jsonEncode(homeworks));
  }

  void _updateHomework(int index, double value) {
    setState(() => homeworks[index] = value.clamp(0, 100));
    _saveAll();
  }

  void _addHomework() {
    if (homeworks.length >= 4) return;
    setState(() => homeworks.add(100));
    _saveAll();
  }

  void _removeHomework(int index) {
    if (homeworks.length <= 1) return;
    setState(() => homeworks.removeAt(index));
    _saveAll();
  }

  void _resetHomeworks() {
    setState(() => homeworks = List<double>.filled(4, 100));
    _saveAll();
  }

  double _calculateFinal() {
    const wAttendance = 0.10;
    const wHomeworks = 0.20;
    const wPresentation = 0.10;
    const wMid1 = 0.10;
    const wMid2 = 0.20;
    const wFinalProject = 0.30;

    final hwAvg = homeworks.isEmpty ? 0.0 : homeworks.reduce((a, b) => a + b) / homeworks.length;

    final score = attendance * wAttendance + hwAvg * wHomeworks + presentation * wPresentation + mid1 * wMid1 + mid2 * wMid2 + finalProject * wFinalProject;
    return score;
  }

  String _letterFromScore(double s) {
    if (s >= 90) return 'A';
    if (s >= 80) return 'B';
    if (s >= 70) return 'C';
    if (s >= 60) return 'D';
    return 'F';
  }

  void _onCalculate() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    _saveAll();

    final finalScore = _calculateFinal();
    final letter = _letterFromScore(finalScore);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Final Grade'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Percentage: ${finalScore.toStringAsFixed(2)}%'),
            const SizedBox(height: 8),
            Text('Letter: $letter'),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
      ),
    );
  }

  void _onResetAll() async {
    final s = await StorageService.instance;
    setState(() {
      attendance = 100;
      homeworks = List<double>.filled(4, 100);
      presentation = 100;
      mid1 = 100;
      mid2 = 100;
      finalProject = 100;
    });
  }

  Widget _numberField({required String label, required double value, required ValueChanged<double> onChanged, double min = 0, double max = 100}) {
    final controller = TextEditingController(text: value.toStringAsFixed(0));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(label)),
          Expanded(
            flex: 7,
            child: Column(
              children: [
                Slider(value: value.clamp(min, max), min: min, max: max, divisions: (max - min).toInt(), label: '${value.toStringAsFixed(0)}', onChanged: (v) { onChanged(v); controller.text = v.toStringAsFixed(0); }),
                Row(children: [
                  Expanded(child: TextFormField(controller: controller, keyboardType: TextInputType.number, decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()), validator: (s) { if (s == null || s.trim().isEmpty) return 'Enter a number'; final n = double.tryParse(s); if (n == null) return 'Invalid'; if (n < min || n > max) return '0 - 100'; return null; }, onChanged: (s) { final n = double.tryParse(s); if (n != null) onChanged(n.clamp(min, max)); }, )),
                  const SizedBox(width: 8),
                  Text('${value.toStringAsFixed(0)}%'),
                ])
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text('Final Grade Calculator'), actions: [IconButton(tooltip: 'Reset all to defaults', onPressed: _onResetAll, icon: const Icon(Icons.restore))]),
      body: SafeArea(
        minimum: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(children: [
                _numberField(label: 'Participation & Attendance (10%)', value: attendance, onChanged: (v) => setState(() => attendance = v)),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Homeworks (20%)', style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(children: [
                    IconButton(tooltip: 'Reset homeworks', onPressed: _resetHomeworks, icon: const Icon(Icons.refresh)),
                    IconButton(tooltip: 'Add homework (max 4)', onPressed: homeworks.length < 4 ? _addHomework : null, icon: const Icon(Icons.add_box)),
                  ])
                ]),
                const SizedBox(height: 8),
                ListView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: homeworks.length, itemBuilder: (context, idx) {
                  return HomeworkItem(index: idx, value: homeworks[idx], onChanged: (v) => _updateHomework(idx, v), onRemove: homeworks.length > 1 ? () => _removeHomework(idx) : null);
                }),
                const SizedBox(height: 8),
                const Divider(),
                _numberField(label: 'Group Presentation (10%)', value: presentation, onChanged: (v) => setState(() => presentation = v)),
                const SizedBox(height: 8),
                _numberField(label: 'Midterm Exam 1 (10%)', value: mid1, onChanged: (v) => setState(() => mid1 = v)),
                const SizedBox(height: 8),
                _numberField(label: 'Midterm Exam 2 (20%)', value: mid2, onChanged: (v) => setState(() => mid2 = v)),
                const SizedBox(height: 8),
                _numberField(label: 'Final Project (30%)', value: finalProject, onChanged: (v) => setState(() => finalProject = v)),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: ElevatedButton(onPressed: () { if (_formKey.currentState!.validate()) { _formKey.currentState!.save(); _saveAll(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved'))); } }, child: const Text('Save'))),
                  const SizedBox(width: 12),
                  Expanded(child: ElevatedButton(onPressed: _onCalculate, child: const Text('CALCULATE'))),
                ]),
                const SizedBox(height: 8),
                ElevatedButton.icon(onPressed: () async { await _saveAll(); final val = _calculateFinal(); final letter = _letterFromScore(val); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Final ${val.toStringAsFixed(2)}% — $letter'), duration: const Duration(seconds: 2))); }, icon: const Icon(Icons.save), label: const Text('Save & Quick show'))
              ])) ),
              const SizedBox(height: 12),
              Center(child: Text('Tip: Defaults are 100. You can edit numbers or use sliders.', style: Theme.of(context).textTheme.bodySmall)),
              const SizedBox(height: 20),
            ]),
          ),
        ),
      ),
    );
  }
}

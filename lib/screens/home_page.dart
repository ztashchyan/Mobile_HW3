import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/grade_bloc.dart';
import '../bloc/grade_event.dart';
import '../bloc/grade_state.dart';
import '../widgets/homework_item.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<String, TextEditingController> controllers = {
    'participation': TextEditingController(),
    'presentation': TextEditingController(),
    'mid1': TextEditingController(),
    'mid2': TextEditingController(),
    'finalProject': TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    final bloc = context.read<GradeBloc>();
    bloc.stream.listen((state) {
      controllers['participation']!.text = state.participation.toStringAsFixed(1);
      controllers['presentation']!.text = state.presentation.toStringAsFixed(1);
      controllers['mid1']!.text = state.mid1.toStringAsFixed(1);
      controllers['mid2']!.text = state.mid2.toStringAsFixed(1);
      controllers['finalProject']!.text = state.finalProject.toStringAsFixed(1);
    });
  }

  @override


  Widget numberField(String label, String key) {
    final c = controllers[key]!;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
            SizedBox(
              width: 120,
              child: TextField(
                controller: c,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '0-100'),
                onChanged: (v) {
                  context.read<GradeBloc>().add(UpdateFieldEvent(key: key, value: v));
                },
                onEditingComplete: () {
                  final val = double.tryParse(c.text.replaceAll(',', '.')) ?? 0.0;
                  c.text = val.clamp(0, 100).toStringAsFixed(1);
                  context.read<GradeBloc>().add(UpdateFieldEvent(key: key, value: c.text));
                  FocusScope.of(context).unfocus();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Final Grade Calculator')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: BlocBuilder<GradeBloc, GradeState>(
          builder: (context, state) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  numberField('Participation & Attendance (10%)', 'participation'),
                  numberField('Group Presentation (10%)', 'presentation'),
                  numberField('Midterm Exam 1 (10%)', 'mid1'),
                  numberField('Midterm Exam 2 (20%)', 'mid2'),
                  numberField('Final Project (30%)', 'finalProject'),
                  const SizedBox(height: 12),
                  const Text('Homework Assignments (20%)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.homeworks.length,
                    itemBuilder: (context, index) {
                      return HomeworkItem(
                        index: index,
                        initialValue: state.homeworks[index],
                        onRemove: () {
                          context.read<GradeBloc>().add(RemoveHomeworkEvent(index: index));
                        },
                        onChanged: (v) {
                          context.read<GradeBloc>().add(UpdateHomeworkEvent(index: index, value: v));
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          context.read<GradeBloc>().add(AddHomeworkEvent(value: '100'));
                        },
                        child: const Text('Add Homework'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          context.read<GradeBloc>().add(ResetHomeworksEvent());
                        },
                        child: const Text('Reset Homeworks'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Final Score: ${state.finalScore.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<GradeBloc>().add(CalculateEvent());
                    },
                    child: const Text('CALCULATE'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<GradeBloc>().add(ResetAllEvent());
                    },
                    child: const Text('RESET ALL'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}


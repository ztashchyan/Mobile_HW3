import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/grade_bloc.dart';
import 'bloc/grade_event.dart';
import 'repository/storage_repository.dart';
import 'screens/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = SharedPrefsStorageRepository();
  runApp(MyApp(storage: storage));
}

class MyApp extends StatelessWidget {
  final SharedPrefsStorageRepository storage;
  const MyApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: storage,
      child: BlocProvider(
        create: (_) => GradeBloc(storage)..add(LoadGradeStateEvent()),
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Final Grade Calculator',
          home: HomePage(),
        ),
      ),
    );
  }
}


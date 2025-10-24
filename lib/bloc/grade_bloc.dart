import 'dart:async';
import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'grade_event.dart';
import 'grade_state.dart';
import '../repository/storage_repository.dart';

double _clamp(double v) {
  if (v.isNaN || v.isInfinite) return 0.0;
  if (v < 0) return 0.0;
  if (v > 100) return 100.0;
  return v;
}

class GradeBloc extends Bloc<GradeEvent, GradeState> {
  final SharedPrefsStorageRepository storage;
  static const String storageKey = 'grade_calculator_state_v2';

  GradeBloc(this.storage) : super(GradeState.initial()) {
    on<LoadGradeStateEvent>(_onLoad);
    on<UpdateFieldEvent>(_onUpdateField);
    on<AddHomeworkEvent>(_onAddHomework);
    on<RemoveHomeworkEvent>(_onRemoveHomework);
    on<UpdateHomeworkEvent>(_onUpdateHomework);
    on<ResetHomeworksEvent>(_onResetHomeworks);
    on<ResetAllEvent>(_onResetAll);
    on<SaveStateEvent>(_onSaveState);
    on<CalculateEvent>(_onCalculate);
  }

  FutureOr<void> _onLoad(LoadGradeStateEvent event, Emitter<GradeState> emit) async {
    emit(state.copyWith(loading: true));
    final jsonMap = await storage.read(storageKey);
    if (jsonMap != null) {
      try {
        final parsed = json.decode(jsonMap) as Map<String, dynamic>;
        final loaded = GradeState.fromJson(parsed);
        final computed = _computeFinalScore(loaded);
        emit(loaded.copyWith(finalScore: computed, loading: false));
        return;
      } catch (_) {}
    }
    final computed = _computeFinalScore(state);
    emit(state.copyWith(finalScore: computed, loading: false));
  }

  FutureOr<void> _onUpdateField(UpdateFieldEvent event, Emitter<GradeState> emit) {
    final raw = event.value.replaceAll(',', '.');
    final parsed = double.tryParse(raw) ?? 0.0;
    final clamped = _clamp(parsed);

    GradeState next;
    switch (event.key) {
      case 'participation':
        next = state.copyWith(participation: clamped);
        break;
      case 'presentation':
        next = state.copyWith(presentation: clamped);
        break;
      case 'mid1':
        next = state.copyWith(mid1: clamped);
        break;
      case 'mid2':
        next = state.copyWith(mid2: clamped);
        break;
      case 'finalProject':
        next = state.copyWith(finalProject: clamped);
        break;
      default:
        next = state;
    }

    final computed = _computeFinalScore(next);
    emit(next.copyWith(finalScore: computed));
    add(SaveStateEvent());
  }

  FutureOr<void> _onAddHomework(AddHomeworkEvent event, Emitter<GradeState> emit) {
    if (state.homeworks.length >= 4) ;
    final v = _clamp(double.tryParse(event.value.replaceAll(',', '.')) ?? 100);
    final nextList = List<double>.from(state.homeworks)..add(v);
    final next = state.copyWith(homeworks: nextList);
    final computed = _computeFinalScore(next);
    emit(next.copyWith(finalScore: computed));
    add(SaveStateEvent());
  }

  FutureOr<void> _onRemoveHomework(RemoveHomeworkEvent event, Emitter<GradeState> emit) {
    if (event.index < 0 || event.index >= state.homeworks.length);
    final nextList = List<double>.from(state.homeworks)..removeAt(event.index);
    final next = state.copyWith(homeworks: nextList);
    final computed = _computeFinalScore(next);
    emit(next.copyWith(finalScore: computed));
    add(SaveStateEvent());
  }

  FutureOr<void> _onUpdateHomework(UpdateHomeworkEvent event, Emitter<GradeState> emit) {
    if (event.index < 0 || event.index >= state.homeworks.length);
    final v = _clamp(double.tryParse(event.value.replaceAll(',', '.')) ?? 0);
    final nextList = List<double>.from(state.homeworks);
    nextList[event.index] = v;
    final next = state.copyWith(homeworks: nextList);
    final computed = _computeFinalScore(next);
    emit(next.copyWith(finalScore: computed));
    add(SaveStateEvent());
  }

  FutureOr<void> _onResetHomeworks(ResetHomeworksEvent event, Emitter<GradeState> emit) {
    final next = state.copyWith(homeworks: List<double>.filled(4, 100));
    final computed = _computeFinalScore(next);
    emit(next.copyWith(finalScore: computed));
    add(SaveStateEvent());
  }

  FutureOr<void> _onResetAll(ResetAllEvent event, Emitter<GradeState> emit) {
    final next = GradeState.initial();
    final computed = _computeFinalScore(next);
    emit(next.copyWith(finalScore: computed));
    add(SaveStateEvent());
  }

  FutureOr<void> _onSaveState(SaveStateEvent event, Emitter<GradeState> emit) async {
    final map = state.toJson();
    await storage.write(storageKey, json.encode(map));
  }

  FutureOr<void> _onCalculate(CalculateEvent event, Emitter<GradeState> emit) {
    final computed = _computeFinalScore(state);
    emit(state.copyWith(finalScore: computed));
    add(SaveStateEvent());
  }

  double _computeFinalScore(GradeState s) {
    const participationW = 0.10;
    const homeworkW = 0.20;
    const presentationW = 0.10;
    const mid1W = 0.10;
    const mid2W = 0.20;
    const finalProjectW = 0.30;

    double hwAvg = 0.0;
    if (s.homeworks.isNotEmpty) {
      final sum = s.homeworks.fold(0.0, (a, b) => a + _clamp(b));
      hwAvg = sum / s.homeworks.length;
    }

    final score = _clamp(s.participation) * participationW +
        hwAvg * homeworkW +
        _clamp(s.presentation) * presentationW +
        _clamp(s.mid1) * mid1W +
        _clamp(s.mid2) * mid2W +
        _clamp(s.finalProject) * finalProjectW;

    return double.parse(score.toStringAsFixed(2));
  }
}

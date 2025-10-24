import 'package:equatable/equatable.dart';

abstract class GradeEvent extends Equatable {
  const GradeEvent();

  @override
  List<Object?> get props => [];
}

class LoadGradeStateEvent extends GradeEvent {}

class UpdateFieldEvent extends GradeEvent {
  final String key;
  final String value;

  const UpdateFieldEvent({required this.key, required this.value});

  @override
  List<Object?> get props => [key, value];
}

class AddHomeworkEvent extends GradeEvent {
  final String value;
  const AddHomeworkEvent({required this.value});

  @override
  List<Object?> get props => [value];
}

class RemoveHomeworkEvent extends GradeEvent {
  final int index;
  const RemoveHomeworkEvent({required this.index});

  @override
  List<Object?> get props => [index];
}

class UpdateHomeworkEvent extends GradeEvent {
  final int index;
  final String value;
  const UpdateHomeworkEvent({required this.index, required this.value});

  @override
  List<Object?> get props => [index, value];
}

class ResetHomeworksEvent extends GradeEvent {}
class ResetAllEvent extends GradeEvent {}
class SaveStateEvent extends GradeEvent {}
class CalculateEvent extends GradeEvent {}

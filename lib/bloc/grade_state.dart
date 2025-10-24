import 'package:equatable/equatable.dart';

class GradeState extends Equatable {
  final double participation;
  final List<double> homeworks;
  final double presentation;
  final double mid1;
  final double mid2;
  final double finalProject;
  final double finalScore;
  final bool loading;

  const GradeState({
    required this.participation,
    required this.homeworks,
    required this.presentation,
    required this.mid1,
    required this.mid2,
    required this.finalProject,
    required this.finalScore,
    required this.loading,
  });

  factory GradeState.initial() => const GradeState(
    participation: 100,
    homeworks: [100, 100, 100, 100],
    presentation: 100,
    mid1: 100,
    mid2: 100,
    finalProject: 100,
    finalScore: 100,
    loading: false,
  );

  GradeState copyWith({
    double? participation,
    List<double>? homeworks,
    double? presentation,
    double? mid1,
    double? mid2,
    double? finalProject,
    double? finalScore,
    bool? loading,
  }) {
    return GradeState(
      participation: participation ?? this.participation,
      homeworks: homeworks ?? List<double>.from(this.homeworks),
      presentation: presentation ?? this.presentation,
      mid1: mid1 ?? this.mid1,
      mid2: mid2 ?? this.mid2,
      finalProject: finalProject ?? this.finalProject,
      finalScore: finalScore ?? this.finalScore,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [
    participation,
    homeworks,
    presentation,
    mid1,
    mid2,
    finalProject,
    finalScore,
    loading,
  ];

  Map<String, dynamic> toJson() => {
    'participation': participation,
    'homeworks': homeworks,
    'presentation': presentation,
    'mid1': mid1,
    'mid2': mid2,
    'finalProject': finalProject,
  };

  static GradeState fromJson(Map<String, dynamic>? json) {
    if (json == null) return GradeState.initial();

    final hwDynamic = json['homeworks'] as List<dynamic>? ?? [100, 100, 100, 100];
    final homeworks = hwDynamic.map((e) {
      if (e is num) return e.toDouble();
      return double.tryParse(e.toString()) ?? 0.0;
    }).take(4).toList();

    return GradeState.initial().copyWith(
      participation: (json['participation'] is num)
          ? (json['participation'] as num).toDouble()
          : double.tryParse(json['participation'].toString()) ?? 100,
      homeworks: homeworks,
      presentation: (json['presentation'] is num)
          ? (json['presentation'] as num).toDouble()
          : double.tryParse(json['presentation'].toString()) ?? 100,
      mid1: (json['mid1'] is num)
          ? (json['mid1'] as num).toDouble()
          : double.tryParse(json['mid1'].toString()) ?? 100,
      mid2: (json['mid2'] is num)
          ? (json['mid2'] as num).toDouble()
          : double.tryParse(json['mid2'].toString()) ?? 100,
      finalProject: (json['finalProject'] is num)
          ? (json['finalProject'] as num).toDouble()
          : double.tryParse(json['finalProject'].toString()) ?? 100,
    );
  }
}

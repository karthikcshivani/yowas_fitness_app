class DayExercise {
  final String link;
  final String description;

  DayExercise({required this.link, required this.description});

  factory DayExercise.fromJson(Map<String, dynamic> json) {
    return DayExercise(
      link: json['link']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}

class Routine {
  final int id;
  final String userId;
  final String trainerId;
  final String exerciseName;
  final String day1;
  final String day2;
  final String day3;
  final String day4;
  final String day5;
  final String day6;
  final String day7;

  final List<DayExercise> sunday;
  final List<DayExercise> monday;
  final List<DayExercise> tuesday;
  final List<DayExercise> wednesday;
  final List<DayExercise> thursday;
  final List<DayExercise> friday;
  final List<DayExercise> saturday;

  Routine({
    required this.id,
    required this.userId,
    required this.trainerId,
    required this.exerciseName,
    required this.day1,
    required this.day2,
    required this.day3,
    required this.day4,
    required this.day5,
    required this.day6,
    required this.day7,
    required this.sunday,
    required this.monday,
    required this.tuesday,
    required this.wednesday,
    required this.thursday,
    required this.friday,
    required this.saturday,
  });

  factory Routine.fromJson(Map<String, dynamic> json) {
    List<DayExercise> parseDayList(dynamic list) {
      if (list == null) return [];
      return (list as List)
          .map((e) => DayExercise.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return Routine(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      userId: json['user_id']?.toString() ?? '',
      trainerId: json['trainer_id']?.toString() ?? '',
      exerciseName: json['exercise_name']?.toString() ?? '',
      day1: json['day1']?.toString() ?? '',
      day2: json['day2']?.toString() ?? '',
      day3: json['day3']?.toString() ?? '',
      day4: json['day4']?.toString() ?? '',
      day5: json['day5']?.toString() ?? '',
      day6: json['day6']?.toString() ?? '',
      day7: json['day7']?.toString() ?? '',
      sunday: parseDayList(json['sunday']),
      monday: parseDayList(json['monday']),
      tuesday: parseDayList(json['tuesday']),
      wednesday: parseDayList(json['wednesday']),
      thursday: parseDayList(json['thursday']),
      friday: parseDayList(json['friday']),
      saturday: parseDayList(json['saturday']),
    );
  }
}

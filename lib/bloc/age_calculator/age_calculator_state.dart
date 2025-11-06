part of 'age_calculator_cubit.dart';

class AgeCalculatorState {
  final Map<String, int> age;
  final Map<String, int> nextBirthday;
  final Map<String, int> timeDetails;

  AgeCalculatorState({
    required this.age,
    required this.nextBirthday,
    required this.timeDetails,
  });
}

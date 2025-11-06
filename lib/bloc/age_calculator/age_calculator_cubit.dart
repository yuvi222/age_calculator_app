import 'package:bloc/bloc.dart';
import '../../age_calculator.dart';
part 'age_calculator_state.dart';

class AgeCalculatorCubit extends Cubit<AgeCalculatorState> {
  AgeCalculatorCubit()
      : super(AgeCalculatorState(
            age: {'years': 0, 'months': 0, 'days': 0},
            nextBirthday: {'months': 0, 'days': 0},
            timeDetails: {'hours': 0, 'minutes': 0, 'seconds': 0}));

  void calculate(DateTime birthDate) {
    final age = AgeCalculator.calculateAge(birthDate);
    final nextBirthday = AgeCalculator.calculateNextBirthday(birthDate);
    final timeDetails = AgeCalculator.calculateTimeDetails(birthDate);
    emit(AgeCalculatorState(
        age: age, nextBirthday: nextBirthday, timeDetails: timeDetails));
  }
}

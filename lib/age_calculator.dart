import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_update/in_app_update.dart';
import 'bloc/age_calculator/age_calculator_cubit.dart';

class AgeCalculator {
  static Map<String, int> calculateAge(DateTime birthDate) {
    DateTime currentDate = DateTime.now();
    int years = currentDate.year - birthDate.year;
    int months = currentDate.month - birthDate.month;
    int days = currentDate.day - birthDate.day;

    if (months < 0 || (months == 0 && days < 0)) {
      years--;
      months += 12;
    }

    if (days < 0) {
      final monthAgo =
          DateTime(currentDate.year, currentDate.month - 1, birthDate.day);
      days = currentDate.difference(monthAgo).inDays;
      months--;
    }

    return {'years': years, 'months': months, 'days': days};
  }

  static Map<String, int> calculateNextBirthday(DateTime birthDate) {
    DateTime currentDate = DateTime.now();
    DateTime nextBirthday =
        DateTime(currentDate.year, birthDate.month, birthDate.day);
    if (nextBirthday.isBefore(currentDate) || nextBirthday == currentDate) {
      nextBirthday =
          DateTime(currentDate.year + 1, birthDate.month, birthDate.day);
    }
    int days = nextBirthday.difference(currentDate).inDays;
    int months = (days / 30).floor();
    days = days % 30;
    return {'months': months, 'days': days};
  }

  static Map<String, int> calculateTimeDetails(DateTime birthDate) {
    DateTime currentDate = DateTime.now();
    Duration difference = currentDate.difference(birthDate);

    int hours = difference.inHours;
    int minutes = difference.inMinutes;
    int seconds = difference.inSeconds;

    return {
      'hours': hours,
      'minutes': minutes,
      'seconds': seconds,
    };
  }
}

class EnhancedAgeCalculatorView extends StatefulWidget {
  const EnhancedAgeCalculatorView({Key? key}) : super(key: key);

  @override
  State<EnhancedAgeCalculatorView> createState() =>
      _EnhancedAgeCalculatorViewState();
}

class _EnhancedAgeCalculatorViewState extends State<EnhancedAgeCalculatorView> {
  DateTime _selectedDate = DateTime.now();
  DateTime _birthDate = DateTime(2000, 7, 1);

  @override
  void initState() {
    super.initState();
    checkForUpdate();
    context.read<AgeCalculatorCubit>().calculate(_birthDate);
  }

  Future<void> checkForUpdate() async {
    debugPrint('checking for Update');
    InAppUpdate.checkForUpdate().then((info) {
      setState(() {
        if (info.updateAvailability == UpdateAvailability.updateAvailable) {
          debugPrint('update available');
          update();
        }
      });
    }).catchError((e) {
      debugPrint(e.toString());
    });
  }

  void update() async {
    debugPrint('Updating');
    await InAppUpdate.startFlexibleUpdate();
    InAppUpdate.completeFlexibleUpdate().then((_) {}).catchError((e) {
      debugPrint(e.toString());
    });
  }

  Future<void> _selectDate(bool isBirthDate) async {
    final DateTime? picked = await showDatePicker(
      context: context, // context is used before awaiting
      initialDate: isBirthDate ? _birthDate : _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        if (isBirthDate) {
          _birthDate = picked;
        } else {
          _selectedDate = picked;
        }
      });
      context.read<AgeCalculatorCubit>().calculate(_birthDate);
    }
  }

  Widget _buildDateSelector(String label, DateTime date, bool isBirthDate) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 18, color: Colors.white)),
        TextButton(
          onPressed: () =>
              _selectDate(isBirthDate), // Call _selectDate directly
          child: Text(
            '${date.day}/${date.month}/${date.year}',
            style: const TextStyle(fontSize: 18, color: Colors.yellow),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'AGE CALCULATOR',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                _buildDateSelector('Today', _selectedDate, false),
                const SizedBox(height: 20),
                _buildDateSelector('Date of Birth', _birthDate, true),
                const SizedBox(height: 40),
                BlocBuilder<AgeCalculatorCubit, AgeCalculatorState>(
                  builder: (context, state) {
                    return _buildResultCard(state);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(AgeCalculatorState state) {
    return Card(
      color: Colors.grey[800],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('AGE',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 10),
            Text(
              '${state.age['years']} years, ${state.age['months']} months, ${state.age['days']} days',
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.yellow),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text('NEXT BIRTHDAY',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 10),
            Text(
              '${state.nextBirthday['months']} months, ${state.nextBirthday['days']} days',
              style: const TextStyle(fontSize: 24, color: Colors.yellow),
            ),
            const SizedBox(height: 20),
            _buildSummary(state),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(AgeCalculatorState state) {
    int totalMonths = state.age['years']! * 12 + state.age['months']!;
    int totalWeeks = (_selectedDate.difference(_birthDate).inDays / 7).floor();
    int totalDays = _selectedDate.difference(_birthDate).inDays;
    int totalHours = state.timeDetails['hours']!;
    int totalMinutes = state.timeDetails['minutes']!;
    int totalSeconds = state.timeDetails['seconds']!;

    return Column(
      children: [
        const Text('SUMMARY',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem('Months', totalMonths),
            _buildSummaryItem('Weeks', totalWeeks),
            _buildSummaryItem('Days', totalDays),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem('Hours', totalHours),
            _buildSummaryItem('Minutes', totalMinutes),
            _buildSummaryItem('Seconds', totalSeconds),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, int value) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: Colors.white70)),
        const SizedBox(height: 5),
        Text('$value',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.yellow)),
      ],
    );
  }
}

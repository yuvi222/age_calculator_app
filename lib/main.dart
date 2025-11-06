import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'age_calculator.dart';
import 'bloc/age_calculator/age_calculator_cubit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AgeCalculatorCubit>(
            create: (context) => AgeCalculatorCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const EnhancedAgeCalculatorView(),
      ),
    );
  }
}

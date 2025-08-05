import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/helper/welcome_helper.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';

/// Demo page to showcase the welcome sheet functionality
class WelcomeSheetDemo extends StatelessWidget {
  const WelcomeSheetDemo({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('Welcome Sheet Demo'),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Welcome Sheet Demo',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text(
              'This demo shows how the welcome sheet works for new users. '
              'The welcome sheet introduces users to the main features of the salon management app.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            IndicatorButton(
              onPressed: () {
                _showWelcomeForNewUser(context);
              },
              isLoading: false,
              text: 'Show Welcome for New User',
            ),
            const SizedBox(height: 16),
            IndicatorButton(
              onPressed: () {
                _showWelcomeForNewSalon(context);
              },
              isLoading: false,
              text: 'Show Welcome for New Salon',
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                _showWelcomeWithoutPersonalization(context);
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: kPrimaryColor),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Show Generic Welcome',
                style: TextStyle(color: kPrimaryColor),
              ),
            ),
          ],
        ),
      ),
    );

  void _showWelcomeForNewUser(BuildContext context) {
    final User sampleUser = User(
      id: '1',
      name: 'Ahmed Mohammed',
      phoneNumber: '+966501234567',
      dialCode: '+966',
    );

    final Salon sampleSalon = Salon(
      id: '1',
      name: 'Elite Hair Salon',
      specialists: <String>[],
      services: <String>[],
      servicesPackages: <String>[],
      weekDays: <WeekDay>[],
    );

    WelcomeHelper.showWelcomeSheet(
      context,
      user: sampleUser,
      salon: sampleSalon,
      onGetStarted: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Welcome completed! User is ready to start.'),
            backgroundColor: Colors.green,
          ),
        );
      },
      onDismiss: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Welcome dismissed by user.'),
          ),
        );
      },
    );
  }

  void _showWelcomeForNewSalon(BuildContext context) {
    final Salon sampleSalon = Salon(
      id: '2',
      name: 'Luxury Beauty Center',
      specialists: <String>[],
      services: <String>[],
      servicesPackages: <String>[],
      weekDays: <WeekDay>[],
    );

    WelcomeHelper.showWelcomeSheet(
      context,
      salon: sampleSalon,
      onGetStarted: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Welcome completed! Salon owner ready to setup.'),
            backgroundColor: Colors.green,
          ),
        );
      },
    );
  }

  void _showWelcomeWithoutPersonalization(BuildContext context) {
    WelcomeHelper.showWelcomeSheet(
      context,
      onGetStarted: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Generic welcome completed!'),
            backgroundColor: Colors.green,
          ),
        );
      },
    );
  }
}

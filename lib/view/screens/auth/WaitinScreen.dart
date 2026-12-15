import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';

import 'auth_screen.dart';

class WaitingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/image/waiting.png"),
              const SizedBox(height: 20),
              Text(
                getTranslated('account_not_verified_yet', context) ??
                    'Your account is not verified yet.\nPlease try again later.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                          builder: (context) => const AuthScreen()),
                      (route) => false);
                },
                child: Text(
                  getTranslated('login_again', context) ?? 'Login Again',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

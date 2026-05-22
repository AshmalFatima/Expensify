import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Image.asset('assets/logo.png', width: 140, height: 140),

                SizedBox(height: 20),


                Text(
                  "EXPENSIFY",
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                SizedBox(height: 10),


                Text(
                  "Welcome! Manage your expenses smartly.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),

                SizedBox(height: 40),


                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,'/login'
                      );
                    },
                    child: Text("Login"),
                  ),
                ),

                SizedBox(height: 15),


                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                          context,'/register'
                      );
                    },
                    child: Text("Register"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String name = "";
  String email = "";
  String contact = "";
  TextEditingController passwordController = TextEditingController();

  bool isValidEmail(String email) {
    return RegExp(r'\S+@\S+\.\S+').hasMatch(email);
  }

  bool isValidContact(String contact) {
    return RegExp(r'^03\d{9}$').hasMatch(contact);
  }

  Future<void> handleRegister() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() {
        _isLoading = true;
      });

      try {
        // 1. Create user in Firebase Auth
        UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.trim(),
          password: passwordController.text.trim(),
        );

        String uid = userCredential.user!.uid;

        // 2. Save data in Realtime Database
        await FirebaseDatabase.instance.ref("users/$uid").set({
          "uid": uid,
          "name": name.trim(),
          "email": email.trim(),
          "contact": contact.trim(),
        });

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        // SUCCESS DIALOG
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text("Success"),
              content: const Text("Registration successful!"),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/login');
                  },
                  child: const Text("OK"),
                ),
              ],
            );
          },
        );

      } on FirebaseAuthException catch (e) {
        setState(() {
          _isLoading = false;
        });

        String message = "Something went wrong";

        if (e.code == 'email-already-in-use') {
          message = "Email already exists";
        } else if (e.code == 'weak-password') {
          message = "Password is too weak";
        } else if (e.code == 'invalid-email') {
          message = "Invalid email";
        }

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("")),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Padding(
                        padding: const EdgeInsets.all(25),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [

                              Image.asset('assets/signup.png', height: 180),
                              const SizedBox(height: 20),

                              Text(
                                "Create Account",
                                style: Theme.of(context).textTheme.titleLarge,
                              ),

                              const SizedBox(height: 30),

                              // NAME
                              TextFormField(
                                decoration: const InputDecoration(
                                  hintText: "Enter your name",
                                  prefixIcon: Icon(Icons.person),
                                ),
                                validator: (value) =>
                                value!.isEmpty ? "Enter name" : null,
                                onSaved: (value) => name = value!,
                              ),

                              const SizedBox(height: 15),

                              // EMAIL
                              TextFormField(
                                decoration: const InputDecoration(
                                  hintText: "Enter email",
                                  prefixIcon: Icon(Icons.email),
                                ),
                                validator: (value) {
                                  if (value!.isEmpty) return "Enter email";
                                  if (!isValidEmail(value)) return "Invalid email";
                                  return null;
                                },
                                onSaved: (value) => email = value!,
                              ),

                              const SizedBox(height: 15),

                              // CONTACT
                              TextFormField(
                                decoration: const InputDecoration(
                                  hintText: "Enter contact number",
                                  prefixIcon: Icon(Icons.phone),
                                ),
                                validator: (value) {
                                  if (value!.isEmpty) return "Enter contact";
                                  if (!isValidContact(value)) return "Invalid contact (03XXXXXXXXX)";
                                  return null;
                                },
                                onSaved: (value) => contact = value!,
                              ),

                              const SizedBox(height: 15),

                              // PASSWORD
                              TextFormField(
                                controller: passwordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  hintText: "Enter password",
                                  prefixIcon: Icon(Icons.lock),
                                ),
                                validator: (value) {
                                  if (value == null || value.length < 6) {
                                    return "Password must be at least 6 characters";
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 30),

                              // REGISTER BUTTON
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : handleRegister,
                                  child: _isLoading
                                      ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                      : const Text("Register"),
                                )
                              ),

                              const SizedBox(height: 15),

                              TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/login');
                                },
                                child: const Text("Already have an account? Login"),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
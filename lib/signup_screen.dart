import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _pseudoController = TextEditingController();
  DateTime? _birthDate;
  String _gender = "Homme";

  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate() || _birthDate == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 🔹 Création de l'utilisateur Firebase Auth
      final userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // 🔹 Enregistrement des infos utilisateur dans Firestore
      await FirebaseFirestore.instance
          .collection("users")
          .doc(userCredential.user!.uid)
          .set({
        "pseudo": _pseudoController.text.trim(),
        "email": _emailController.text.trim(),
        "birthDate": _birthDate!.toIso8601String(),
        "gender": _gender,
        "points": 0,
        "createdAt": DateTime.now(),
      });

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day),
    );

    if (picked != null) {
      setState(() {
        _birthDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Créer un compte")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Icon(Icons.person_add, size: 80, color: Colors.blue),
                  const SizedBox(height: 20),

                  // 🔹 Pseudo
                  TextFormField(
                    controller: _pseudoController,
                    decoration: const InputDecoration(
                      labelText: "Pseudo",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                    value == null || value.isEmpty ? "Entrez un pseudo" : null,
                  ),
                  const SizedBox(height: 16),

                  // 🔹 Email
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                    value == null || value.isEmpty ? "Entrez un email" : null,
                  ),
                  const SizedBox(height: 16),

                  // 🔹 Mot de passe
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Mot de passe",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value != null && value.length < 6
                        ? "Minimum 6 caractères"
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // 🔹 Date de naissance
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _birthDate == null
                              ? "Date de naissance : non choisie"
                              : "Date de naissance : ${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}",
                        ),
                      ),
                      TextButton(
                        onPressed: _selectDate,
                        child: const Text("Choisir"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 🔹 Sexe
                  DropdownButtonFormField<String>(
                    value: _gender,
                    decoration: const InputDecoration(
                      labelText: "Sexe",
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: "Homme", child: Text("Homme")),
                      DropdownMenuItem(value: "Femme", child: Text("Femme")),
                      DropdownMenuItem(value: "Autre", child: Text("Autre")),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _gender = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  if (_errorMessage != null)
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  const SizedBox(height: 20),

                  _isLoading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                    onPressed: _signUp,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text("Créer le compte"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

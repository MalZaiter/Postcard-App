import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/presence_service.dart';

import '../validators.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _travelStyleController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Get the email of the authenticated Firebase user
    _emailController.text = FirebaseAuth.instance.currentUser?.email ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _travelStyleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Your Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: Validators.validateName,
              ),

              TextFormField(
                controller: _emailController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: Validators.validateEmail,
              ),

              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
                validator: Validators.validatePhone,
              ),

              TextFormField(
                controller: _travelStyleController,
                decoration: const InputDecoration(labelText: 'Travel style'),
                validator: Validators.validateTravelStyle,
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final user = FirebaseAuth.instance.currentUser!;

                    final id = user.uid;
                    final name = _nameController.text.trim();

                    // Save traveler profile to Firestore
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(id)
                        .set({
                          'userId': id,
                          'name': name,
                          'email': user.email,
                          'phone': _phoneController.text.trim(),
                          'travelStyle': _travelStyleController.text.trim(),
                          'createdAt': FieldValue.serverTimestamp(),
                        })
                        .catchError((error) {
                          debugPrint('Error saving profile: $error');
                        });
                    PresenceService().start();
                    // Navigate to Welcome Screen
                    context.go('/welcome/${Uri.encodeComponent(name)}');
                  }
                },
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../services/presence_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool loaded = false;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  @override
  void initState() {
    super.initState();

    final uid = FirebaseAuth.instance.currentUser!.uid;

    // Listen to changes in the user's Firestore document
    _sub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen((snapshot) {
          if (!mounted) return;

          setState(() {
            profile = snapshot.data();
            loaded = true;
          });
        });
  }

  @override
  void dispose() {
    // Cancel the listener when leaving the screen
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (!loaded) {
      body = const Center(child: CircularProgressIndicator());
    } else if (profile == null) {
      body = const Center(child: Text('No profile yet'));
    } else {
      body = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Name: ${profile!['name']}'),
          const SizedBox(height: 16),

          Text('Email: ${profile!['email']}'),
          const SizedBox(height: 16),

          Text('Phone: ${profile!['phone']}'),
          const SizedBox(height: 16),

          Text('Travel style: ${profile!['travelStyle']}'),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sensors),
            tooltip: 'Sensor Lab',
            onPressed: () {
              context.push('/sensors');
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () async {
              await PresenceService().stop();
              await FirebaseAuth.instance.signOut();

              if (!context.mounted) return;
              context.go('/');
            },
          ),
        ],
      ),
      body: body,
    );
  }
}

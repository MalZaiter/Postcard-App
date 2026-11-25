
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'chat_screen.dart';
import '../data/last_seen.dart';

class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Buddies'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Something went wrong.'),
            );
          }

          final buddies = snapshot.data?.docs ?? [];

          if (buddies.isEmpty) {
            return const Center(
              child: Text('No buddies yet.'),
            );
          }

          return ListView.builder(
            itemCount: buddies.length,
            itemBuilder: (context, index) {
              final buddy = buddies[index];

              return BuddyTile(
                userId: buddy.id,
                profile: buddy.data(),
                isYou: buddy.id == currentUserId,

              );
            },
          );
        },
      ),
    );
  }
}

class BuddyTile extends StatelessWidget {
  final String userId;
  final Map<String, dynamic> profile;
  final bool isYou;

  const BuddyTile({
    super.key,
    required this.userId,
    required this.profile,
    required this.isYou,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance
          .ref('status/$userId')
          .onValue,
      builder: (context, snapshot) {
        final statusData = snapshot.data?.snapshot.value;

        final status = statusData is Map
            ? statusData
            : null;

        final isOnline = status?['state'] == 'online';

        final timestamp = status?['lastSeen'];
        final int? millis =
        timestamp is num ? timestamp.toInt() : null;

        String presenceText;

        if (snapshot.hasError) {
          presenceText = 'Status unavailable';
        } else if (isOnline) {
          presenceText = 'Online';
        } else {
          presenceText = 'Last seen ${lastSeenText(millis)}';
        }

        return ListTile(
          onTap: isYou
              ? null
              : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatScreen(
                  peerId: userId,
                  peerName: profile['name'] ?? 'Traveler',
                ),
              ),
            );
          },
          leading: Icon(
            Icons.circle,
            size: 12,
            color: isOnline ? Colors.green : Colors.grey,
          ),
          title: Text(
            '${profile['name'] ?? 'Traveler'}${isYou ? ' (you)' : ''}',
          ),
          subtitle: Text(
            'Travel style: ${profile['travelStyle'] ?? 'Not specified'}',
          ),
          trailing: Text(presenceText),
        );
      },
    );
  }
}

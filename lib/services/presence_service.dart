
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  DatabaseReference get _statusRef {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _database.child('status/$uid');
  }

  Map<String, dynamic> get _online => {
    'state': 'online',
    'lastSeen': ServerValue.timestamp,
  };

  Map<String, dynamic> get _offline => {
    'state': 'offline',
    'lastSeen': ServerValue.timestamp,
  };

  void start() {
    final connectedRef = _database.child('.info/connected');

    connectedRef.onValue.listen((event) async {
      final connected = event.snapshot.value as bool? ?? false;

      if (!connected) return;

      // Register the offline operation before setting online.
      await _statusRef.onDisconnect().set(_offline);

      // Now mark the user as online.
      await _statusRef.set(_online);
    });
  }

  Future<void> setOnline() async {
    await _statusRef.set(_online);
  }

  Future<void> setOffline() async {
    await _statusRef.set(_offline);
  }

  Future<void> stop() async {
    await setOffline();
  }
}

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'
    hide EmailAuthProvider, PhoneAuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';

import 'event.dart';
import 'firebase_options.dart';
import 'guest_book_message.dart';

enum Attending { yes, no, unknown }

class ApplicationState extends ChangeNotifier {
  ApplicationState() {
    init();
  }

  bool _loggedIn = false;
  bool get loggedIn => _loggedIn;

  StreamSubscription<QuerySnapshot>? _guestBookSubscription;
  List<GuestBookMessage> _guestBookMessages = [];
  List<GuestBookMessage> get guestBookMessages => _guestBookMessages;

  StreamSubscription<QuerySnapshot>? _eventsSubscription;
  List<Event> _events = [];
  List<Event> get events => _events;

  String? _currentEventId;
  StreamSubscription<QuerySnapshot>? _eventAttendeesSubscription;
  int _attendees = 0;
  int get attendees => _attendees;

  Attending _attending = Attending.unknown;
  StreamSubscription<DocumentSnapshot>? _attendingSubscription;
  Attending get attending => _attending;
  set attending(Attending attending) {
    if (_currentEventId == null || FirebaseAuth.instance.currentUser == null)
      return;
    final userDoc = FirebaseFirestore.instance
        .collection('events')
        .doc(_currentEventId)
        .collection('attendees')
        .doc(FirebaseAuth.instance.currentUser!.uid);
    if (attending == Attending.yes) {
      userDoc.set(<String, dynamic>{'attending': true});
    } else {
      userDoc.set(<String, dynamic>{'attending': false});
    }
  }

  Future<void> init() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    FirebaseUIAuth.configureProviders([EmailAuthProvider()]);

    _eventsSubscription = FirebaseFirestore.instance
        .collection('events')
        .orderBy('date')
        .snapshots()
        .listen((snapshot) {
          _events = [];
          for (final document in snapshot.docs) {
            _events.add(
              Event(
                id: document.id,
                title: document.data()['title'] as String,
                date: document.data()['date'] as String,
                description: document.data()['description'] as String,
              ),
            );
          }
          notifyListeners();
        });

    FirebaseAuth.instance.userChanges().listen((user) {
      if (user != null) {
        _loggedIn = true;
        if (_currentEventId != null) {
          _subscribeGuestBookAndAttending(_currentEventId!, user.uid);
        }
      } else {
        _loggedIn = false;
        _guestBookMessages = [];
        _attending = Attending.unknown;
        _guestBookSubscription?.cancel();
        _attendingSubscription?.cancel();
      }
      notifyListeners();
    });
  }

  void subscribeToEvent(String eventId) {
    _currentEventId = eventId;

    _eventAttendeesSubscription?.cancel();
    _eventAttendeesSubscription = FirebaseFirestore.instance
        .collection('events')
        .doc(eventId)
        .collection('attendees')
        .where('attending', isEqualTo: true)
        .snapshots()
        .listen((snapshot) {
          _attendees = snapshot.docs.length;
          notifyListeners();
        });

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _subscribeGuestBookAndAttending(eventId, user.uid);
    }
  }

  void _subscribeGuestBookAndAttending(String eventId, String uid) {
    _guestBookSubscription?.cancel();
    _guestBookSubscription = FirebaseFirestore.instance
        .collection('events')
        .doc(eventId)
        .collection('guestbook')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
          _guestBookMessages = [];
          for (final document in snapshot.docs) {
            _guestBookMessages.add(
              GuestBookMessage(
                name: document.data()['name'] as String,
                message: document.data()['text'] as String,
              ),
            );
          }
          notifyListeners();
        });

    _attendingSubscription?.cancel();
    _attendingSubscription = FirebaseFirestore.instance
        .collection('events')
        .doc(eventId)
        .collection('attendees')
        .doc(uid)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.data() != null) {
            if (snapshot.data()!['attending'] as bool) {
              _attending = Attending.yes;
            } else {
              _attending = Attending.no;
            }
          } else {
            _attending = Attending.unknown;
          }
          notifyListeners();
        });
  }

  void unsubscribeFromEvent() {
    _currentEventId = null;
    _attendees = 0;
    _attending = Attending.unknown;
    _guestBookMessages = [];
    _eventAttendeesSubscription?.cancel();
    _guestBookSubscription?.cancel();
    _attendingSubscription?.cancel();
    Future.microtask(notifyListeners);
  }

  Future<DocumentReference> addMessageToGuestBook(String message) {
    if (!_loggedIn) {
      throw Exception('Must be logged in');
    }
    if (_currentEventId == null) {
      throw Exception('No event selected');
    }

    return FirebaseFirestore.instance
        .collection('events')
        .doc(_currentEventId)
        .collection('guestbook')
        .add(<String, dynamic>{
          'text': message,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'name': FirebaseAuth.instance.currentUser!.displayName,
          'userId': FirebaseAuth.instance.currentUser!.uid,
        });
  }

  Future<DocumentReference> addEvent({
    required String title,
    required String date,
    required String description,
  }) {
    return FirebaseFirestore.instance.collection('events').add(
      <String, dynamic>{
        'title': title,
        'date': date,
        'description': description,
      },
    );
  }

  Future<void> updateEvent(
    String id, {
    required String title,
    required String date,
    required String description,
  }) {
    return FirebaseFirestore.instance.collection('events').doc(id).update(
      <String, dynamic>{
        'title': title,
        'date': date,
        'description': description,
      },
    );
  }

  Future<void> deleteEvent(String id) {
    return FirebaseFirestore.instance.collection('events').doc(id).delete();
  }

  @override
  void dispose() {
    _eventsSubscription?.cancel();
    _eventAttendeesSubscription?.cancel();
    _guestBookSubscription?.cancel();
    _attendingSubscription?.cancel();
    super.dispose();
  }
}

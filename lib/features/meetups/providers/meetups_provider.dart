import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/meetup.dart';

class MeetupsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Meetup> _meetups = [];
  bool _isLoading = false;
  bool _useFirestore = true;
  String? _errorMessage;

  List<Meetup> get meetups => _meetups;
  List<Meetup> get upcomingMeetups =>
      _meetups.where((m) => m.isUpcoming).toList();
  List<Meetup> get todayMeetups => _meetups.where((m) => m.isToday).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadMeetups() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_useFirestore) {
        print('Loading meetups from Firestore...');
        final snapshot = await _firestore
            .collection('meetups')
            .where('dateTime', isGreaterThan: DateTime.now().toIso8601String())
            .orderBy('dateTime')
            .get();

        _meetups = snapshot.docs.map((doc) {
          return Meetup.fromJson({
            'id': doc.id,
            ...doc.data(),
          });
        }).toList();

        print('Loaded ${_meetups.length} meetups from Firestore');
      } else {
        print('Using dummy meetups (Firestore unavailable)');
        await Future.delayed(const Duration(milliseconds: 500));
        _meetups = _getDummyMeetups();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading meetups: $e');
      if (e.toString().toLowerCase().contains('database') ||
          e.toString().toLowerCase().contains('unavailable')) {
        _errorMessage = 'Using offline mode.';
        _useFirestore = false;
        _meetups = _getDummyMeetups();
      } else {
        _errorMessage = e.toString();
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createMeetup(Meetup meetup) async {
    try {
      if (_useFirestore) {
        print('Creating meetup in Firestore...');
        final docRef =
            await _firestore.collection('meetups').add(meetup.toJson());
        await docRef.update({'id': docRef.id});
        print('Meetup created with ID: ${docRef.id}');
        await loadMeetups(); // Reload meetups
      } else {
        print('Cannot create meetup - Firestore unavailable');
        _errorMessage = 'Cannot create meetups in offline mode';
        notifyListeners();
      }
    } catch (e) {
      print('Error creating meetup: $e');
      _errorMessage = 'Failed to create meetup: $e';
      notifyListeners();
    }
  }

  List<Meetup> getMeetupsByGroup(String groupId) {
    return _meetups.where((m) => m.groupId == groupId).toList();
  }

  List<Meetup> _getDummyMeetups() {
    return [
      Meetup(
        id: '1',
        groupId: '1',
        title: 'Sprint Planning Session',
        description: 'Plan next sprint and assign tasks',
        location: 'University Library - Study Room 3',
        latitude: 40.7128,
        longitude: -74.0060,
        dateTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
        agenda: 'Review progress, plan next tasks',
        participants: ['1', '2'],
        isPublicLocation: true,
        createdBy: '1',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Meetup(
        id: '2',
        groupId: '2',
        title: 'Study Session',
        description: 'Review data structures concepts',
        location: 'Campus Coffee Shop',
        latitude: 40.7128,
        longitude: -74.0060,
        dateTime: DateTime.now().add(const Duration(days: 3, hours: 4)),
        participants: ['1'],
        isPublicLocation: true,
        createdBy: '1',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}

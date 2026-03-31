import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/group.dart';

class GroupsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Group> _myGroups = [];
  List<Group> _discoverGroups = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _useFirestore = true; // Toggle for Firebase availability

  List<Group> get myGroups => _myGroups;
  List<Group> get discoverGroups => _discoverGroups;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadMyGroups() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_useFirestore) {
        print('Loading groups from Firestore...');
        final snapshot = await _firestore
            .collection('groups')
            .where('members',
                arrayContains: 'current_user_id') // TODO: Use actual user ID
            .get();

        _myGroups = snapshot.docs.map((doc) {
          return Group.fromJson({
            'id': doc.id,
            ...doc.data(),
          });
        }).toList();

        print('Loaded ${_myGroups.length} groups from Firestore');
      } else {
        print('Using dummy data (Firestore unavailable)');
        await Future.delayed(const Duration(milliseconds: 500));
        _myGroups = _getDummyGroups();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading groups: $e');
      if (e.toString().toLowerCase().contains('database') &&
          e.toString().toLowerCase().contains('does not exist')) {
        _errorMessage = 'Firebase Firestore not set up. Using offline mode.';
        _useFirestore = false;
        _myGroups = _getDummyGroups();
      } else if (e.toString().toLowerCase().contains('unavailable')) {
        _errorMessage = 'Firestore unavailable. Using offline mode.';
        _useFirestore = false;
        _myGroups = _getDummyGroups();
      } else {
        _errorMessage = e.toString();
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDiscoverGroups() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_useFirestore) {
        print('Loading discover groups from Firestore...');
        final snapshot = await _firestore
            .collection('groups')
            .where('isPublic', isEqualTo: true)
            .limit(20)
            .get();

        _discoverGroups = snapshot.docs.map((doc) {
          return Group.fromJson({
            'id': doc.id,
            ...doc.data(),
          });
        }).toList();

        print(
            'Loaded ${_discoverGroups.length} discover groups from Firestore');
      } else {
        print('Using dummy discover data (Firestore unavailable)');
        await Future.delayed(const Duration(milliseconds: 500));
        _discoverGroups = _getDummyDiscoverGroups();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading discover groups: $e');
      if (e.toString().toLowerCase().contains('database') ||
          e.toString().toLowerCase().contains('unavailable')) {
        _errorMessage = 'Using offline mode.';
        _useFirestore = false;
        _discoverGroups = _getDummyDiscoverGroups();
      } else {
        _errorMessage = e.toString();
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createGroup(Group group) async {
    try {
      if (_useFirestore) {
        print('Creating group in Firestore...');
        final docRef =
            await _firestore.collection('groups').add(group.toJson());
        await docRef.update({'id': docRef.id});
        print('Group created with ID: ${docRef.id}');
        await loadMyGroups(); // Reload groups
      } else {
        print('Cannot create group - Firestore unavailable');
        _errorMessage = 'Cannot create groups in offline mode';
        notifyListeners();
      }
    } catch (e) {
      print('Error creating group: $e');
      _errorMessage = 'Failed to create group: $e';
      notifyListeners();
    }
  }

  Group? getGroupById(String groupId) {
    try {
      return _myGroups.firstWhere((group) => group.id == groupId);
    } catch (e) {
      return null;
    }
  }

  List<Group> _getDummyGroups() {
    return [
      Group(
        id: '1',
        name: 'Web Programming Project',
        description: 'Building a full-stack web application',
        type: GroupType.project,
        subject: 'Computer Science',
        members: [
          GroupMember(
            userId: '1',
            name: 'Arafat',
            role: MemberRole.leader,
            joinedAt: DateTime.now().subtract(const Duration(days: 30)),
            lastActive: DateTime.now(),
            contributionScore: 85,
          ),
          GroupMember(
            userId: '2',
            name: 'Sarah',
            role: MemberRole.member,
            joinedAt: DateTime.now().subtract(const Duration(days: 28)),
            lastActive: DateTime.now().subtract(const Duration(days: 2)),
            contributionScore: 70,
          ),
        ],
        objective: 'Complete full-stack web application by end of semester',
        progress: 0.65,
        deadline: DateTime.now().add(const Duration(days: 30)),
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        lastActivity: DateTime.now(),
        health: GroupHealth(
          activityLevel: HealthStatus.healthy,
          participationBalance: HealthStatus.warning,
          recommendation: 'One member needs support',
        ),
      ),
      Group(
        id: '2',
        name: 'Data Structures Study Group',
        description: 'Preparing for final exams',
        type: GroupType.study,
        subject: 'Computer Science',
        members: [
          GroupMember(
            userId: '1',
            name: 'Arafat',
            role: MemberRole.member,
            joinedAt: DateTime.now().subtract(const Duration(days: 15)),
            lastActive: DateTime.now().subtract(const Duration(days: 5)),
            contributionScore: 40,
          ),
        ],
        objective: 'Master data structures for final exam',
        progress: 0.3,
        deadline: DateTime.now().add(const Duration(days: 20)),
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        lastActivity: DateTime.now().subtract(const Duration(days: 5)),
        health: GroupHealth(
          activityLevel: HealthStatus.warning,
          participationBalance: HealthStatus.healthy,
          recommendation: 'Low activity - schedule a meetup',
          inactiveMembers: ['1'],
        ),
      ),
    ];
  }

  List<Group> _getDummyDiscoverGroups() {
    return [
      Group(
        id: '3',
        name: 'Machine Learning Research',
        description: 'Exploring neural networks',
        type: GroupType.research,
        subject: 'Artificial Intelligence',
        members: [],
        objective: 'Research paper on neural networks',
        progress: 0.0,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        lastActivity: DateTime.now(),
        health: GroupHealth(
          activityLevel: HealthStatus.healthy,
          participationBalance: HealthStatus.healthy,
        ),
      ),
    ];
  }
}

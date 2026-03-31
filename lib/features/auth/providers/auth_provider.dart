import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/models/user.dart';

class AuthProvider extends ChangeNotifier {
  final firebase_auth.FirebaseAuth _firebaseAuth =
      firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  String? _verificationId;
  int? _resendToken;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _checkAuthState();
  }

  void _checkAuthState() {
    _firebaseAuth.authStateChanges().listen((firebaseUser) {
      if (firebaseUser != null) {
        _loadUserData(firebaseUser.uid);
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserData(String userId) async {
    try {
      print('Loading user data for: $userId');
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        print('User document exists, loading data...');
        _currentUser = User.fromJson({
          'id': doc.id,
          ...doc.data()!,
        });
        notifyListeners();
      } else {
        print('User document does not exist, creating new user...');
        _currentUser = User(
          id: userId,
          name: _firebaseAuth.currentUser?.displayName ?? 'User',
          email: _firebaseAuth.currentUser?.email ?? '',
          university: '',
          courses: [],
          interests: [],
          collaborationPreferences: [],
          createdAt: DateTime.now(),
        );
        await _firestore
            .collection('users')
            .doc(userId)
            .set(_currentUser!.toJson());
        print('User document created successfully');
        notifyListeners();
      }
    } catch (e) {
      print('Error loading user data: $e');
      _errorMessage = 'Failed to load user data: $e';
      _currentUser = User(
        id: userId,
        name: _firebaseAuth.currentUser?.displayName ?? 'User',
        email: _firebaseAuth.currentUser?.email ?? '',
        university: '',
        courses: [],
        interests: [],
        collaborationPreferences: [],
        createdAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  Future<bool> signUpWithEmail(
      String email, String password, String name) async {
    try {
      print('SignUp: Starting signup process...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('SignUp: Creating Firebase user...');
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('SignUp: User created with UID: ${credential.user?.uid}');
      await credential.user?.updateDisplayName(name);

      if (credential.user != null) {
        print('SignUp: Creating Firestore user document...');
        final newUser = User(
          id: credential.user!.uid,
          name: name,
          email: email,
          university: '',
          courses: [],
          interests: [],
          collaborationPreferences: [],
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(newUser.id)
            .set(newUser.toJson());
        print('SignUp: User document created successfully');
      }

      _isLoading = false;
      notifyListeners();
      print('SignUp: Success!');
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('SignUp: Firebase Auth Exception: ${e.code} - ${e.message}');
      _errorMessage = _getAuthErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      print('SignUp: Unexpected error: $e');
      _errorMessage = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    try {
      print('SignIn: Starting sign in process...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('SignIn: Attempting Firebase sign in...');
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('SignIn: Sign in successful!');
      _isLoading = false;
      notifyListeners();
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('SignIn: Firebase Auth Exception: ${e.code} - ${e.message}');
      _errorMessage = _getAuthErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      print('SignIn: Unexpected error: $e');
      _errorMessage = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      print('GoogleSignIn: Starting Google sign in...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Trigger the Google Sign In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        print('GoogleSignIn: User canceled');
        _isLoading = false;
        notifyListeners();
        return false;
      }

      print('GoogleSignIn: Getting authentication...');
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('GoogleSignIn: Signing in to Firebase...');
      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      // Create user profile if it doesn't exist
      if (userCredential.user != null) {
        final userId = userCredential.user!.uid;
        final doc = await _firestore.collection('users').doc(userId).get();

        if (!doc.exists) {
          print('GoogleSignIn: Creating new user profile...');
          final newUser = User(
            id: userId,
            name: userCredential.user!.displayName ?? 'User',
            email: userCredential.user!.email ?? '',
            photoUrl: userCredential.user!.photoURL,
            university: '',
            courses: [],
            interests: [],
            collaborationPreferences: [],
            createdAt: DateTime.now(),
          );

          await _firestore
              .collection('users')
              .doc(userId)
              .set(newUser.toJson());
          print('GoogleSignIn: User profile created');
        }
      }

      _isLoading = false;
      notifyListeners();
      print('GoogleSignIn: Success!');
      return true;
    } catch (e) {
      print('GoogleSignIn: Error: $e');
      _errorMessage = 'Google sign-in failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
    _currentUser = null;
    notifyListeners();
  }

  // Phone Authentication Methods
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId, int? resendToken) onCodeSent,
    required Function(String error) onVerificationFailed,
    required Function(firebase_auth.PhoneAuthCredential credential)
        onVerificationCompleted,
  }) async {
    try {
      print('PhoneAuth: Starting verification for: $phoneNumber');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted:
            (firebase_auth.PhoneAuthCredential credential) async {
          print('PhoneAuth: Auto-verification completed');
          onVerificationCompleted(credential);
          _isLoading = false;
          notifyListeners();
        },
        verificationFailed: (firebase_auth.FirebaseAuthException e) {
          print('PhoneAuth: Verification failed: ${e.code} - ${e.message}');
          String errorMessage;
          if (e.code == 'invalid-phone-number') {
            errorMessage = 'Invalid phone number format';
          } else if (e.code == 'too-many-requests') {
            errorMessage = 'Too many requests. Please try again later';
          } else if (e.code == 'missing-phone-number') {
            errorMessage = 'Phone number is required';
          } else {
            errorMessage = 'Verification failed: ${e.message}';
          }
          _errorMessage = errorMessage;
          _isLoading = false;
          notifyListeners();
          onVerificationFailed(errorMessage);
        },
        codeSent: (String verificationId, int? resendToken) {
          print('PhoneAuth: Code sent - Verification ID: $verificationId');
          _verificationId = verificationId;
          _resendToken = resendToken;
          _isLoading = false;
          notifyListeners();
          onCodeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print('PhoneAuth: Auto-retrieval timeout');
          _verificationId = verificationId;
          notifyListeners();
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      print('PhoneAuth: Unexpected error: $e');
      _errorMessage = 'Phone verification failed: $e';
      _isLoading = false;
      notifyListeners();
      onVerificationFailed(_errorMessage!);
    }
  }

  Future<bool> signInWithPhoneCredential(
    firebase_auth.PhoneAuthCredential credential,
  ) async {
    try {
      print('PhoneAuth: Signing in with credential...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      if (userCredential.user != null) {
        final userId = userCredential.user!.uid;
        final doc = await _firestore.collection('users').doc(userId).get();

        if (!doc.exists) {
          print('PhoneAuth: Creating new user profile...');
          final newUser = User(
            id: userId,
            name: userCredential.user!.displayName ?? 'User',
            email: userCredential.user!.email ?? '',
            photoUrl: userCredential.user!.photoURL,
            university: '',
            courses: [],
            interests: [],
            collaborationPreferences: [],
            createdAt: DateTime.now(),
          );

          await _firestore
              .collection('users')
              .doc(userId)
              .set(newUser.toJson());
          print('PhoneAuth: User profile created');
        }
      }

      _isLoading = false;
      notifyListeners();
      print('PhoneAuth: Success!');
      return true;
    } catch (e) {
      print('PhoneAuth: Sign in error: $e');
      _errorMessage = 'Phone sign-in failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyOtpAndSignIn(String otp) async {
    if (_verificationId == null) {
      _errorMessage = 'Verification ID is null. Please request OTP again.';
      notifyListeners();
      return false;
    }

    try {
      print('PhoneAuth: Creating credential with OTP');
      final credential = firebase_auth.PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      return await signInWithPhoneCredential(credential);
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('PhoneAuth: OTP verification failed: ${e.code} - ${e.message}');
      if (e.code == 'invalid-verification-code') {
        _errorMessage = 'Invalid OTP code. Please try again.';
      } else if (e.code == 'session-expired') {
        _errorMessage = 'OTP expired. Please request a new one.';
      } else {
        _errorMessage = 'OTP verification failed: ${e.message}';
      }
      notifyListeners();
      return false;
    } catch (e) {
      print('PhoneAuth: Unexpected error during OTP verification: $e');
      _errorMessage = 'Verification failed: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> updateUserProfile({
    required String university,
    required List<String> courses,
    required List<String> interests,
    required List<String> collaborationPreferences,
  }) async {
    if (_currentUser == null) return;

    try {
      await _firestore.collection('users').doc(_currentUser!.id).update({
        'university': university,
        'courses': courses,
        'interests': interests,
        'collaborationPreferences': collaborationPreferences,
      });

      _currentUser = User(
        id: _currentUser!.id,
        name: _currentUser!.name,
        email: _currentUser!.email,
        photoUrl: _currentUser!.photoUrl,
        university: university,
        courses: courses,
        interests: interests,
        collaborationPreferences: collaborationPreferences,
        createdAt: _currentUser!.createdAt,
      );

      notifyListeners();
    } catch (e) {
      print('Error updating user profile: $e');
      _errorMessage = 'Failed to update profile';
      notifyListeners();
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

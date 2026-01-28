import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Sign up with email and password
  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String campus,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'phone': phone,
          'campus': campus,
          'plan': 'free',
          'planExpiresAt': null,
          'createdAt': FieldValue.serverTimestamp(),
        });

        return user;
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
    return null;
  }

  // Sign in with email and password
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }
  // Add these methods to FirebaseAuthService class

  Future<String> getUserPlan(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      final data = doc.data();

      // Check if plan has expired
      if (data?['planExpiresAt'] != null) {
        final expiresAt = (data!['planExpiresAt'] as Timestamp).toDate();
        if (DateTime.now().isAfter(expiresAt)) {
          // Plan expired, downgrade to free
          await _firestore.collection('users').doc(uid).update({
            'plan': 'free',
            'planExpiresAt': null,
          });
          return 'free';
        }
      }

      return data?['plan'] ?? 'free';
    } catch (e) {
      print('Error getting user plan: $e');
      return 'free';
    }
  }

  Future<void> upgradeToPremium(String uid, {bool yearly = false}) async {
    try {
      final expiresAt = yearly
          ? DateTime.now().add(const Duration(days: 365))
          : DateTime.now().add(const Duration(days: 30));

      await _firestore.collection('users').doc(uid).update({
        'plan': 'premium',
        'planExpiresAt': Timestamp.fromDate(expiresAt),
      });
    } catch (e) {
      print('Error upgrading to premium: $e');
      throw Exception('Failed to upgrade plan');
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'Invalid email address.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}

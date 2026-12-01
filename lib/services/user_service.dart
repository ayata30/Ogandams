
import 'package:cloud_firestore/cloud_firestore.dart';

/// Handles user role information stored in Firestore.
class UserService {
  /// Provides access to the Firestore database.
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  /// Checks whether a user has an administrator account.
  /// Admin documents are stored in the admins collection.
  /// Each document ID matches the user's Firebase UID.
  Future<bool> isAdmin(String uid) async {
    final document = await _firestore
        .collection('admins')
        .doc(uid)
        .get();

    return document.exists;
  }
}

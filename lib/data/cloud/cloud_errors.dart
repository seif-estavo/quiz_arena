import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/cloud_failure.dart';

/// Runs a Firestore request and turns its errors into a [CloudFailure].
Future<T> guardCloud<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on FirebaseException catch (error) {
    throw CloudFailure(switch (error.code) {
      'unavailable' => 'No internet connection.',
      'permission-denied' => 'You are not allowed to do that.',
      _ => 'Something went wrong. Please try again.',
    });
  }
}

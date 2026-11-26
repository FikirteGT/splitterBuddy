import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitterbuddy/core/errors/app_exceptions.dart';
import 'package:splitterbuddy/features/authentication/data/repositories/auth_repository.dart';
import 'package:splitterbuddy/features/authentication/domain/models/user_profile.dart';
import 'package:splitterbuddy/features/authentication/presentation/controllers/auth_controller.dart';

class MockAuthRepository implements AuthRepository {
  bool shouldFail = false;
  String? failMessage;
  String? lastEmailSent;

  @override
  Stream<User?> get authStateChanges => const Stream.empty();

  @override
  User? get currentUser => null;

  @override
  Stream<UserProfile?> streamUserProfile(String uid) => const Stream.empty();

  @override
  Future<UserProfile?> getUserProfile(String uid) async => null;

  @override
  Future<UserProfile> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<UserProfile> signInAnonymously({required String displayName}) async {
    throw UnimplementedError();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    lastEmailSent = email;
    if (shouldFail) {
      throw AuthException(failMessage ?? 'Failed to send password reset email');
    }
  }

  @override
  Future<void> updateDisplayName(String uid, String newName) async {}

  @override
  Future<void> addWorkspaceToUser(String uid, String workspaceId) async {}

  @override
  Future<void> removeWorkspaceFromUser(String uid, String workspaceId) async {}

  @override
  Future<void> signOut() async {}
}

void main() {
  group('Password Reset Tests', () {
    test('sendPasswordResetEmail succeeds and returns null error', () async {
      final mockRepo = MockAuthRepository();
      final controller = AuthController(authRepository: mockRepo);

      final error = await controller.sendPasswordResetEmail('test@example.com');

      expect(error, isNull);
      expect(mockRepo.lastEmailSent, 'test@example.com');
      controller.dispose();
    });

    test('sendPasswordResetEmail returns error message on failure', () async {
      final mockRepo = MockAuthRepository()
        ..shouldFail = true
        ..failMessage = 'No account found with this email.';
      final controller = AuthController(authRepository: mockRepo);

      final error = await controller.sendPasswordResetEmail('notfound@example.com');

      expect(error, 'No account found with this email.');
      controller.dispose();
    });
  });
}

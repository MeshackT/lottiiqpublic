import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_event.dart';
import 'package:lottoiq/authentication/auth/auth_state.dart';
import 'package:lottoiq/notifications/local_notifications.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthBloc({FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance,
      super(AuthInitial()) {
    // Login event
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await _firebaseAuth.signInWithEmailAndPassword(
          email: event.email,
          password: event.password,
        );
        emit(AuthSuccess());
      } catch (e) {
        emit(AuthFailure("Login failed: ${_parseFirebaseError(e)}"));
      }
    });

    // Register event
    on<RegisterRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        UserCredential cred = await _firebaseAuth
            .createUserWithEmailAndPassword(
              email: event.email,
              password: event.password,
            );

        await _firestore.collection('users').doc(cred.user!.uid).set({
          'email': event.email,
          'name': event.name,
          'createdAt': DateTime.now(),
        });

        emit(AuthSuccess());
      } catch (e) {
        emit(AuthFailure("Register failed: ${_parseFirebaseError(e)}"));
      }
    });

    // Reset password event
    on<ResetPasswordRequested>((event, emit) async {
      logger.i(
        'ResetPasswordRequested event triggered with email: ${event.email}',
      ); // Debug print

      emit(AuthLoading());
      try {
        await _firebaseAuth.sendPasswordResetEmail(email: event.email);

        logger.i(
          'Password reset email sent successfully to: ${event.email}',
        ); // Debug print

        emit(AuthSuccess());
      } catch (e) {
        logger.i('Password reset failed: $e'); // Debug print

        emit(AuthFailure("Password reset failed: ${_parseFirebaseError(e)}"));
      }
    });
    // Logout event
    on<LogoutRequested>((event, emit) async {
      await _firebaseAuth.signOut();
      emit(AuthInitial());
    });

    // Delete account event
    on<DeleteAccountRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = _firebaseAuth.currentUser;
        if (user != null) {
          final uid = user.uid;

          // Delete Firestore user data
          await _firestore.collection('users').doc(uid).delete();

          // Delete Firebase user account
          await user.delete();

          emit(AuthInitial());
        } else {
          emit(AuthFailure("No user currently signed in."));
        }
      } catch (e) {
        emit(AuthFailure("Delete account failed: ${_parseFirebaseError(e)}"));
      }
    });

    // Fetch user details event
    on<FetchUserDetailsRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = _firebaseAuth.currentUser;
        if (user != null) {
          final doc = await _firestore.collection('users').doc(user.uid).get();

          if (doc.exists) {
            final email = doc.data()?['email'] ?? user.email ?? 'No Email';
            final name = doc.data()?['name'] ?? 'No User Name';
            emit(AuthUserDetailsLoaded(email, name));
          } else {
            emit(AuthFailure("User data not found"));
          }
        } else {
          emit(AuthFailure("No user logged in"));
        }
      } catch (e) {
        emit(
          AuthFailure("Fetch user details failed: ${_parseFirebaseError(e)}"),
        );
      }
    });
  }

  // Basic error parser, can be expanded for Firebase exceptions
  String _parseFirebaseError(dynamic error) {
    return error.toString();
  }
}

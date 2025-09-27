abstract class AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  LoginRequested(this.email, this.password);
}

class RegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String name;

  RegisterRequested(this.email, this.password, this.name);
}

class LogoutRequested extends AuthEvent {}

// Reset password
class ResetPasswordRequested extends AuthEvent {
  final String email;

  ResetPasswordRequested(this.email);
}

// Delete account
class DeleteAccountRequested extends AuthEvent {}

// Fetch profile details
class FetchUserDetailsRequested extends AuthEvent {}

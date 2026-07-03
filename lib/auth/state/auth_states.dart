abstract class AuthState {}

class AuthInitialState extends AuthState {}

class AuthLoadingState extends AuthState {}

class AuthSuccessState extends AuthState {}

class AuthErrorState extends AuthState {
  final String? message;
  AuthErrorState([this.message]);
}

class AuthLoginSuccessState extends AuthState {}

class AuthSignupNavigateToVerifyState extends AuthState {
  final String name;
  final String email;
  final String password;
  AuthSignupNavigateToVerifyState({
    required this.name,
    required this.email,
    required this.password,
  });
}

class AuthSignupVerifySuccessState extends AuthState {}

class AuthForgotStepChangedState extends AuthState {
  final int step;
  AuthForgotStepChangedState(this.step);
}

class AuthResetPasswordSuccessState extends AuthState {}

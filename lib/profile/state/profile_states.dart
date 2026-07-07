abstract class ProfileState {}

class ProfileInitialState extends ProfileState {}

class ProfileUserLoadedState extends ProfileState {
  final Map<String, dynamic>? user;
  ProfileUserLoadedState(this.user);
}

class ProfileTabChangedState extends ProfileState {
  final String tab;
  ProfileTabChangedState(this.tab);
}

class ProfileScenarioChangedState extends ProfileState {
  final String scenario;
  ProfileScenarioChangedState(this.scenario);
}

class ProfileLoadingState extends ProfileState {}

class ProfileSuccessState extends ProfileState {}

class ProfileLoggedOutState extends ProfileState {}

class ProfileDeletedState extends ProfileState {}

class ProfileErrorState extends ProfileState {}

class ProfileDeleteAccountErrorState extends ProfileState {
  final String message;
  ProfileDeleteAccountErrorState(this.message);
}

class ProfileUserLoadingState extends ProfileState {}

class ProfileUpdateNameLoadingState extends ProfileState {}

class ProfileUpdateNameSuccessState extends ProfileState {
  final String message;
  ProfileUpdateNameSuccessState(this.message);
}

class ProfileUpdateNameErrorState extends ProfileState {
  final String message;
  ProfileUpdateNameErrorState(this.message);
}

class ProfileChangePasswordLoadingState extends ProfileState {}

class ProfileChangePasswordSuccessState extends ProfileState {
  final String message;
  ProfileChangePasswordSuccessState(this.message);
}

class ProfileChangePasswordErrorState extends ProfileState {
  final String message;
  ProfileChangePasswordErrorState(this.message);
}

class ProfileRequestEmailChangeLoadingState extends ProfileState {}

class ProfileRequestEmailChangeSuccessState extends ProfileState {
  final String message;
  ProfileRequestEmailChangeSuccessState(this.message);
}

class ProfileRequestEmailChangeErrorState extends ProfileState {
  final String message;
  ProfileRequestEmailChangeErrorState(this.message);
}

class ProfileConfirmEmailChangeLoadingState extends ProfileState {}

class ProfileConfirmEmailChangeSuccessState extends ProfileState {
  final String message;
  ProfileConfirmEmailChangeSuccessState(this.message);
}

class ProfileConfirmEmailChangeErrorState extends ProfileState {
  final String message;
  ProfileConfirmEmailChangeErrorState(this.message);
}

class ProfileLocaleChangedState extends ProfileState {
  final String languageCode;
  ProfileLocaleChangedState(this.languageCode);
}

class ProfilePrivacyPolicyLoadingState extends ProfileState {}

class ProfilePrivacyPolicyLoadedState extends ProfileState {
  final Map<String, dynamic> policy;
  ProfilePrivacyPolicyLoadedState(this.policy);
}

class ProfilePrivacyPolicyErrorState extends ProfileState {
  final String message;
  ProfilePrivacyPolicyErrorState(this.message);
}

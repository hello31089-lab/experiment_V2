/// Authenticated session returned by login/register/restore.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.nextStep,
    required this.userName,
    required this.userEmail,
    required this.onboardingCompleted,
  });

  final String accessToken;
  final String refreshToken;
  final String nextStep;
  final String userName;
  final String userEmail;
  final bool onboardingCompleted;

  bool get needsOnboarding => nextStep == 'onboarding_interests';
}

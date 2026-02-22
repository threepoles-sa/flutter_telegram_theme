/// Defines the type of onboarding flow to determine which screens to show.
enum OnboardingFlowType {
  /// Standard onboarding flow for new users registering their first salon
  standard,

  /// Flow for creating a new branch within an existing organization
  newBranch,

  /// Flow for creating a new organization
  newOrganization,
}

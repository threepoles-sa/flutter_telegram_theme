class InvitationModel {
  final String referralCode;
  final List<String> benefits;
  final String appUrl;
  final String shareMessage;

  InvitationModel({
    required this.referralCode,
    required this.benefits,
    required this.appUrl,
    required this.shareMessage,
  });
}

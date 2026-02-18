final class RemoteConfigKeys {
  RemoteConfigKeys._();

  static const String isInvoiceGenerationEnabled = 'invoice_generation_enabled';
  static const String isDeactivateContractEnabled =
      'deactivate_contract_enabled';
  static const String shareekPaymentEnableUrl = 'shareek_payment_enable_url';
  static const String supportNumber = 'support_number';
  static const String minimumAppVersionAndroid = 'minimum_app_version_android';
  static const String minimumAppVersionIOS = 'minimum_app_version_ios';

  // Invitation module
  static const String appUrl = 'app_url';
  static const String invitationMessage = 'invitation_message';
  static const String invitationBenefits = 'invitation_benefits';
  static const String paidPlanFeatures = 'paid_plain_features';

  // Subscription module
  static const String subscriptionManagementLoginUrl =
      'subscription_management_login_url';
  static const String quickSiteLoginFeature = 'quick_site_login_feature';
  static const String feedbackTagsTranslation = 'feedback_tags_tr';
  static const String featureFlags = 'feature_flags';
  static const String fiderConfig = 'fider_config';
  static const String clientSiteUrl = 'client_site_url';
  static const String promoBanners = 'promo_banners';
}

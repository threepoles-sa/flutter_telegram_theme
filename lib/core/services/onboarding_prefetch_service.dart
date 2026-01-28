import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';

class OnboardingPrefetchService {
  OnboardingPrefetchService({this.content});

  OnboardingContentModel? content;

  bool get hasContent => content != null;

  void setContent(OnboardingContentModel newContent) {
    content = newContent;
  }

  OnboardingContentModel? getContent() => content;
}

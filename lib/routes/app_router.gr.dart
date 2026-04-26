// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AccountInformationView]
class AccountInformationRoute
    extends PageRouteInfo<AccountInformationRouteArgs> {
  AccountInformationRoute({
    dynamic Function(User?, Salon?)? onUpdated,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AccountInformationRoute.name,
         args: AccountInformationRouteArgs(onUpdated: onUpdated, key: key),
         initialChildren: children,
       );

  static const String name = 'AccountInformationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AccountInformationRouteArgs>(
        orElse: () => const AccountInformationRouteArgs(),
      );
      return AccountInformationView(onUpdated: args.onUpdated, key: args.key);
    },
  );
}

class AccountInformationRouteArgs {
  const AccountInformationRouteArgs({this.onUpdated, this.key});

  final dynamic Function(User?, Salon?)? onUpdated;

  final Key? key;

  @override
  String toString() {
    return 'AccountInformationRouteArgs{onUpdated: $onUpdated, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AccountInformationRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [AppSettingsView]
class AppSettingsRoute extends PageRouteInfo<void> {
  const AppSettingsRoute({List<PageRouteInfo>? children})
    : super(AppSettingsRoute.name, initialChildren: children);

  static const String name = 'AppSettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AppSettingsView();
    },
  );
}

/// generated route for
/// [AppearanceView]
class AppearanceRoute extends PageRouteInfo<void> {
  const AppearanceRoute({List<PageRouteInfo>? children})
    : super(AppearanceRoute.name, initialChildren: children);

  static const String name = 'AppearanceRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AppearanceView();
    },
  );
}

/// generated route for
/// [BaseView]
class BaseRoute extends PageRouteInfo<void> {
  const BaseRoute({List<PageRouteInfo>? children})
    : super(BaseRoute.name, initialChildren: children);

  static const String name = 'BaseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const BaseView();
    },
  );
}

/// generated route for
/// [BranchesBaseView]
class BranchesBaseRoute extends PageRouteInfo<void> {
  const BranchesBaseRoute({List<PageRouteInfo>? children})
    : super(BranchesBaseRoute.name, initialChildren: children);

  static const String name = 'BranchesBaseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const BranchesBaseView();
    },
  );
}

/// generated route for
/// [BranchesView]
class BranchesRoute extends PageRouteInfo<BranchesRouteArgs> {
  BranchesRoute({
    Key? key,
    String? salonInvitationCode,
    List<PageRouteInfo>? children,
  }) : super(
         BranchesRoute.name,
         args: BranchesRouteArgs(
           key: key,
           salonInvitationCode: salonInvitationCode,
         ),
         rawQueryParams: {'salon_code': salonInvitationCode},
         initialChildren: children,
       );

  static const String name = 'BranchesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<BranchesRouteArgs>(
        orElse: () => BranchesRouteArgs(
          salonInvitationCode: queryParams.optString('salon_code'),
        ),
      );
      return BranchesView(
        key: args.key,
        salonInvitationCode: args.salonInvitationCode,
      );
    },
  );
}

class BranchesRouteArgs {
  const BranchesRouteArgs({this.key, this.salonInvitationCode});

  final Key? key;

  final String? salonInvitationCode;

  @override
  String toString() {
    return 'BranchesRouteArgs{key: $key, salonInvitationCode: $salonInvitationCode}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BranchesRouteArgs) return false;
    return key == other.key && salonInvitationCode == other.salonInvitationCode;
  }

  @override
  int get hashCode => key.hashCode ^ salonInvitationCode.hashCode;
}

/// generated route for
/// [CampaignView]
class CampaignRoute extends PageRouteInfo<void> {
  const CampaignRoute({List<PageRouteInfo>? children})
    : super(CampaignRoute.name, initialChildren: children);

  static const String name = 'CampaignRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CampaignView();
    },
  );
}

/// generated route for
/// [ClientDetailsView]
class ClientDetailsRoute extends PageRouteInfo<ClientDetailsRouteArgs> {
  ClientDetailsRoute({
    required String id,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ClientDetailsRoute.name,
         args: ClientDetailsRouteArgs(id: id, key: key),
         initialChildren: children,
       );

  static const String name = 'ClientDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ClientDetailsRouteArgs>();
      return ClientDetailsView(id: args.id, key: args.key);
    },
  );
}

class ClientDetailsRouteArgs {
  const ClientDetailsRouteArgs({required this.id, this.key});

  final String id;

  final Key? key;

  @override
  String toString() {
    return 'ClientDetailsRouteArgs{id: $id, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ClientDetailsRouteArgs) return false;
    return id == other.id && key == other.key;
  }

  @override
  int get hashCode => id.hashCode ^ key.hashCode;
}

/// generated route for
/// [CreatePostView]
class CreatePostRoute extends PageRouteInfo<CreatePostRouteArgs> {
  CreatePostRoute({
    Key? key,
    dynamic Function()? onPostCreated,
    FeedbackRepository? feedbackRepository,
    FeedbackCubit? feedbackCubit,
    List<PageRouteInfo>? children,
  }) : super(
         CreatePostRoute.name,
         args: CreatePostRouteArgs(
           key: key,
           onPostCreated: onPostCreated,
           feedbackRepository: feedbackRepository,
           feedbackCubit: feedbackCubit,
         ),
         initialChildren: children,
       );

  static const String name = 'CreatePostRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CreatePostRouteArgs>(
        orElse: () => const CreatePostRouteArgs(),
      );
      return CreatePostView(
        key: args.key,
        onPostCreated: args.onPostCreated,
        feedbackRepository: args.feedbackRepository,
        feedbackCubit: args.feedbackCubit,
      );
    },
  );
}

class CreatePostRouteArgs {
  const CreatePostRouteArgs({
    this.key,
    this.onPostCreated,
    this.feedbackRepository,
    this.feedbackCubit,
  });

  final Key? key;

  final dynamic Function()? onPostCreated;

  final FeedbackRepository? feedbackRepository;

  final FeedbackCubit? feedbackCubit;

  @override
  String toString() {
    return 'CreatePostRouteArgs{key: $key, onPostCreated: $onPostCreated, feedbackRepository: $feedbackRepository, feedbackCubit: $feedbackCubit}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatePostRouteArgs) return false;
    return key == other.key &&
        feedbackRepository == other.feedbackRepository &&
        feedbackCubit == other.feedbackCubit;
  }

  @override
  int get hashCode =>
      key.hashCode ^ feedbackRepository.hashCode ^ feedbackCubit.hashCode;
}

/// generated route for
/// [CustomTemplatesView]
class CustomTemplatesRoute extends PageRouteInfo<void> {
  const CustomTemplatesRoute({List<PageRouteInfo>? children})
    : super(CustomTemplatesRoute.name, initialChildren: children);

  static const String name = 'CustomTemplatesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CustomTemplatesView();
    },
  );
}

/// generated route for
/// [EnvManagementView]
class EnvManagementRoute extends PageRouteInfo<void> {
  const EnvManagementRoute({List<PageRouteInfo>? children})
    : super(EnvManagementRoute.name, initialChildren: children);

  static const String name = 'EnvManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const EnvManagementView();
    },
  );
}

/// generated route for
/// [FeedbackView]
class FeedbackRoute extends PageRouteInfo<void> {
  const FeedbackRoute({List<PageRouteInfo>? children})
    : super(FeedbackRoute.name, initialChildren: children);

  static const String name = 'FeedbackRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const FeedbackView();
    },
  );
}

/// generated route for
/// [FinancialHistoryContractsStandaloneView]
class FinancialHistoryContractsStandaloneRoute
    extends PageRouteInfo<FinancialHistoryContractsStandaloneRouteArgs> {
  FinancialHistoryContractsStandaloneRoute({
    User? user,
    void Function(Contract)? onContractAdded,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         FinancialHistoryContractsStandaloneRoute.name,
         args: FinancialHistoryContractsStandaloneRouteArgs(
           user: user,
           onContractAdded: onContractAdded,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'FinancialHistoryContractsStandaloneRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<FinancialHistoryContractsStandaloneRouteArgs>(
        orElse: () => const FinancialHistoryContractsStandaloneRouteArgs(),
      );
      return FinancialHistoryContractsStandaloneView(
        user: args.user,
        onContractAdded: args.onContractAdded,
        key: args.key,
      );
    },
  );
}

class FinancialHistoryContractsStandaloneRouteArgs {
  const FinancialHistoryContractsStandaloneRouteArgs({
    this.user,
    this.onContractAdded,
    this.key,
  });

  final User? user;

  final void Function(Contract)? onContractAdded;

  final Key? key;

  @override
  String toString() {
    return 'FinancialHistoryContractsStandaloneRouteArgs{user: $user, onContractAdded: $onContractAdded, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! FinancialHistoryContractsStandaloneRouteArgs) return false;
    return user == other.user && key == other.key;
  }

  @override
  int get hashCode => user.hashCode ^ key.hashCode;
}

/// generated route for
/// [FinancialHistoryIncentivesStandaloneView]
class FinancialHistoryIncentivesStandaloneRoute
    extends PageRouteInfo<FinancialHistoryIncentivesStandaloneRouteArgs> {
  FinancialHistoryIncentivesStandaloneRoute({
    User? user,
    dynamic Function(Incentive)? onIncentiveUpdated,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         FinancialHistoryIncentivesStandaloneRoute.name,
         args: FinancialHistoryIncentivesStandaloneRouteArgs(
           user: user,
           onIncentiveUpdated: onIncentiveUpdated,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'FinancialHistoryIncentivesStandaloneRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<FinancialHistoryIncentivesStandaloneRouteArgs>(
        orElse: () => const FinancialHistoryIncentivesStandaloneRouteArgs(),
      );
      return FinancialHistoryIncentivesStandaloneView(
        user: args.user,
        onIncentiveUpdated: args.onIncentiveUpdated,
        key: args.key,
      );
    },
  );
}

class FinancialHistoryIncentivesStandaloneRouteArgs {
  const FinancialHistoryIncentivesStandaloneRouteArgs({
    this.user,
    this.onIncentiveUpdated,
    this.key,
  });

  final User? user;

  final dynamic Function(Incentive)? onIncentiveUpdated;

  final Key? key;

  @override
  String toString() {
    return 'FinancialHistoryIncentivesStandaloneRouteArgs{user: $user, onIncentiveUpdated: $onIncentiveUpdated, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! FinancialHistoryIncentivesStandaloneRouteArgs) return false;
    return user == other.user && key == other.key;
  }

  @override
  int get hashCode => user.hashCode ^ key.hashCode;
}

/// generated route for
/// [FinancialHistoryView]
class FinancialHistoryRoute extends PageRouteInfo<FinancialHistoryRouteArgs> {
  FinancialHistoryRoute({
    String? specialistId,
    QueryList<Contract>? initQueryContracts,
    QueryList<Incentive>? initQueryIncentives,
    dynamic Function(Incentive)? onIncentiveUpdated,
    bool isSetup = false,
    dynamic Function()? onSpecialistAdded,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         FinancialHistoryRoute.name,
         args: FinancialHistoryRouteArgs(
           specialistId: specialistId,
           initQueryContracts: initQueryContracts,
           initQueryIncentives: initQueryIncentives,
           onIncentiveUpdated: onIncentiveUpdated,
           isSetup: isSetup,
           onSpecialistAdded: onSpecialistAdded,
           key: key,
         ),
         rawPathParams: {'id': specialistId},
         initialChildren: children,
       );

  static const String name = 'FinancialHistoryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<FinancialHistoryRouteArgs>(
        orElse: () =>
            FinancialHistoryRouteArgs(specialistId: pathParams.optString('id')),
      );
      return FinancialHistoryView(
        specialistId: args.specialistId,
        initQueryContracts: args.initQueryContracts,
        initQueryIncentives: args.initQueryIncentives,
        onIncentiveUpdated: args.onIncentiveUpdated,
        isSetup: args.isSetup,
        onSpecialistAdded: args.onSpecialistAdded,
        key: args.key,
      );
    },
  );
}

class FinancialHistoryRouteArgs {
  const FinancialHistoryRouteArgs({
    this.specialistId,
    this.initQueryContracts,
    this.initQueryIncentives,
    this.onIncentiveUpdated,
    this.isSetup = false,
    this.onSpecialistAdded,
    this.key,
  });

  final String? specialistId;

  final QueryList<Contract>? initQueryContracts;

  final QueryList<Incentive>? initQueryIncentives;

  final dynamic Function(Incentive)? onIncentiveUpdated;

  final bool isSetup;

  final dynamic Function()? onSpecialistAdded;

  final Key? key;

  @override
  String toString() {
    return 'FinancialHistoryRouteArgs{specialistId: $specialistId, initQueryContracts: $initQueryContracts, initQueryIncentives: $initQueryIncentives, onIncentiveUpdated: $onIncentiveUpdated, isSetup: $isSetup, onSpecialistAdded: $onSpecialistAdded, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! FinancialHistoryRouteArgs) return false;
    return specialistId == other.specialistId &&
        initQueryContracts == other.initQueryContracts &&
        initQueryIncentives == other.initQueryIncentives &&
        isSetup == other.isSetup &&
        key == other.key;
  }

  @override
  int get hashCode =>
      specialistId.hashCode ^
      initQueryContracts.hashCode ^
      initQueryIncentives.hashCode ^
      isSetup.hashCode ^
      key.hashCode;
}

/// generated route for
/// [ForceUpdateView]
class ForceUpdateRoute extends PageRouteInfo<ForceUpdateRouteArgs> {
  ForceUpdateRoute({
    required PlayxVersionUpdateInfo info,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ForceUpdateRoute.name,
         args: ForceUpdateRouteArgs(info: info, key: key),
         initialChildren: children,
       );

  static const String name = 'ForceUpdateRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ForceUpdateRouteArgs>();
      return ForceUpdateView(info: args.info, key: args.key);
    },
  );
}

class ForceUpdateRouteArgs {
  const ForceUpdateRouteArgs({required this.info, this.key});

  final PlayxVersionUpdateInfo info;

  final Key? key;

  @override
  String toString() {
    return 'ForceUpdateRouteArgs{info: $info, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ForceUpdateRouteArgs) return false;
    return info == other.info && key == other.key;
  }

  @override
  int get hashCode => info.hashCode ^ key.hashCode;
}

/// generated route for
/// [HelpCenterView]
class HelpCenterRoute extends PageRouteInfo<HelpCenterRouteArgs> {
  HelpCenterRoute({
    Key? key,
    String? title,
    String? query,
    List<PageRouteInfo>? children,
  }) : super(
         HelpCenterRoute.name,
         args: HelpCenterRouteArgs(key: key, title: title, query: query),
         rawQueryParams: {'title': title, 'query': query},
         initialChildren: children,
       );

  static const String name = 'HelpCenterRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<HelpCenterRouteArgs>(
        orElse: () => HelpCenterRouteArgs(
          title: queryParams.optString('title'),
          query: queryParams.optString('query'),
        ),
      );
      return HelpCenterView(
        key: args.key,
        title: args.title,
        query: args.query,
      );
    },
  );
}

class HelpCenterRouteArgs {
  const HelpCenterRouteArgs({this.key, this.title, this.query});

  final Key? key;

  final String? title;

  final String? query;

  @override
  String toString() {
    return 'HelpCenterRouteArgs{key: $key, title: $title, query: $query}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! HelpCenterRouteArgs) return false;
    return key == other.key && title == other.title && query == other.query;
  }

  @override
  int get hashCode => key.hashCode ^ title.hashCode ^ query.hashCode;
}

/// generated route for
/// [HomeView]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomeView();
    },
  );
}

/// generated route for
/// [IntroView]
class IntroRoute extends PageRouteInfo<IntroRouteArgs> {
  IntroRoute({Key? key, String? routeTo, List<PageRouteInfo>? children})
    : super(
        IntroRoute.name,
        args: IntroRouteArgs(key: key, routeTo: routeTo),
        initialChildren: children,
      );

  static const String name = 'IntroRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<IntroRouteArgs>(
        orElse: () => const IntroRouteArgs(),
      );
      return IntroView(key: args.key, routeTo: args.routeTo);
    },
  );
}

class IntroRouteArgs {
  const IntroRouteArgs({this.key, this.routeTo});

  final Key? key;

  final String? routeTo;

  @override
  String toString() {
    return 'IntroRouteArgs{key: $key, routeTo: $routeTo}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! IntroRouteArgs) return false;
    return key == other.key && routeTo == other.routeTo;
  }

  @override
  int get hashCode => key.hashCode ^ routeTo.hashCode;
}

/// generated route for
/// [InvitationView]
class InvitationRoute extends PageRouteInfo<void> {
  const InvitationRoute({List<PageRouteInfo>? children})
    : super(InvitationRoute.name, initialChildren: children);

  static const String name = 'InvitationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const InvitationView();
    },
  );
}

/// generated route for
/// [InvoiceTemplatesView]
class InvoiceTemplatesRoute extends PageRouteInfo<void> {
  const InvoiceTemplatesRoute({List<PageRouteInfo>? children})
    : super(InvoiceTemplatesRoute.name, initialChildren: children);

  static const String name = 'InvoiceTemplatesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const InvoiceTemplatesView();
    },
  );
}

/// generated route for
/// [JoinSalonView]
class JoinSalonRoute extends PageRouteInfo<JoinSalonRouteArgs> {
  JoinSalonRoute({Key? key, String? salonCode, List<PageRouteInfo>? children})
    : super(
        JoinSalonRoute.name,
        args: JoinSalonRouteArgs(key: key, salonCode: salonCode),
        rawQueryParams: {'salon_code': salonCode},
        initialChildren: children,
      );

  static const String name = 'JoinSalonRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<JoinSalonRouteArgs>(
        orElse: () =>
            JoinSalonRouteArgs(salonCode: queryParams.optString('salon_code')),
      );
      return JoinSalonView(key: args.key, salonCode: args.salonCode);
    },
  );
}

class JoinSalonRouteArgs {
  const JoinSalonRouteArgs({this.key, this.salonCode});

  final Key? key;

  final String? salonCode;

  @override
  String toString() {
    return 'JoinSalonRouteArgs{key: $key, salonCode: $salonCode}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! JoinSalonRouteArgs) return false;
    return key == other.key && salonCode == other.salonCode;
  }

  @override
  int get hashCode => key.hashCode ^ salonCode.hashCode;
}

/// generated route for
/// [ListsView]
class ListsRoute extends PageRouteInfo<ListsRouteArgs> {
  ListsRoute({Key? key, List<PageRouteInfo>? children})
    : super(
        ListsRoute.name,
        args: ListsRouteArgs(key: key),
        initialChildren: children,
      );

  static const String name = 'ListsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ListsRouteArgs>(
        orElse: () => const ListsRouteArgs(),
      );
      return ListsView(key: args.key);
    },
  );
}

class ListsRouteArgs {
  const ListsRouteArgs({this.key});

  final Key? key;

  @override
  String toString() {
    return 'ListsRouteArgs{key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ListsRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [ListsViewBaseView]
class ListsViewBaseRoute extends PageRouteInfo<void> {
  const ListsViewBaseRoute({List<PageRouteInfo>? children})
    : super(ListsViewBaseRoute.name, initialChildren: children);

  static const String name = 'ListsViewBaseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ListsViewBaseView();
    },
  );
}

/// generated route for
/// [NavigationBarView]
class NavigationBarRoute extends PageRouteInfo<NavigationBarRouteArgs> {
  NavigationBarRoute({
    Key? key,
    dynamic Function()? onInit,
    List<PageRouteInfo>? children,
  }) : super(
         NavigationBarRoute.name,
         args: NavigationBarRouteArgs(key: key, onInit: onInit),
         initialChildren: children,
       );

  static const String name = 'NavigationBarRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NavigationBarRouteArgs>(
        orElse: () => const NavigationBarRouteArgs(),
      );
      return NavigationBarView(key: args.key, onInit: args.onInit);
    },
  );
}

class NavigationBarRouteArgs {
  const NavigationBarRouteArgs({this.key, this.onInit});

  final Key? key;

  final dynamic Function()? onInit;

  @override
  String toString() {
    return 'NavigationBarRouteArgs{key: $key, onInit: $onInit}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NavigationBarRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [NewContractView]
class NewContractRoute extends PageRouteInfo<NewContractRouteArgs> {
  NewContractRoute({
    required String specialistId,
    Contract? latestContract,
    User? user,
    Key? key,
    void Function(Contract)? onContractAdded,
    List<PageRouteInfo>? children,
  }) : super(
         NewContractRoute.name,
         args: NewContractRouteArgs(
           specialistId: specialistId,
           latestContract: latestContract,
           user: user,
           key: key,
           onContractAdded: onContractAdded,
         ),
         initialChildren: children,
       );

  static const String name = 'NewContractRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NewContractRouteArgs>();
      return NewContractView(
        specialistId: args.specialistId,
        latestContract: args.latestContract,
        user: args.user,
        key: args.key,
        onContractAdded: args.onContractAdded,
      );
    },
  );
}

class NewContractRouteArgs {
  const NewContractRouteArgs({
    required this.specialistId,
    this.latestContract,
    this.user,
    this.key,
    this.onContractAdded,
  });

  final String specialistId;

  final Contract? latestContract;

  final User? user;

  final Key? key;

  final void Function(Contract)? onContractAdded;

  @override
  String toString() {
    return 'NewContractRouteArgs{specialistId: $specialistId, latestContract: $latestContract, user: $user, key: $key, onContractAdded: $onContractAdded}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NewContractRouteArgs) return false;
    return specialistId == other.specialistId &&
        latestContract == other.latestContract &&
        user == other.user &&
        key == other.key;
  }

  @override
  int get hashCode =>
      specialistId.hashCode ^
      latestContract.hashCode ^
      user.hashCode ^
      key.hashCode;
}

/// generated route for
/// [NewIncentiveView]
class NewIncentiveRoute extends PageRouteInfo<NewIncentiveRouteArgs> {
  NewIncentiveRoute({
    String? specialistId,
    dynamic Function(Incentive?)? onIncentiveAdded,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         NewIncentiveRoute.name,
         args: NewIncentiveRouteArgs(
           specialistId: specialistId,
           onIncentiveAdded: onIncentiveAdded,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'NewIncentiveRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NewIncentiveRouteArgs>(
        orElse: () => const NewIncentiveRouteArgs(),
      );
      return NewIncentiveView(
        specialistId: args.specialistId,
        onIncentiveAdded: args.onIncentiveAdded,
        key: args.key,
      );
    },
  );
}

class NewIncentiveRouteArgs {
  const NewIncentiveRouteArgs({
    this.specialistId,
    this.onIncentiveAdded,
    this.key,
  });

  final String? specialistId;

  final dynamic Function(Incentive?)? onIncentiveAdded;

  final Key? key;

  @override
  String toString() {
    return 'NewIncentiveRouteArgs{specialistId: $specialistId, onIncentiveAdded: $onIncentiveAdded, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NewIncentiveRouteArgs) return false;
    return specialistId == other.specialistId && key == other.key;
  }

  @override
  int get hashCode => specialistId.hashCode ^ key.hashCode;
}

/// generated route for
/// [NewPurchaseView]
class NewPurchaseRoute extends PageRouteInfo<NewPurchaseRouteArgs> {
  NewPurchaseRoute({
    Key? key,
    dynamic Function(Purchase)? onPurchaseAdded,
    Purchase? purchase,
    List<PageRouteInfo>? children,
  }) : super(
         NewPurchaseRoute.name,
         args: NewPurchaseRouteArgs(
           key: key,
           onPurchaseAdded: onPurchaseAdded,
           purchase: purchase,
         ),
         initialChildren: children,
       );

  static const String name = 'NewPurchaseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NewPurchaseRouteArgs>(
        orElse: () => const NewPurchaseRouteArgs(),
      );
      return NewPurchaseView(
        key: args.key,
        onPurchaseAdded: args.onPurchaseAdded,
        purchase: args.purchase,
      );
    },
  );
}

class NewPurchaseRouteArgs {
  const NewPurchaseRouteArgs({this.key, this.onPurchaseAdded, this.purchase});

  final Key? key;

  final dynamic Function(Purchase)? onPurchaseAdded;

  final Purchase? purchase;

  @override
  String toString() {
    return 'NewPurchaseRouteArgs{key: $key, onPurchaseAdded: $onPurchaseAdded, purchase: $purchase}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NewPurchaseRouteArgs) return false;
    return key == other.key && purchase == other.purchase;
  }

  @override
  int get hashCode => key.hashCode ^ purchase.hashCode;
}

/// generated route for
/// [NewReservationView]
class NewReservationRoute extends PageRouteInfo<NewReservationRouteArgs> {
  NewReservationRoute({
    Key? key,
    String? reservationId,
    Reservation? initReservation,
    void Function(Reservation)? onReservationCreated,
    DateTime? initialDateTime,
    bool? isQuickTimeMode,
    ReservationAction action = ReservationAction.create,
    List<PageRouteInfo>? children,
  }) : super(
         NewReservationRoute.name,
         args: NewReservationRouteArgs(
           key: key,
           reservationId: reservationId,
           initReservation: initReservation,
           onReservationCreated: onReservationCreated,
           initialDateTime: initialDateTime,
           isQuickTimeMode: isQuickTimeMode,
           action: action,
         ),
         initialChildren: children,
       );

  static const String name = 'NewReservationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NewReservationRouteArgs>(
        orElse: () => const NewReservationRouteArgs(),
      );
      return NewReservationView(
        key: args.key,
        reservationId: args.reservationId,
        initReservation: args.initReservation,
        onReservationCreated: args.onReservationCreated,
        initialDateTime: args.initialDateTime,
        isQuickTimeMode: args.isQuickTimeMode,
        action: args.action,
      );
    },
  );
}

class NewReservationRouteArgs {
  const NewReservationRouteArgs({
    this.key,
    this.reservationId,
    this.initReservation,
    this.onReservationCreated,
    this.initialDateTime,
    this.isQuickTimeMode,
    this.action = ReservationAction.create,
  });

  final Key? key;

  final String? reservationId;

  final Reservation? initReservation;

  final void Function(Reservation)? onReservationCreated;

  final DateTime? initialDateTime;

  final bool? isQuickTimeMode;

  final ReservationAction action;

  @override
  String toString() {
    return 'NewReservationRouteArgs{key: $key, reservationId: $reservationId, initReservation: $initReservation, onReservationCreated: $onReservationCreated, initialDateTime: $initialDateTime, isQuickTimeMode: $isQuickTimeMode, action: $action}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NewReservationRouteArgs) return false;
    return key == other.key &&
        reservationId == other.reservationId &&
        initReservation == other.initReservation &&
        initialDateTime == other.initialDateTime &&
        isQuickTimeMode == other.isQuickTimeMode &&
        action == other.action;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      reservationId.hashCode ^
      initReservation.hashCode ^
      initialDateTime.hashCode ^
      isQuickTimeMode.hashCode ^
      action.hashCode;
}

/// generated route for
/// [OnboardingView]
class OnboardingRoute extends PageRouteInfo<OnboardingRouteArgs> {
  OnboardingRoute({
    Key? key,
    bool isLoginMode = false,
    bool isCompleteAccount = false,
    OnboardingFlowType flowType = OnboardingFlowType.standard,
    String? organizationId,
    String? organizationName,
    List<PageRouteInfo>? children,
  }) : super(
         OnboardingRoute.name,
         args: OnboardingRouteArgs(
           key: key,
           isLoginMode: isLoginMode,
           isCompleteAccount: isCompleteAccount,
           flowType: flowType,
           organizationId: organizationId,
           organizationName: organizationName,
         ),
         initialChildren: children,
       );

  static const String name = 'OnboardingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OnboardingRouteArgs>(
        orElse: () => const OnboardingRouteArgs(),
      );
      return OnboardingView(
        key: args.key,
        isLoginMode: args.isLoginMode,
        isCompleteAccount: args.isCompleteAccount,
        flowType: args.flowType,
        organizationId: args.organizationId,
        organizationName: args.organizationName,
      );
    },
  );
}

class OnboardingRouteArgs {
  const OnboardingRouteArgs({
    this.key,
    this.isLoginMode = false,
    this.isCompleteAccount = false,
    this.flowType = OnboardingFlowType.standard,
    this.organizationId,
    this.organizationName,
  });

  final Key? key;

  final bool isLoginMode;

  final bool isCompleteAccount;

  final OnboardingFlowType flowType;

  final String? organizationId;

  final String? organizationName;

  @override
  String toString() {
    return 'OnboardingRouteArgs{key: $key, isLoginMode: $isLoginMode, isCompleteAccount: $isCompleteAccount, flowType: $flowType, organizationId: $organizationId, organizationName: $organizationName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OnboardingRouteArgs) return false;
    return key == other.key &&
        isLoginMode == other.isLoginMode &&
        isCompleteAccount == other.isCompleteAccount &&
        flowType == other.flowType &&
        organizationId == other.organizationId &&
        organizationName == other.organizationName;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      isLoginMode.hashCode ^
      isCompleteAccount.hashCode ^
      flowType.hashCode ^
      organizationId.hashCode ^
      organizationName.hashCode;
}

/// generated route for
/// [OpeningHoursView]
class OpeningHoursRoute extends PageRouteInfo<OpeningHoursRouteArgs> {
  OpeningHoursRoute({
    dynamic Function(List<WeekDay>)? onWeekDaysChanged,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         OpeningHoursRoute.name,
         args: OpeningHoursRouteArgs(
           onWeekDaysChanged: onWeekDaysChanged,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'OpeningHoursRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OpeningHoursRouteArgs>(
        orElse: () => const OpeningHoursRouteArgs(),
      );
      return OpeningHoursView(
        onWeekDaysChanged: args.onWeekDaysChanged,
        key: args.key,
      );
    },
  );
}

class OpeningHoursRouteArgs {
  const OpeningHoursRouteArgs({this.onWeekDaysChanged, this.key});

  final dynamic Function(List<WeekDay>)? onWeekDaysChanged;

  final Key? key;

  @override
  String toString() {
    return 'OpeningHoursRouteArgs{onWeekDaysChanged: $onWeekDaysChanged, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OpeningHoursRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [OrganizationsToUserJoinRequestsView]
class OrganizationsToUserJoinRequestsRoute
    extends PageRouteInfo<OrganizationsToUserJoinRequestsRouteArgs> {
  OrganizationsToUserJoinRequestsRoute({
    Key? key,
    String? userInvitationCode,
    List<PageRouteInfo>? children,
  }) : super(
         OrganizationsToUserJoinRequestsRoute.name,
         args: OrganizationsToUserJoinRequestsRouteArgs(
           key: key,
           userInvitationCode: userInvitationCode,
         ),
         rawQueryParams: {'user_code': userInvitationCode},
         initialChildren: children,
       );

  static const String name = 'OrganizationsToUserJoinRequestsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<OrganizationsToUserJoinRequestsRouteArgs>(
        orElse: () => OrganizationsToUserJoinRequestsRouteArgs(
          userInvitationCode: queryParams.optString('user_code'),
        ),
      );
      return OrganizationsToUserJoinRequestsView(
        key: args.key,
        userInvitationCode: args.userInvitationCode,
      );
    },
  );
}

class OrganizationsToUserJoinRequestsRouteArgs {
  const OrganizationsToUserJoinRequestsRouteArgs({
    this.key,
    this.userInvitationCode,
  });

  final Key? key;

  final String? userInvitationCode;

  @override
  String toString() {
    return 'OrganizationsToUserJoinRequestsRouteArgs{key: $key, userInvitationCode: $userInvitationCode}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OrganizationsToUserJoinRequestsRouteArgs) return false;
    return key == other.key && userInvitationCode == other.userInvitationCode;
  }

  @override
  int get hashCode => key.hashCode ^ userInvitationCode.hashCode;
}

/// generated route for
/// [OtpView]
class OtpRoute extends PageRouteInfo<OtpRouteArgs> {
  OtpRoute({
    required String dialCode,
    required String phoneNumber,
    required String otp,
    required VerificationPurpose verificationPurpose,
    required String objectId,
    String? newAccountPassword,
    Map<String, dynamic>? registrationRequestBody,
    Future<void> Function()? onOtpValidated,
    String? confirmPassword,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         OtpRoute.name,
         args: OtpRouteArgs(
           dialCode: dialCode,
           phoneNumber: phoneNumber,
           otp: otp,
           verificationPurpose: verificationPurpose,
           objectId: objectId,
           newAccountPassword: newAccountPassword,
           registrationRequestBody: registrationRequestBody,
           onOtpValidated: onOtpValidated,
           confirmPassword: confirmPassword,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'OtpRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OtpRouteArgs>();
      return OtpView(
        dialCode: args.dialCode,
        phoneNumber: args.phoneNumber,
        otp: args.otp,
        verificationPurpose: args.verificationPurpose,
        objectId: args.objectId,
        newAccountPassword: args.newAccountPassword,
        registrationRequestBody: args.registrationRequestBody,
        onOtpValidated: args.onOtpValidated,
        confirmPassword: args.confirmPassword,
        key: args.key,
      );
    },
  );
}

class OtpRouteArgs {
  const OtpRouteArgs({
    required this.dialCode,
    required this.phoneNumber,
    required this.otp,
    required this.verificationPurpose,
    required this.objectId,
    this.newAccountPassword,
    this.registrationRequestBody,
    this.onOtpValidated,
    this.confirmPassword,
    this.key,
  });

  final String dialCode;

  final String phoneNumber;

  final String otp;

  final VerificationPurpose verificationPurpose;

  final String objectId;

  final String? newAccountPassword;

  final Map<String, dynamic>? registrationRequestBody;

  final Future<void> Function()? onOtpValidated;

  final String? confirmPassword;

  final Key? key;

  @override
  String toString() {
    return 'OtpRouteArgs{dialCode: $dialCode, phoneNumber: $phoneNumber, otp: $otp, verificationPurpose: $verificationPurpose, objectId: $objectId, newAccountPassword: $newAccountPassword, registrationRequestBody: $registrationRequestBody, onOtpValidated: $onOtpValidated, confirmPassword: $confirmPassword, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OtpRouteArgs) return false;
    return dialCode == other.dialCode &&
        phoneNumber == other.phoneNumber &&
        otp == other.otp &&
        verificationPurpose == other.verificationPurpose &&
        objectId == other.objectId &&
        newAccountPassword == other.newAccountPassword &&
        const MapEquality<String, dynamic>().equals(
          registrationRequestBody,
          other.registrationRequestBody,
        ) &&
        confirmPassword == other.confirmPassword &&
        key == other.key;
  }

  @override
  int get hashCode =>
      dialCode.hashCode ^
      phoneNumber.hashCode ^
      otp.hashCode ^
      verificationPurpose.hashCode ^
      objectId.hashCode ^
      newAccountPassword.hashCode ^
      const MapEquality<String, dynamic>().hash(registrationRequestBody) ^
      confirmPassword.hashCode ^
      key.hashCode;
}

/// generated route for
/// [PaymentResultView]
class PaymentResultRoute extends PageRouteInfo<PaymentResultRouteArgs> {
  PaymentResultRoute({
    Key? key,
    String? tapId,
    String? id,
    String? transactionId,
    String? gatewayTransactionId,
    List<PageRouteInfo>? children,
  }) : super(
         PaymentResultRoute.name,
         args: PaymentResultRouteArgs(
           key: key,
           tapId: tapId,
           id: id,
           transactionId: transactionId,
           gatewayTransactionId: gatewayTransactionId,
         ),
         rawQueryParams: {
           'tap_id': tapId,
           'id': id,
           'transaction_id': transactionId,
           'gateway_transaction_id': gatewayTransactionId,
         },
         initialChildren: children,
       );

  static const String name = 'PaymentResultRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<PaymentResultRouteArgs>(
        orElse: () => PaymentResultRouteArgs(
          tapId: queryParams.optString('tap_id'),
          id: queryParams.optString('id'),
          transactionId: queryParams.optString('transaction_id'),
          gatewayTransactionId: queryParams.optString('gateway_transaction_id'),
        ),
      );
      return PaymentResultView(
        key: args.key,
        tapId: args.tapId,
        id: args.id,
        transactionId: args.transactionId,
        gatewayTransactionId: args.gatewayTransactionId,
      );
    },
  );
}

class PaymentResultRouteArgs {
  const PaymentResultRouteArgs({
    this.key,
    this.tapId,
    this.id,
    this.transactionId,
    this.gatewayTransactionId,
  });

  final Key? key;

  final String? tapId;

  final String? id;

  final String? transactionId;

  final String? gatewayTransactionId;

  @override
  String toString() {
    return 'PaymentResultRouteArgs{key: $key, tapId: $tapId, id: $id, transactionId: $transactionId, gatewayTransactionId: $gatewayTransactionId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PaymentResultRouteArgs) return false;
    return key == other.key &&
        tapId == other.tapId &&
        id == other.id &&
        transactionId == other.transactionId &&
        gatewayTransactionId == other.gatewayTransactionId;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      tapId.hashCode ^
      id.hashCode ^
      transactionId.hashCode ^
      gatewayTransactionId.hashCode;
}

/// generated route for
/// [PlacePickerView]
class PlacePickerRoute extends PageRouteInfo<PlacePickerRouteArgs> {
  PlacePickerRoute({
    Key? key,
    LatLng? initialPosition,
    bool isPickOpeningHours = false,
    void Function(Map<String, dynamic>)? onPlacePicked,
    List<PageRouteInfo>? children,
  }) : super(
         PlacePickerRoute.name,
         args: PlacePickerRouteArgs(
           key: key,
           initialPosition: initialPosition,
           isPickOpeningHours: isPickOpeningHours,
           onPlacePicked: onPlacePicked,
         ),
         initialChildren: children,
       );

  static const String name = 'PlacePickerRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PlacePickerRouteArgs>(
        orElse: () => const PlacePickerRouteArgs(),
      );
      return PlacePickerView(
        key: args.key,
        initialPosition: args.initialPosition,
        isPickOpeningHours: args.isPickOpeningHours,
        onPlacePicked: args.onPlacePicked,
      );
    },
  );
}

class PlacePickerRouteArgs {
  const PlacePickerRouteArgs({
    this.key,
    this.initialPosition,
    this.isPickOpeningHours = false,
    this.onPlacePicked,
  });

  final Key? key;

  final LatLng? initialPosition;

  final bool isPickOpeningHours;

  final void Function(Map<String, dynamic>)? onPlacePicked;

  @override
  String toString() {
    return 'PlacePickerRouteArgs{key: $key, initialPosition: $initialPosition, isPickOpeningHours: $isPickOpeningHours, onPlacePicked: $onPlacePicked}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PlacePickerRouteArgs) return false;
    return key == other.key &&
        initialPosition == other.initialPosition &&
        isPickOpeningHours == other.isPickOpeningHours;
  }

  @override
  int get hashCode =>
      key.hashCode ^ initialPosition.hashCode ^ isPickOpeningHours.hashCode;
}

/// generated route for
/// [PosManagementView]
class PosManagementRoute extends PageRouteInfo<PosManagementRouteArgs> {
  PosManagementRoute({
    dynamic Function(DeviceModel)? deviceSelectionCallback,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         PosManagementRoute.name,
         args: PosManagementRouteArgs(
           deviceSelectionCallback: deviceSelectionCallback,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'PosManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PosManagementRouteArgs>(
        orElse: () => const PosManagementRouteArgs(),
      );
      return PosManagementView(
        deviceSelectionCallback: args.deviceSelectionCallback,
        key: args.key,
      );
    },
  );
}

class PosManagementRouteArgs {
  const PosManagementRouteArgs({this.deviceSelectionCallback, this.key});

  final dynamic Function(DeviceModel)? deviceSelectionCallback;

  final Key? key;

  @override
  String toString() {
    return 'PosManagementRouteArgs{deviceSelectionCallback: $deviceSelectionCallback, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PosManagementRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [PostDetailsView]
class PostDetailsRoute extends PageRouteInfo<PostDetailsRouteArgs> {
  PostDetailsRoute({
    required FiderPost post,
    dynamic Function()? onPostUpdated,
    FeedbackRepository? feedbackRepository,
    FeedbackCubit? feedbackCubit,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         PostDetailsRoute.name,
         args: PostDetailsRouteArgs(
           post: post,
           onPostUpdated: onPostUpdated,
           feedbackRepository: feedbackRepository,
           feedbackCubit: feedbackCubit,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'PostDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PostDetailsRouteArgs>();
      return PostDetailsView(
        post: args.post,
        onPostUpdated: args.onPostUpdated,
        feedbackRepository: args.feedbackRepository,
        feedbackCubit: args.feedbackCubit,
        key: args.key,
      );
    },
  );
}

class PostDetailsRouteArgs {
  const PostDetailsRouteArgs({
    required this.post,
    this.onPostUpdated,
    this.feedbackRepository,
    this.feedbackCubit,
    this.key,
  });

  final FiderPost post;

  final dynamic Function()? onPostUpdated;

  final FeedbackRepository? feedbackRepository;

  final FeedbackCubit? feedbackCubit;

  final Key? key;

  @override
  String toString() {
    return 'PostDetailsRouteArgs{post: $post, onPostUpdated: $onPostUpdated, feedbackRepository: $feedbackRepository, feedbackCubit: $feedbackCubit, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PostDetailsRouteArgs) return false;
    return post == other.post &&
        feedbackRepository == other.feedbackRepository &&
        feedbackCubit == other.feedbackCubit &&
        key == other.key;
  }

  @override
  int get hashCode =>
      post.hashCode ^
      feedbackRepository.hashCode ^
      feedbackCubit.hashCode ^
      key.hashCode;
}

/// generated route for
/// [PublicRegistrationView]
class PublicRegistrationRoute
    extends PageRouteInfo<PublicRegistrationRouteArgs> {
  PublicRegistrationRoute({
    Key? key,
    String? salonCode,
    List<PageRouteInfo>? children,
  }) : super(
         PublicRegistrationRoute.name,
         args: PublicRegistrationRouteArgs(key: key, salonCode: salonCode),
         rawQueryParams: {'salon_code': salonCode},
         initialChildren: children,
       );

  static const String name = 'PublicRegistrationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<PublicRegistrationRouteArgs>(
        orElse: () => PublicRegistrationRouteArgs(
          salonCode: queryParams.optString('salon_code'),
        ),
      );
      return PublicRegistrationView(key: args.key, salonCode: args.salonCode);
    },
  );
}

class PublicRegistrationRouteArgs {
  const PublicRegistrationRouteArgs({this.key, this.salonCode});

  final Key? key;

  final String? salonCode;

  @override
  String toString() {
    return 'PublicRegistrationRouteArgs{key: $key, salonCode: $salonCode}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PublicRegistrationRouteArgs) return false;
    return key == other.key && salonCode == other.salonCode;
  }

  @override
  int get hashCode => key.hashCode ^ salonCode.hashCode;
}

/// generated route for
/// [PurchaseDetailsView]
class PurchaseDetailsRoute extends PageRouteInfo<PurchaseDetailsRouteArgs> {
  PurchaseDetailsRoute({
    required String id,
    Purchase? purchase,
    void Function(Purchase)? onPurchaseUpdated,
    dynamic Function(Purchase)? onPurchaseAdded,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         PurchaseDetailsRoute.name,
         args: PurchaseDetailsRouteArgs(
           id: id,
           purchase: purchase,
           onPurchaseUpdated: onPurchaseUpdated,
           onPurchaseAdded: onPurchaseAdded,
           key: key,
         ),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'PurchaseDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<PurchaseDetailsRouteArgs>(
        orElse: () => PurchaseDetailsRouteArgs(id: pathParams.getString('id')),
      );
      return PurchaseDetailsView(
        id: args.id,
        purchase: args.purchase,
        onPurchaseUpdated: args.onPurchaseUpdated,
        onPurchaseAdded: args.onPurchaseAdded,
        key: args.key,
      );
    },
  );
}

class PurchaseDetailsRouteArgs {
  const PurchaseDetailsRouteArgs({
    required this.id,
    this.purchase,
    this.onPurchaseUpdated,
    this.onPurchaseAdded,
    this.key,
  });

  final String id;

  final Purchase? purchase;

  final void Function(Purchase)? onPurchaseUpdated;

  final dynamic Function(Purchase)? onPurchaseAdded;

  final Key? key;

  @override
  String toString() {
    return 'PurchaseDetailsRouteArgs{id: $id, purchase: $purchase, onPurchaseUpdated: $onPurchaseUpdated, onPurchaseAdded: $onPurchaseAdded, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PurchaseDetailsRouteArgs) return false;
    return id == other.id && purchase == other.purchase && key == other.key;
  }

  @override
  int get hashCode => id.hashCode ^ purchase.hashCode ^ key.hashCode;
}

/// generated route for
/// [PurchasesManagementBaseView]
class PurchasesManagementBaseRoute extends PageRouteInfo<void> {
  const PurchasesManagementBaseRoute({List<PageRouteInfo>? children})
    : super(PurchasesManagementBaseRoute.name, initialChildren: children);

  static const String name = 'PurchasesManagementBaseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PurchasesManagementBaseView();
    },
  );
}

/// generated route for
/// [PurchasesManagementView]
class PurchasesManagementRoute
    extends PageRouteInfo<PurchasesManagementRouteArgs> {
  PurchasesManagementRoute({
    String? selectedPurchaseId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         PurchasesManagementRoute.name,
         args: PurchasesManagementRouteArgs(
           selectedPurchaseId: selectedPurchaseId,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'PurchasesManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PurchasesManagementRouteArgs>(
        orElse: () => const PurchasesManagementRouteArgs(),
      );
      return PurchasesManagementView(
        selectedPurchaseId: args.selectedPurchaseId,
        key: args.key,
      );
    },
  );
}

class PurchasesManagementRouteArgs {
  const PurchasesManagementRouteArgs({this.selectedPurchaseId, this.key});

  final String? selectedPurchaseId;

  final Key? key;

  @override
  String toString() {
    return 'PurchasesManagementRouteArgs{selectedPurchaseId: $selectedPurchaseId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PurchasesManagementRouteArgs) return false;
    return selectedPurchaseId == other.selectedPurchaseId && key == other.key;
  }

  @override
  int get hashCode => selectedPurchaseId.hashCode ^ key.hashCode;
}

/// generated route for
/// [RatingsView]
class RatingsRoute extends PageRouteInfo<void> {
  const RatingsRoute({List<PageRouteInfo>? children})
    : super(RatingsRoute.name, initialChildren: children);

  static const String name = 'RatingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RatingsView();
    },
  );
}

/// generated route for
/// [ReportsView]
class ReportsRoute extends PageRouteInfo<void> {
  const ReportsRoute({List<PageRouteInfo>? children})
    : super(ReportsRoute.name, initialChildren: children);

  static const String name = 'ReportsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ReportsView();
    },
  );
}

/// generated route for
/// [ReservationConfirmView]
class ReservationConfirmRoute
    extends PageRouteInfo<ReservationConfirmRouteArgs> {
  ReservationConfirmRoute({
    required Reservation reservation,
    required List<Service> services,
    required List<ServicesPackage> servicesPackages,
    required User specialist,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ReservationConfirmRoute.name,
         args: ReservationConfirmRouteArgs(
           reservation: reservation,
           services: services,
           servicesPackages: servicesPackages,
           specialist: specialist,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'ReservationConfirmRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ReservationConfirmRouteArgs>();
      return ReservationConfirmView(
        reservation: args.reservation,
        services: args.services,
        servicesPackages: args.servicesPackages,
        specialist: args.specialist,
        key: args.key,
      );
    },
  );
}

class ReservationConfirmRouteArgs {
  const ReservationConfirmRouteArgs({
    required this.reservation,
    required this.services,
    required this.servicesPackages,
    required this.specialist,
    this.key,
  });

  final Reservation reservation;

  final List<Service> services;

  final List<ServicesPackage> servicesPackages;

  final User specialist;

  final Key? key;

  @override
  String toString() {
    return 'ReservationConfirmRouteArgs{reservation: $reservation, services: $services, servicesPackages: $servicesPackages, specialist: $specialist, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReservationConfirmRouteArgs) return false;
    return reservation == other.reservation &&
        const ListEquality<Service>().equals(services, other.services) &&
        const ListEquality<ServicesPackage>().equals(
          servicesPackages,
          other.servicesPackages,
        ) &&
        specialist == other.specialist &&
        key == other.key;
  }

  @override
  int get hashCode =>
      reservation.hashCode ^
      const ListEquality<Service>().hash(services) ^
      const ListEquality<ServicesPackage>().hash(servicesPackages) ^
      specialist.hashCode ^
      key.hashCode;
}

/// generated route for
/// [ReservationDetailsView]
class ReservationDetailsRoute
    extends PageRouteInfo<ReservationDetailsRouteArgs> {
  ReservationDetailsRoute({
    required String id,
    Reservation? reservation,
    User? specialist,
    User? createdBy,
    dynamic Function(Reservation)? onReservationUpdated,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ReservationDetailsRoute.name,
         args: ReservationDetailsRouteArgs(
           id: id,
           reservation: reservation,
           specialist: specialist,
           createdBy: createdBy,
           onReservationUpdated: onReservationUpdated,
           key: key,
         ),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'ReservationDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ReservationDetailsRouteArgs>(
        orElse: () =>
            ReservationDetailsRouteArgs(id: pathParams.getString('id')),
      );
      return ReservationDetailsView(
        id: args.id,
        reservation: args.reservation,
        specialist: args.specialist,
        createdBy: args.createdBy,
        onReservationUpdated: args.onReservationUpdated,
        key: args.key,
      );
    },
  );
}

class ReservationDetailsRouteArgs {
  const ReservationDetailsRouteArgs({
    required this.id,
    this.reservation,
    this.specialist,
    this.createdBy,
    this.onReservationUpdated,
    this.key,
  });

  final String id;

  final Reservation? reservation;

  final User? specialist;

  final User? createdBy;

  final dynamic Function(Reservation)? onReservationUpdated;

  final Key? key;

  @override
  String toString() {
    return 'ReservationDetailsRouteArgs{id: $id, reservation: $reservation, specialist: $specialist, createdBy: $createdBy, onReservationUpdated: $onReservationUpdated, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReservationDetailsRouteArgs) return false;
    return id == other.id &&
        reservation == other.reservation &&
        specialist == other.specialist &&
        createdBy == other.createdBy &&
        key == other.key;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      reservation.hashCode ^
      specialist.hashCode ^
      createdBy.hashCode ^
      key.hashCode;
}

/// generated route for
/// [ReservationManagementBaseView]
class ReservationManagementBaseRoute extends PageRouteInfo<void> {
  const ReservationManagementBaseRoute({List<PageRouteInfo>? children})
    : super(ReservationManagementBaseRoute.name, initialChildren: children);

  static const String name = 'ReservationManagementBaseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ReservationManagementBaseView();
    },
  );
}

/// generated route for
/// [ReservationManagementView]
class ReservationManagementRoute
    extends PageRouteInfo<ReservationManagementRouteArgs> {
  ReservationManagementRoute({
    String? selectedReservationId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ReservationManagementRoute.name,
         args: ReservationManagementRouteArgs(
           selectedReservationId: selectedReservationId,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'ReservationManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ReservationManagementRouteArgs>(
        orElse: () => const ReservationManagementRouteArgs(),
      );
      return ReservationManagementView(
        selectedReservationId: args.selectedReservationId,
        key: args.key,
      );
    },
  );
}

class ReservationManagementRouteArgs {
  const ReservationManagementRouteArgs({this.selectedReservationId, this.key});

  final String? selectedReservationId;

  final Key? key;

  @override
  String toString() {
    return 'ReservationManagementRouteArgs{selectedReservationId: $selectedReservationId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReservationManagementRouteArgs) return false;
    return selectedReservationId == other.selectedReservationId &&
        key == other.key;
  }

  @override
  int get hashCode => selectedReservationId.hashCode ^ key.hashCode;
}

/// generated route for
/// [ReservationWebsiteManagementView]
class ReservationWebsiteManagementRoute extends PageRouteInfo<void> {
  const ReservationWebsiteManagementRoute({List<PageRouteInfo>? children})
    : super(ReservationWebsiteManagementRoute.name, initialChildren: children);

  static const String name = 'ReservationWebsiteManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ReservationWebsiteManagementView();
    },
  );
}

/// generated route for
/// [RoleEditingView]
class RoleEditingRoute extends PageRouteInfo<RoleEditingRouteArgs> {
  RoleEditingRoute({
    Key? key,
    User? specialist,
    List<UserRole>? preselectedRoles,
    void Function(User)? onRoleUpdated,
    bool pickOnly = false,
    bool showAppBar = false,
    List<PageRouteInfo>? children,
  }) : super(
         RoleEditingRoute.name,
         args: RoleEditingRouteArgs(
           key: key,
           specialist: specialist,
           preselectedRoles: preselectedRoles,
           onRoleUpdated: onRoleUpdated,
           pickOnly: pickOnly,
           showAppBar: showAppBar,
         ),
         initialChildren: children,
       );

  static const String name = 'RoleEditingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<RoleEditingRouteArgs>(
        orElse: () => const RoleEditingRouteArgs(),
      );
      return RoleEditingView(
        key: args.key,
        specialist: args.specialist,
        preselectedRoles: args.preselectedRoles,
        onRoleUpdated: args.onRoleUpdated,
        pickOnly: args.pickOnly,
        showAppBar: args.showAppBar,
      );
    },
  );
}

class RoleEditingRouteArgs {
  const RoleEditingRouteArgs({
    this.key,
    this.specialist,
    this.preselectedRoles,
    this.onRoleUpdated,
    this.pickOnly = false,
    this.showAppBar = false,
  });

  final Key? key;

  final User? specialist;

  final List<UserRole>? preselectedRoles;

  final void Function(User)? onRoleUpdated;

  final bool pickOnly;

  final bool showAppBar;

  @override
  String toString() {
    return 'RoleEditingRouteArgs{key: $key, specialist: $specialist, preselectedRoles: $preselectedRoles, onRoleUpdated: $onRoleUpdated, pickOnly: $pickOnly, showAppBar: $showAppBar}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RoleEditingRouteArgs) return false;
    return key == other.key &&
        specialist == other.specialist &&
        const ListEquality<UserRole>().equals(
          preselectedRoles,
          other.preselectedRoles,
        ) &&
        pickOnly == other.pickOnly &&
        showAppBar == other.showAppBar;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      specialist.hashCode ^
      const ListEquality<UserRole>().hash(preselectedRoles) ^
      pickOnly.hashCode ^
      showAppBar.hashCode;
}

/// generated route for
/// [SalonPathView]
class SalonPathRoute extends PageRouteInfo<void> {
  const SalonPathRoute({List<PageRouteInfo>? children})
    : super(SalonPathRoute.name, initialChildren: children);

  static const String name = 'SalonPathRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SalonPathView();
    },
  );
}

/// generated route for
/// [SalonSettingsView]
class SalonSettingsRoute extends PageRouteInfo<SalonSettingsRouteArgs> {
  SalonSettingsRoute({
    Key? key,
    bool highlightLocation = false,
    List<PageRouteInfo>? children,
  }) : super(
         SalonSettingsRoute.name,
         args: SalonSettingsRouteArgs(
           key: key,
           highlightLocation: highlightLocation,
         ),
         initialChildren: children,
       );

  static const String name = 'SalonSettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SalonSettingsRouteArgs>(
        orElse: () => const SalonSettingsRouteArgs(),
      );
      return SalonSettingsView(
        key: args.key,
        highlightLocation: args.highlightLocation,
      );
    },
  );
}

class SalonSettingsRouteArgs {
  const SalonSettingsRouteArgs({this.key, this.highlightLocation = false});

  final Key? key;

  final bool highlightLocation;

  @override
  String toString() {
    return 'SalonSettingsRouteArgs{key: $key, highlightLocation: $highlightLocation}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SalonSettingsRouteArgs) return false;
    return key == other.key && highlightLocation == other.highlightLocation;
  }

  @override
  int get hashCode => key.hashCode ^ highlightLocation.hashCode;
}

/// generated route for
/// [ServiceEditingView]
class ServiceEditingRoute extends PageRouteInfo<ServiceEditingRouteArgs> {
  ServiceEditingRoute({
    Key? key,
    Service? service,
    dynamic Function(Service)? onServiceCreated,
    dynamic Function(Service)? onServiceUpdated,
    bool isSetupFlow = false,
    List<Service>? existingServices,
    List<PageRouteInfo>? children,
  }) : super(
         ServiceEditingRoute.name,
         args: ServiceEditingRouteArgs(
           key: key,
           service: service,
           onServiceCreated: onServiceCreated,
           onServiceUpdated: onServiceUpdated,
           isSetupFlow: isSetupFlow,
           existingServices: existingServices,
         ),
         initialChildren: children,
       );

  static const String name = 'ServiceEditingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ServiceEditingRouteArgs>(
        orElse: () => const ServiceEditingRouteArgs(),
      );
      return ServiceEditingView(
        key: args.key,
        service: args.service,
        onServiceCreated: args.onServiceCreated,
        onServiceUpdated: args.onServiceUpdated,
        isSetupFlow: args.isSetupFlow,
        existingServices: args.existingServices,
      );
    },
  );
}

class ServiceEditingRouteArgs {
  const ServiceEditingRouteArgs({
    this.key,
    this.service,
    this.onServiceCreated,
    this.onServiceUpdated,
    this.isSetupFlow = false,
    this.existingServices,
  });

  final Key? key;

  final Service? service;

  final dynamic Function(Service)? onServiceCreated;

  final dynamic Function(Service)? onServiceUpdated;

  final bool isSetupFlow;

  final List<Service>? existingServices;

  @override
  String toString() {
    return 'ServiceEditingRouteArgs{key: $key, service: $service, onServiceCreated: $onServiceCreated, onServiceUpdated: $onServiceUpdated, isSetupFlow: $isSetupFlow, existingServices: $existingServices}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ServiceEditingRouteArgs) return false;
    return key == other.key &&
        service == other.service &&
        isSetupFlow == other.isSetupFlow &&
        const ListEquality<Service>().equals(
          existingServices,
          other.existingServices,
        );
  }

  @override
  int get hashCode =>
      key.hashCode ^
      service.hashCode ^
      isSetupFlow.hashCode ^
      const ListEquality<Service>().hash(existingServices);
}

/// generated route for
/// [ServicesBulkEditingView]
class ServicesBulkEditingRoute
    extends PageRouteInfo<ServicesBulkEditingRouteArgs> {
  ServicesBulkEditingRoute({
    required String currency,
    VoidCallback? onSubmitted,
    List<Service>? initialServices,
    List<ServicesPackage>? initialPackages,
    ImportMode? importMode,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ServicesBulkEditingRoute.name,
         args: ServicesBulkEditingRouteArgs(
           currency: currency,
           onSubmitted: onSubmitted,
           initialServices: initialServices,
           initialPackages: initialPackages,
           importMode: importMode,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'ServicesBulkEditingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ServicesBulkEditingRouteArgs>();
      return ServicesBulkEditingView(
        currency: args.currency,
        onSubmitted: args.onSubmitted,
        initialServices: args.initialServices,
        initialPackages: args.initialPackages,
        importMode: args.importMode,
        key: args.key,
      );
    },
  );
}

class ServicesBulkEditingRouteArgs {
  const ServicesBulkEditingRouteArgs({
    required this.currency,
    this.onSubmitted,
    this.initialServices,
    this.initialPackages,
    this.importMode,
    this.key,
  });

  final String currency;

  final VoidCallback? onSubmitted;

  final List<Service>? initialServices;

  final List<ServicesPackage>? initialPackages;

  final ImportMode? importMode;

  final Key? key;

  @override
  String toString() {
    return 'ServicesBulkEditingRouteArgs{currency: $currency, onSubmitted: $onSubmitted, initialServices: $initialServices, initialPackages: $initialPackages, importMode: $importMode, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ServicesBulkEditingRouteArgs) return false;
    return currency == other.currency &&
        onSubmitted == other.onSubmitted &&
        const ListEquality<Service>().equals(
          initialServices,
          other.initialServices,
        ) &&
        const ListEquality<ServicesPackage>().equals(
          initialPackages,
          other.initialPackages,
        ) &&
        importMode == other.importMode &&
        key == other.key;
  }

  @override
  int get hashCode =>
      currency.hashCode ^
      onSubmitted.hashCode ^
      const ListEquality<Service>().hash(initialServices) ^
      const ListEquality<ServicesPackage>().hash(initialPackages) ^
      importMode.hashCode ^
      key.hashCode;
}

/// generated route for
/// [ServicesManagementView]
class ServicesManagementRoute
    extends PageRouteInfo<ServicesManagementRouteArgs> {
  ServicesManagementRoute({
    dynamic Function()? onServicesChanged,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ServicesManagementRoute.name,
         args: ServicesManagementRouteArgs(
           onServicesChanged: onServicesChanged,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'ServicesManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ServicesManagementRouteArgs>(
        orElse: () => const ServicesManagementRouteArgs(),
      );
      return ServicesManagementView(
        onServicesChanged: args.onServicesChanged,
        key: args.key,
      );
    },
  );
}

class ServicesManagementRouteArgs {
  const ServicesManagementRouteArgs({this.onServicesChanged, this.key});

  final dynamic Function()? onServicesChanged;

  final Key? key;

  @override
  String toString() {
    return 'ServicesManagementRouteArgs{onServicesChanged: $onServicesChanged, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ServicesManagementRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [ServicesPackageEditingView]
class ServicesPackageEditingRoute
    extends PageRouteInfo<ServicesPackageEditingRouteArgs> {
  ServicesPackageEditingRoute({
    required List<Service> availableServices,
    Key? key,
    ServicesPackage? servicesPackage,
    dynamic Function(ServicesPackage)? onPackageCreated,
    dynamic Function(ServicesPackage)? onPackageUpdated,
    List<PageRouteInfo>? children,
  }) : super(
         ServicesPackageEditingRoute.name,
         args: ServicesPackageEditingRouteArgs(
           availableServices: availableServices,
           key: key,
           servicesPackage: servicesPackage,
           onPackageCreated: onPackageCreated,
           onPackageUpdated: onPackageUpdated,
         ),
         initialChildren: children,
       );

  static const String name = 'ServicesPackageEditingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ServicesPackageEditingRouteArgs>();
      return ServicesPackageEditingView(
        availableServices: args.availableServices,
        key: args.key,
        servicesPackage: args.servicesPackage,
        onPackageCreated: args.onPackageCreated,
        onPackageUpdated: args.onPackageUpdated,
      );
    },
  );
}

class ServicesPackageEditingRouteArgs {
  const ServicesPackageEditingRouteArgs({
    required this.availableServices,
    this.key,
    this.servicesPackage,
    this.onPackageCreated,
    this.onPackageUpdated,
  });

  final List<Service> availableServices;

  final Key? key;

  final ServicesPackage? servicesPackage;

  final dynamic Function(ServicesPackage)? onPackageCreated;

  final dynamic Function(ServicesPackage)? onPackageUpdated;

  @override
  String toString() {
    return 'ServicesPackageEditingRouteArgs{availableServices: $availableServices, key: $key, servicesPackage: $servicesPackage, onPackageCreated: $onPackageCreated, onPackageUpdated: $onPackageUpdated}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ServicesPackageEditingRouteArgs) return false;
    return const ListEquality<Service>().equals(
          availableServices,
          other.availableServices,
        ) &&
        key == other.key &&
        servicesPackage == other.servicesPackage;
  }

  @override
  int get hashCode =>
      const ListEquality<Service>().hash(availableServices) ^
      key.hashCode ^
      servicesPackage.hashCode;
}

/// generated route for
/// [SetupSalonView]
class SetupSalonRoute extends PageRouteInfo<SetupSalonRouteArgs> {
  SetupSalonRoute({
    dynamic Function(bool, bool, bool)? onSetupCompleted,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         SetupSalonRoute.name,
         args: SetupSalonRouteArgs(
           onSetupCompleted: onSetupCompleted,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'SetupSalonRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SetupSalonRouteArgs>(
        orElse: () => const SetupSalonRouteArgs(),
      );
      return SetupSalonView(
        onSetupCompleted: args.onSetupCompleted,
        key: args.key,
      );
    },
  );
}

class SetupSalonRouteArgs {
  const SetupSalonRouteArgs({this.onSetupCompleted, this.key});

  final dynamic Function(bool, bool, bool)? onSetupCompleted;

  final Key? key;

  @override
  String toString() {
    return 'SetupSalonRouteArgs{onSetupCompleted: $onSetupCompleted, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SetupSalonRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [ShareekWhatsChatView]
class ShareekWhatsChatRoute extends PageRouteInfo<ShareekWhatsChatRouteArgs> {
  ShareekWhatsChatRoute({
    required String chatId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ShareekWhatsChatRoute.name,
         args: ShareekWhatsChatRouteArgs(chatId: chatId, key: key),
         rawPathParams: {'chatId': chatId},
         initialChildren: children,
       );

  static const String name = 'ShareekWhatsChatRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ShareekWhatsChatRouteArgs>(
        orElse: () =>
            ShareekWhatsChatRouteArgs(chatId: pathParams.getString('chatId')),
      );
      return ShareekWhatsChatView(chatId: args.chatId, key: args.key);
    },
  );
}

class ShareekWhatsChatRouteArgs {
  const ShareekWhatsChatRouteArgs({required this.chatId, this.key});

  final String chatId;

  final Key? key;

  @override
  String toString() {
    return 'ShareekWhatsChatRouteArgs{chatId: $chatId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ShareekWhatsChatRouteArgs) return false;
    return chatId == other.chatId && key == other.key;
  }

  @override
  int get hashCode => chatId.hashCode ^ key.hashCode;
}

/// generated route for
/// [ShareekWhatsConfigView]
class ShareekWhatsConfigRoute extends PageRouteInfo<void> {
  const ShareekWhatsConfigRoute({List<PageRouteInfo>? children})
    : super(ShareekWhatsConfigRoute.name, initialChildren: children);

  static const String name = 'ShareekWhatsConfigRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ShareekWhatsConfigView();
    },
  );
}

/// generated route for
/// [ShareekWhatsView]
class ShareekWhatsRoute extends PageRouteInfo<void> {
  const ShareekWhatsRoute({List<PageRouteInfo>? children})
    : super(ShareekWhatsRoute.name, initialChildren: children);

  static const String name = 'ShareekWhatsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ShareekWhatsView();
    },
  );
}

/// generated route for
/// [SpecialistDetailsView]
class SpecialistDetailsRoute extends PageRouteInfo<SpecialistDetailsRouteArgs> {
  SpecialistDetailsRoute({
    required User specialist,
    List<Contract>? userContracts,
    List<Incentive>? userIncentives,
    dynamic Function(User)? onSpecialistUpdated,
    dynamic Function(Contract)? onContractAdded,
    dynamic Function(Incentive)? onIncentiveAdded,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         SpecialistDetailsRoute.name,
         args: SpecialistDetailsRouteArgs(
           specialist: specialist,
           userContracts: userContracts,
           userIncentives: userIncentives,
           onSpecialistUpdated: onSpecialistUpdated,
           onContractAdded: onContractAdded,
           onIncentiveAdded: onIncentiveAdded,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'SpecialistDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SpecialistDetailsRouteArgs>();
      return SpecialistDetailsView(
        specialist: args.specialist,
        userContracts: args.userContracts,
        userIncentives: args.userIncentives,
        onSpecialistUpdated: args.onSpecialistUpdated,
        onContractAdded: args.onContractAdded,
        onIncentiveAdded: args.onIncentiveAdded,
        key: args.key,
      );
    },
  );
}

class SpecialistDetailsRouteArgs {
  const SpecialistDetailsRouteArgs({
    required this.specialist,
    this.userContracts,
    this.userIncentives,
    this.onSpecialistUpdated,
    this.onContractAdded,
    this.onIncentiveAdded,
    this.key,
  });

  final User specialist;

  final List<Contract>? userContracts;

  final List<Incentive>? userIncentives;

  final dynamic Function(User)? onSpecialistUpdated;

  final dynamic Function(Contract)? onContractAdded;

  final dynamic Function(Incentive)? onIncentiveAdded;

  final Key? key;

  @override
  String toString() {
    return 'SpecialistDetailsRouteArgs{specialist: $specialist, userContracts: $userContracts, userIncentives: $userIncentives, onSpecialistUpdated: $onSpecialistUpdated, onContractAdded: $onContractAdded, onIncentiveAdded: $onIncentiveAdded, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SpecialistDetailsRouteArgs) return false;
    return specialist == other.specialist &&
        const ListEquality<Contract>().equals(
          userContracts,
          other.userContracts,
        ) &&
        const ListEquality<Incentive>().equals(
          userIncentives,
          other.userIncentives,
        ) &&
        key == other.key;
  }

  @override
  int get hashCode =>
      specialist.hashCode ^
      const ListEquality<Contract>().hash(userContracts) ^
      const ListEquality<Incentive>().hash(userIncentives) ^
      key.hashCode;
}

/// generated route for
/// [SpecialistEditingView]
class SpecialistEditingRoute extends PageRouteInfo<SpecialistEditingRouteArgs> {
  SpecialistEditingRoute({
    User? specialist,
    Key? key,
    void Function(User)? onSpecialistAdded,
    void Function(User)? onSpecialistUpdated,
    bool isSetupFlow = false,
    List<PageRouteInfo>? children,
  }) : super(
         SpecialistEditingRoute.name,
         args: SpecialistEditingRouteArgs(
           specialist: specialist,
           key: key,
           onSpecialistAdded: onSpecialistAdded,
           onSpecialistUpdated: onSpecialistUpdated,
           isSetupFlow: isSetupFlow,
         ),
         initialChildren: children,
       );

  static const String name = 'SpecialistEditingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SpecialistEditingRouteArgs>(
        orElse: () => const SpecialistEditingRouteArgs(),
      );
      return SpecialistEditingView(
        specialist: args.specialist,
        key: args.key,
        onSpecialistAdded: args.onSpecialistAdded,
        onSpecialistUpdated: args.onSpecialistUpdated,
        isSetupFlow: args.isSetupFlow,
      );
    },
  );
}

class SpecialistEditingRouteArgs {
  const SpecialistEditingRouteArgs({
    this.specialist,
    this.key,
    this.onSpecialistAdded,
    this.onSpecialistUpdated,
    this.isSetupFlow = false,
  });

  final User? specialist;

  final Key? key;

  final void Function(User)? onSpecialistAdded;

  final void Function(User)? onSpecialistUpdated;

  final bool isSetupFlow;

  @override
  String toString() {
    return 'SpecialistEditingRouteArgs{specialist: $specialist, key: $key, onSpecialistAdded: $onSpecialistAdded, onSpecialistUpdated: $onSpecialistUpdated, isSetupFlow: $isSetupFlow}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SpecialistEditingRouteArgs) return false;
    return specialist == other.specialist &&
        key == other.key &&
        isSetupFlow == other.isSetupFlow;
  }

  @override
  int get hashCode => specialist.hashCode ^ key.hashCode ^ isSetupFlow.hashCode;
}

/// generated route for
/// [SpecialistsManagementView]
class SpecialistsManagementRoute
    extends PageRouteInfo<SpecialistsManagementRouteArgs> {
  SpecialistsManagementRoute({
    Key? key,
    bool isSetup = false,
    bool isSubModule = false,
    dynamic Function()? onSpecialistAdded,
    bool hideBottomAction = false,
    List<PageRouteInfo>? children,
  }) : super(
         SpecialistsManagementRoute.name,
         args: SpecialistsManagementRouteArgs(
           key: key,
           isSetup: isSetup,
           isSubModule: isSubModule,
           onSpecialistAdded: onSpecialistAdded,
           hideBottomAction: hideBottomAction,
         ),
         initialChildren: children,
       );

  static const String name = 'SpecialistsManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SpecialistsManagementRouteArgs>(
        orElse: () => const SpecialistsManagementRouteArgs(),
      );
      return SpecialistsManagementView(
        key: args.key,
        isSetup: args.isSetup,
        isSubModule: args.isSubModule,
        onSpecialistAdded: args.onSpecialistAdded,
        hideBottomAction: args.hideBottomAction,
      );
    },
  );
}

class SpecialistsManagementRouteArgs {
  const SpecialistsManagementRouteArgs({
    this.key,
    this.isSetup = false,
    this.isSubModule = false,
    this.onSpecialistAdded,
    this.hideBottomAction = false,
  });

  final Key? key;

  final bool isSetup;

  final bool isSubModule;

  final dynamic Function()? onSpecialistAdded;

  final bool hideBottomAction;

  @override
  String toString() {
    return 'SpecialistsManagementRouteArgs{key: $key, isSetup: $isSetup, isSubModule: $isSubModule, onSpecialistAdded: $onSpecialistAdded, hideBottomAction: $hideBottomAction}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SpecialistsManagementRouteArgs) return false;
    return key == other.key &&
        isSetup == other.isSetup &&
        isSubModule == other.isSubModule &&
        hideBottomAction == other.hideBottomAction;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      isSetup.hashCode ^
      isSubModule.hashCode ^
      hideBottomAction.hashCode;
}

/// generated route for
/// [StoreView]
class StoreRoute extends PageRouteInfo<void> {
  const StoreRoute({List<PageRouteInfo>? children})
    : super(StoreRoute.name, initialChildren: children);

  static const String name = 'StoreRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StoreView();
    },
  );
}

/// generated route for
/// [SubscriptionCheckoutView]
class SubscriptionCheckoutRoute
    extends PageRouteInfo<SubscriptionCheckoutRouteArgs> {
  SubscriptionCheckoutRoute({
    required String planId,
    SubscriptionPlan? plan,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         SubscriptionCheckoutRoute.name,
         args: SubscriptionCheckoutRouteArgs(
           planId: planId,
           plan: plan,
           key: key,
         ),
         rawPathParams: {'planId': planId},
         initialChildren: children,
       );

  static const String name = 'SubscriptionCheckoutRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<SubscriptionCheckoutRouteArgs>(
        orElse: () => SubscriptionCheckoutRouteArgs(
          planId: pathParams.getString('planId'),
        ),
      );
      return SubscriptionCheckoutView(
        planId: args.planId,
        plan: args.plan,
        key: args.key,
      );
    },
  );
}

class SubscriptionCheckoutRouteArgs {
  const SubscriptionCheckoutRouteArgs({
    required this.planId,
    this.plan,
    this.key,
  });

  final String planId;

  final SubscriptionPlan? plan;

  final Key? key;

  @override
  String toString() {
    return 'SubscriptionCheckoutRouteArgs{planId: $planId, plan: $plan, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SubscriptionCheckoutRouteArgs) return false;
    return planId == other.planId && plan == other.plan && key == other.key;
  }

  @override
  int get hashCode => planId.hashCode ^ plan.hashCode ^ key.hashCode;
}

/// generated route for
/// [SubscriptionsView]
class SubscriptionsRoute extends PageRouteInfo<void> {
  const SubscriptionsRoute({List<PageRouteInfo>? children})
    : super(SubscriptionsRoute.name, initialChildren: children);

  static const String name = 'SubscriptionsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SubscriptionsView();
    },
  );
}

/// generated route for
/// [SuspendedView]
class SuspendedRoute extends PageRouteInfo<void> {
  const SuspendedRoute({List<PageRouteInfo>? children})
    : super(SuspendedRoute.name, initialChildren: children);

  static const String name = 'SuspendedRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SuspendedView();
    },
  );
}

/// generated route for
/// [SwitchAccountView]
class SwitchAccountRoute extends PageRouteInfo<void> {
  const SwitchAccountRoute({List<PageRouteInfo>? children})
    : super(SwitchAccountRoute.name, initialChildren: children);

  static const String name = 'SwitchAccountRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SwitchAccountView();
    },
  );
}

/// generated route for
/// [TermsAndConditionsView]
class TermsAndConditionsRoute extends PageRouteInfo<void> {
  const TermsAndConditionsRoute({List<PageRouteInfo>? children})
    : super(TermsAndConditionsRoute.name, initialChildren: children);

  static const String name = 'TermsAndConditionsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TermsAndConditionsView();
    },
  );
}

/// generated route for
/// [UpdatePhoneNumberView]
class UpdatePhoneNumberRoute extends PageRouteInfo<UpdatePhoneNumberRouteArgs> {
  UpdatePhoneNumberRoute({
    void Function(User)? onPhoneNumberUpdated,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         UpdatePhoneNumberRoute.name,
         args: UpdatePhoneNumberRouteArgs(
           onPhoneNumberUpdated: onPhoneNumberUpdated,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'UpdatePhoneNumberRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<UpdatePhoneNumberRouteArgs>(
        orElse: () => const UpdatePhoneNumberRouteArgs(),
      );
      return UpdatePhoneNumberView(
        onPhoneNumberUpdated: args.onPhoneNumberUpdated,
        key: args.key,
      );
    },
  );
}

class UpdatePhoneNumberRouteArgs {
  const UpdatePhoneNumberRouteArgs({this.onPhoneNumberUpdated, this.key});

  final void Function(User)? onPhoneNumberUpdated;

  final Key? key;

  @override
  String toString() {
    return 'UpdatePhoneNumberRouteArgs{onPhoneNumberUpdated: $onPhoneNumberUpdated, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! UpdatePhoneNumberRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [UsersToOrganizationJoinRequestsView]
class UsersToOrganizationJoinRequestsRoute extends PageRouteInfo<void> {
  const UsersToOrganizationJoinRequestsRoute({List<PageRouteInfo>? children})
    : super(
        UsersToOrganizationJoinRequestsRoute.name,
        initialChildren: children,
      );

  static const String name = 'UsersToOrganizationJoinRequestsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const UsersToOrganizationJoinRequestsView();
    },
  );
}

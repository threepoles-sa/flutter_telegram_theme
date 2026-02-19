import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/branches/widgets/organization_card.dart';
import 'package:salon_template/modules/join_salon/cubit/join_salon_cubit.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

@RoutePage()
class JoinSalonView extends StatefulWidget {
  /// The public salon code received as a deep-link query parameter.
  final String? salonCode;

  const JoinSalonView({super.key, @QueryParam('salon_code') this.salonCode});

  @override
  State<JoinSalonView> createState() => _JoinSalonViewState();
}

class _JoinSalonViewState extends State<JoinSalonView> {
  late final JoinSalonCubit _cubit;

  @override
  void initState() {
    super.initState();
    final AppServices appServices = GetIt.I<AppServices>();
    _cubit = JoinSalonCubit(
      SalonRepository(
        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
        salonId: appServices.salon?.id ?? '',
        userId: appServices.user?.id ?? '',
      ),
    );
    if (widget.salonCode?.isNotEmpty == true) {
      _cubit.loadInvitation(salonCode: widget.salonCode!);
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<JoinSalonCubit>.value(
    value: _cubit,
    child: BlocConsumer<JoinSalonCubit, JoinSalonState>(
      listenWhen: (JoinSalonState prev, JoinSalonState curr) =>
          curr.sendStatus != prev.sendStatus,
      listener: (BuildContext ctx, JoinSalonState state) {
        if (state.sendStatus == RequestStatus.success) {
          ctx.showSuccessSnackBar(
            message: LocaleKeys.join_request_sent_success.tr(),
          );
          ctx.router.maybePop();
        } else if (state.sendStatus == RequestStatus.failure &&
            state.sendErrorMessage != null) {
          ctx.showErrorSnackBar(message: state.sendErrorMessage!);
        }
      },
      builder: (BuildContext ctx, JoinSalonState state) => _JoinSalonScaffold(
        salonCode: widget.salonCode,
        state: state,
        cubit: _cubit,
      ),
    ),
  );
}

class _JoinSalonScaffold extends StatelessWidget {
  final String? salonCode;
  final JoinSalonState state;
  final JoinSalonCubit cubit;

  const _JoinSalonScaffold({
    required this.salonCode,
    required this.state,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.join_salon.tr())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _buildContent(context, textTheme),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, TextTheme textTheme) {

    // Error loading invitation
    if (state.status == RequestStatus.failure) {
      return Center(
        child: Column(
          spacing: 20,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Lottie.asset(
              AppStrings.errorLottie,
              width: 150,
              height: 150,
            ),
            
            Text(
              state.errorMessage ?? LocaleKeys.error_happened.tr(),
              style: textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            
            // Retry button (only if salon code is available, otherwise user has no way to fix the error)
            OutlinedButton(
              onPressed: salonCode != null
                  ? () => cubit.loadInvitation(salonCode: salonCode!)
                  : null,
              child: Text(LocaleKeys.retry.tr()),
            ),
          ],
        ),
      );
    }

    // Loaded — show card + prompt + button
    final Organization? organization = _buildOrganization();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Prompt text
        Text(
          LocaleKeys.join_salon_prompt.tr(),
          style: textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        kGap20,

        // Organisation preview card
        organization == null || state.status == RequestStatus.loading
            ? OrganizationCard(
                organization: DummyData.organizations.first,
                isLoading: true,
                isExpanded: false,
                onSelect: () {},
              )
            : OrganizationCard(
                organization: organization,
                isExpanded: true,
                onSelect: () {},
              ),

        const Spacer(),

        // Send join-request button
        ElevatedButton(
          onPressed:
              state.sendStatus == RequestStatus.loading || salonCode == null
              ? null
              : () => cubit.sendJoinRequest(salonCode: salonCode!),
          child: state.sendStatus == RequestStatus.loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(LocaleKeys.join_request.tr()),
        ),
        kGap10,
      ],
    );
  }

  Organization? _buildOrganization() {
    final Salon? salon = state.invitation?.salon;
    if (salon == null) return null;

    return Organization(id: salon.id, name: salon.name, salons: <Salon>[salon]);
  }
}

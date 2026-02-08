import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/organization_invites/cubit/organization_invites_cubit.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

@RoutePage()
class OrganizationInvitesView extends StatefulWidget {
  const OrganizationInvitesView({super.key});

  @override
  State<OrganizationInvitesView> createState() =>
      _OrganizationInvitesViewState();
}

class _OrganizationInvitesViewState extends State<OrganizationInvitesView> {
  @override
  Widget build(BuildContext context) {
    final AppServices appServices = GetIt.I.get<AppServices>();
    final String userId = appServices.user?.id ?? '';
    final String salonId = appServices.salon?.id ?? '';

    return BlocProvider<OrganizationInvitesCubit>(
      create: (BuildContext context) => OrganizationInvitesCubit(
        SalonRepository(
          apiBaseHelper: GetIt.I<ApiBaseHelper>(),
          salonId: salonId,
          userId: userId,
        ),
      )..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Organization Invites')),
        body: BlocConsumer<OrganizationInvitesCubit, OrganizationInvitesState>(
          listener: (context, state) {
            if (state.manageStatus == RequestStatus.success) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Action completed')));
            } else if (state.manageStatus == RequestStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.manageError ?? 'Failed')),
              );
            }
          },
          builder: (context, state) {
            if (state.status == RequestStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == RequestStatus.failure) {
              return Center(child: Text(state.errorMessage ?? 'Error'));
            }

            final List<InvitationRequest> invites = state.invites;

            if (invites.isEmpty) {
              return Center(child: Text(LocaleKeys.there_is_no_data.tr()));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: invites.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final InvitationRequest inv = invites[index];
                final String id = inv.id?.toString() ?? '';
                final String title =
                    inv.user?.name ??
                    inv.user?.email ??
                    inv.salon?.name ??
                    LocaleKeys.salon_invitation_request.tr();
                final String status = inv.status.name;

                return ListTile(
                  title: Text(title),
                  subtitle: Text(
                    'ID: $id${status.isNotEmpty ? ' • $status' : ''}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () =>
                            context.read<OrganizationInvitesCubit>().manage(
                              invitationId: id,
                              action: InvitationRequestResponse.accept,
                            ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () =>
                            context.read<OrganizationInvitesCubit>().manage(
                              invitationId: id,
                              action: InvitationRequestResponse.reject,
                            ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/client_management/cubit/client_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/request_status.dart';

class ClientManagementView extends StatefulWidget {
  final String? selectedClientId;

  const ClientManagementView({this.selectedClientId, super.key});

  @override
  State<ClientManagementView> createState() => _ClientManagementViewState();
}

class _ClientManagementViewState extends State<ClientManagementView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.trim());
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientManagementCubit>().loadClients();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ClientManagementCubit, ClientManagementState>(
        builder: (BuildContext context, ClientManagementState state) {
          final RequestStatus status = state.requestStatus;
          final List<Client> allClients = state.clients;

          final List<Client> visibleClients = _searchQuery.isEmpty
              ? allClients
              : allClients.where((Client client) {
                  final String name = (client.name ?? '').toLowerCase();
                  final String phone =
                      '${client.dialCode ?? ''}${client.phoneNumber ?? ''}'
                          .toLowerCase();
                  final String query = _searchQuery.toLowerCase();
                  return name.contains(query) || phone.contains(query);
                }).toList();

          if (status == RequestStatus.loading && allClients.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (status == RequestStatus.failure && allClients.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(LocaleKeys.error_happened.tr()),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () =>
                        context.read<ClientManagementCubit>().loadClients(),
                    child: Text(LocaleKeys.retry.tr()),
                  ),
                ],
              ),
            );
          }

          if (visibleClients.isEmpty) {
            return Center(child: Text(LocaleKeys.there_is_no_data.tr()));
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: visibleClients.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (BuildContext context, int index) {
              final Client client = visibleClients[index];
              final String name = (client.name ?? '').trim();
              final String phone =
                  '${client.dialCode ?? ''} ${client.phoneNumber ?? ''}'.trim();
              final String title = name.isNotEmpty
                  ? name
                  : (phone.isNotEmpty ? phone : LocaleKeys.clients.tr());
              final String subtitle = name.isNotEmpty && phone.isNotEmpty
                  ? phone
                  : '';

              final String initials = name.isNotEmpty
                  ? name
                        .split(RegExp(r'\s+'))
                        .where((String part) => part.isNotEmpty)
                        .take(2)
                        .map((String part) => part.characters.first)
                        .join()
                        .toUpperCase()
                  : (phone.isNotEmpty ? phone.characters.first : '?');

              final bool isSelected = client.id == widget.selectedClientId;

              return ListTile(
                selected: isSelected,
                leading: CircleAvatar(child: Text(initials)),
                title: Text(title),
                subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
                trailing: const Icon(Icons.chevron_right),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Theme.of(context).cardColor),
                ),
                onTap: () {
                  if (client.id != null) {
                    context.router.push(ClientDetailsRoute(id: client.id!));
                  }
                },
              );
            },
          );
        },
      );
}

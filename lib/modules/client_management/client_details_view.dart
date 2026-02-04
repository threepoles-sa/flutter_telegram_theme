import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:collection/collection.dart';
import 'package:salon_template/modules/client_management/cubit/client_management_cubit.dart';
import 'package:sharik_app_core/data/models/client.dart';

@RoutePage()
class ClientDetailsView extends StatelessWidget {
  final String id;
  const ClientDetailsView({required this.id, super.key});

  @override
  Widget build(BuildContext context) {
    final ClientManagementCubit cubit = context.read<ClientManagementCubit>();
    final Client? client = cubit.state.clients.data.firstWhereOrNull(
      (c) => c.id == id,
    );

    if (client == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Client')),
        body: const Center(child: Text('Client not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(client.name ?? 'Client')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Name: ${client.name ?? '-'}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Phone: ${client.phoneNumber ?? '-'}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

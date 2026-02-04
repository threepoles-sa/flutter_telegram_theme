import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

part 'client_management_state.dart';

class ClientManagementCubit extends Cubit<ClientManagementState> {
  final ReservationRepository _reservationRepository;

  ClientManagementCubit(this._reservationRepository)
    : super(const ClientManagementState());

  Future<bool> loadClients({String? name, String? phoneNumber}) async {
    if (!isClosed) {
      // Clear existing clients while loading so the UI shows skeletons
      emit(state.copyWith(requestStatus: RequestStatus.loading));
    }

    final String? normalizedName = name?.trim().isEmpty ?? true
        ? state.nameQuery
        : name?.trim();
    final String? normalizedPhone = phoneNumber?.trim().isEmpty ?? true
        ? state.phoneQuery
        : phoneNumber?.trim();

    final Either<ApiException, QueryList<Client>> result =
        await _reservationRepository.getClients(
          name: normalizedName,
          phoneNumber: normalizedPhone,
        );

    return result.fold(
      (ApiException error) {
        logger.e('Get clients error: $error');
        if (!isClosed) {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
        }
        return false;
      },
      (QueryList<Client> clients) {
        if (!isClosed) {
          emit(
            state.copyWith(
              clients: clients,
              requestStatus: RequestStatus.success,
              nameQuery: normalizedName,
              phoneQuery: normalizedPhone,
            ),
          );
        }
        return true;
      },
    );
  }

  /// Perform a search using [name] and emit a separate searchRequestStatus
  /// so UI can show a loading indicator for search only.
  Future<bool> searchClients({String? name, String? phoneNumber}) async {
    if (!isClosed) {
      emit(state.copyWith(searchRequestStatus: RequestStatus.loading));
    }

    final String? normalizedName = name?.trim().isEmpty ?? true
        ? null
        : name?.trim();
    final String? normalizedPhone = phoneNumber?.trim().isEmpty ?? true
        ? null
        : phoneNumber?.trim();

    final Either<ApiException, QueryList<Client>> result =
        await _reservationRepository.getClients(
          name: normalizedName,
          phoneNumber: normalizedPhone,
        );

    return result.fold(
      (ApiException error) {
        logger.e('Search clients error: $error');
        if (!isClosed) {
          emit(state.copyWith(searchRequestStatus: RequestStatus.failure));
        }
        return false;
      },
      (QueryList<Client> clients) {
        if (!isClosed) {
          emit(
            state.copyWith(
              clients: clients,
              requestStatus: RequestStatus.success,
              searchRequestStatus: RequestStatus.success,
              nameQuery: normalizedName,
              phoneQuery: normalizedPhone,
              clearNameQuery: name == null,
              clearPhoneQuery: phoneNumber == null,
            ),
          );
        }
        return true;
      },
    );
  }

  /// Update the current name query in state without performing a load.
  /// Use this to reflect UI changes immediately (e.g., show clear button).
  void setQuery(String? name, String? phoneNumber) {
    final String? normalizedName = name?.trim().isEmpty ?? true
        ? null
        : name?.trim();
    final String? normalizedPhone = phoneNumber?.trim().isEmpty ?? true
        ? null
        : phoneNumber?.trim();
    if (!isClosed) {
      emit(state.copyWith(nameQuery: normalizedName, phoneQuery: normalizedPhone, 
        clearNameQuery: name == null,
        clearPhoneQuery: phoneNumber == null
      ));
    }
  }

  Future<bool> loadMoreClients() async {
    if (state.clients.isLastPage) {
      return false;
    }

    final Either<ApiException, QueryList<Client>> result =
        await _reservationRepository.getClients(
          name: state.nameQuery,
          phoneNumber: state.phoneQuery,
          oldQueryList: state.clients,
        );

    return result.fold(
      (ApiException error) {
        logger.e('Load more clients error: $error');
        return false;
      },
      (QueryList<Client> clients) {
        if (!isClosed) {
          emit(state.copyWith(clients: clients));
        }
        return true;
      },
    );
  }
}

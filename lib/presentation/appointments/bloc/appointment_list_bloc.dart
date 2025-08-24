import 'package:aksoft_app/domain/repositories/i_appointment_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:aksoft_app/core/net/paged.dart';
import 'package:aksoft_app/domain/entities/appointment.dart';

part 'appointment_list_bloc.freezed.dart';

@freezed
class AppointmentListEvent with _$AppointmentListEvent {
  const factory AppointmentListEvent.started() = _Started;
  const factory AppointmentListEvent.loadMore() = _LoadMore;
  const factory AppointmentListEvent.refresh() = _Refresh;
  const factory AppointmentListEvent.queryChanged(String query) = _QueryChanged;
  const factory AppointmentListEvent.statusChanged(AppointmentStatus? status) =
      _StatusChanged;
}

@freezed
class AppointmentListState with _$AppointmentListState {
  const factory AppointmentListState({
    @Default(false) bool loading,
    @Default(false) bool refreshing,
    String? error,
    @Default([]) List<Appointment> items,
    @Default(1) int page,
    @Default(true) bool canLoadMore,
    @Default('') String query,
    AppointmentStatus? status,
  }) = _AppointmentListState;
}

class AppointmentListBloc
    extends Bloc<AppointmentListEvent, AppointmentListState> {
  final IAppointmentRepository repo;
  AppointmentListBloc(this.repo) : super(const AppointmentListState()) {
    on<_Started>((e, emit) => _load(emit, reset: true));
    on<_Refresh>((e, emit) async {
      emit(state.copyWith(refreshing: true));
      await _load(emit, reset: true);
      emit(state.copyWith(refreshing: false));
    });
    on<_LoadMore>((e, emit) => _load(emit));
    on<_QueryChanged>((e, emit) async {
      emit(state.copyWith(query: e.query));
      await _load(emit, reset: true);
    });
    on<_StatusChanged>((e, emit) async {
      emit(state.copyWith(status: e.status));
      await _load(emit, reset: true);
    });
  }

  Future<void> _load(
    Emitter<AppointmentListState> emit, {
    bool reset = false,
  }) async {
    if (state.loading) return;
    final nextPage = reset ? 1 : state.page + 1;
    emit(state.copyWith(loading: true, error: null));
    try {
      final Paged<Appointment> res = await repo.fetchAppointments(
        page: nextPage,
        limit: 10,
        query: state.query.isEmpty ? null : state.query,
        status: state.status,
      );
      emit(
        state.copyWith(
          loading: false,
          page: nextPage,
          canLoadMore: res.hasMore,
          items: reset ? res.items : [...state.items, ...res.items],
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}

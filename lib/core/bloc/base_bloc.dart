import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

enum BlocStatus {
  initial,
  loading,
  loaded,
  empty,
  loadingMore,
  updated,
  noInternet,
  failure,
}

abstract class BaseBloc<Event> extends Bloc<Event, BlocStatus> {
  BaseBloc() : super(BlocStatus.initial);

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  void setLoading(Emitter<BlocStatus> emit) =>
      _changeState(emit, BlocStatus.loading);

  void setLoaded(Emitter<BlocStatus> emit) =>
      _changeState(emit, BlocStatus.loaded);

  void setEmpty(Emitter<BlocStatus> emit) =>
      _changeState(emit, BlocStatus.empty);

  void setLoadedOrEmpty(Emitter<BlocStatus> emit, {required bool isEmpty}) =>
      isEmpty ? setEmpty(emit) : setLoaded(emit);

  void setLoadingMore(Emitter<BlocStatus> emit) =>
      _changeState(emit, BlocStatus.loadingMore);

  void setUpdated(Emitter<BlocStatus> emit) =>
      _changeState(emit, BlocStatus.updated);

  void setNoInternet(Emitter<BlocStatus> emit, String message) =>
      _changeState(emit, BlocStatus.noInternet, errorMessage: message);

  void setFailure(Emitter<BlocStatus> emit, String message) =>
      _changeState(emit, BlocStatus.failure, errorMessage: message);

  EventTransformer<E> debounceRestartable<E>(Duration duration) =>
      (events, mapper) => events.debounceTime(duration).switchMap(mapper);

  EventTransformer<E> throttleDroppable<E>(Duration duration) =>
      (events, mapper) => events.throttleTime(duration).exhaustMap(mapper);

  void _changeState(
    Emitter<BlocStatus> emit,
    BlocStatus next, {
    String? errorMessage,
  }) {
    _errorMessage = errorMessage;
    emit(next);
  }
}

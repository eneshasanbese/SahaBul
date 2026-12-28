import 'errors/app_error.dart';

/// Veri gösteren ekranın dört durumu (FR-64).
sealed class ViewState<T> {
  const ViewState();
}

class LoadingState<T> extends ViewState<T> {
  const LoadingState();
}

class ErrorState<T> extends ViewState<T> {
  const ErrorState(this.error);

  final AppError error;
}

class EmptyState<T> extends ViewState<T> {
  const EmptyState();
}

class DataState<T> extends ViewState<T> {
  const DataState(this.data);

  final T data;
}

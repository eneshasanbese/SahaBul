import 'package:flutter/widgets.dart';

import '../../core/errors/app_error.dart';
import '../../core/load_provider.dart';
import '../../core/view_state.dart';
import '../layout/content_width.dart';
import 'error_view.dart';

/// Veri gösteren ekranın dört durumunu çizer (FR-64).
class StateBuilder<T> extends StatelessWidget {
  const StateBuilder(
    this.provider,
    this.skeleton,
    this.empty,
    this.builder, {
    super.key,
    this.error,
  });

  final LoadProvider<T> provider;
  final Widget skeleton;
  final Widget empty;
  final Widget Function(BuildContext context, T data) builder;

  /// Kendi görünümü olan hatada o görünümü, diğerlerinde `null` döndürür.
  final Widget? Function(AppError error)? error;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: provider,
    builder: (context, _) => switch (provider.state) {
      LoadingState() => Semantics(
        label: 'Yükleniyor',
        // Kısa ekranda iskelet taşmaz, altı kesilir.
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: ContentWidth(child: skeleton),
        ),
      ),
      ErrorState(error: final failure) => error?.call(failure) ?? ErrorView(failure, provider.load),
      EmptyState() => empty,
      DataState(:final data) => builder(context, data),
    },
  );
}

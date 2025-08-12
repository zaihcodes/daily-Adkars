// lib/features/adkar/presentation/bloc/analytics_event.dart
part of 'analytics_bloc.dart';

sealed class AnalyticsEvent extends Equatable {
  const AnalyticsEvent();
  @override
  List<Object?> get props => [];
}

class LoadAnalytics extends AnalyticsEvent {
  final AnalyticsRange range;
  const LoadAnalytics(this.range);
  @override
  List<Object?> get props => [range];
}

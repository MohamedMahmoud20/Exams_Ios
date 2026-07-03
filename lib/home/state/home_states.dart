import '../models/recent_result.dart';

abstract class HomeState {}

class HomeInitialState extends HomeState {}

class HomeLoadingState extends HomeState {}

class HomeLoadedState extends HomeState {
  final String userName;
  final int testsCompleted;
  final int totalTests;
  final bool discUnlocked;
  final bool hollandUnlocked;
  final bool herrmannUnlocked;
  final bool discCompleted;
  final bool hollandCompleted;
  final bool herrmannCompleted;
  final List<RecentResult> recentResults;
  final String scenario;

  HomeLoadedState({
    required this.userName,
    this.testsCompleted = 0,
    this.totalTests = 3,
    this.discUnlocked = true,
    this.hollandUnlocked = false,
    this.herrmannUnlocked = false,
    this.discCompleted = false,
    this.hollandCompleted = false,
    this.herrmannCompleted = false,
    this.recentResults = const [],
    this.scenario = 'new',
  });

  bool get allComplete => testsCompleted >= totalTests;
}

class HomeTabChangedState extends HomeState {
  final int index;
  HomeTabChangedState(this.index);
}

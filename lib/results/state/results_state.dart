import '../models/my_result_list_item.dart';

abstract class ResultsState {}

class ResultsInitialState extends ResultsState {}

class ResultsLoadingState extends ResultsState {}

class ResultsLoadedState extends ResultsState {
  final List<MyResultListItem> results;

  ResultsLoadedState({required this.results});
}

class ResultsErrorState extends ResultsState {
  final String message;

  ResultsErrorState(this.message);
}

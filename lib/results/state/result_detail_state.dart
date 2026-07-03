import '../models/my_result_detail.dart';

abstract class ResultDetailState {}

class ResultDetailInitialState extends ResultDetailState {}

class ResultDetailLoadingState extends ResultDetailState {}

class ResultDetailLoadedState extends ResultDetailState {
  final MyResultDetail detail;

  ResultDetailLoadedState({required this.detail});
}

class ResultDetailErrorState extends ResultDetailState {
  final String message;

  ResultDetailErrorState(this.message);
}

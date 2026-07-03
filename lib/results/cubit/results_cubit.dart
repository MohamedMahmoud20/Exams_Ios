import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/api_service/results_api_service.dart';
import '../../services/helper/error_handler.dart';
import '../../services/helper/shared_preferences.dart';
import '../models/my_result_list_item.dart';
import '../state/results_state.dart';

class ResultsCubit extends Cubit<ResultsState> {
  ResultsCubit() : super(ResultsInitialState());

  final _api = ResultsApiService();

  /// Fetches results from API: GET /my-results (see [ResultsApiService.getMyResults]).
  Future<void> load() async {
    emit(ResultsLoadingState());
    try {
      final token = await SharedPreference.getToken();
      if (token == null || token.isEmpty) {
        emit(ResultsLoadedState(results: []));
        return;
      }
      final list = await _api.getMyResults(token: token);
      emit(ResultsLoadedState(results: list));
    } catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      if (!isClosed) {
        emit(ResultsErrorState(ErrorHandler.handleError(e)));
      }
    }
  }
}

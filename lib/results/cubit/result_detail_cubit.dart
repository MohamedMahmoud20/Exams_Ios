import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/api_service/results_api_service.dart';
import '../../services/helper/error_handler.dart';
import '../../services/helper/shared_preferences.dart';
import '../models/my_result_detail.dart';
import '../state/result_detail_state.dart';

class ResultDetailCubit extends Cubit<ResultDetailState> {
  ResultDetailCubit() : super(ResultDetailInitialState());

  final _api = ResultsApiService();

  Future<void> load(String resultId) async {
    emit(ResultDetailLoadingState());
    try {
      final token = await SharedPreference.getToken();
      if (token == null || token.isEmpty) {
        emit(ResultDetailErrorState('result_notAuthenticated'));
        return;
      }
      final detail = await _api.getMyResultDetail(resultId: resultId, token: token);
      emit(ResultDetailLoadedState(detail: detail));
    } catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(ResultDetailErrorState('result_loadError'));
    }
  }
}

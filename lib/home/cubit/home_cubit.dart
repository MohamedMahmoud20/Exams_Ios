import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../../services/api_service/home_api_service.dart';
import '../../services/helper/shared_preferences.dart';
import '../../profile/screens/more_screen.dart';
import '../../results/screens/results_screen.dart';
import '../../tests/screens/tests_screen.dart';
import '../models/home_model.dart';
import '../models/recent_result.dart';
import '../screens/home_screen.dart';
import '../state/home_states.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitialState());

  static HomeCubit get(BuildContext context) => BlocProvider.of<HomeCubit>(context);

  /// One navigator key per tab so each tab keeps its own stack.
  final List<GlobalKey<NavigatorState>> navigatorKeys = List.generate(4, (_) => GlobalKey<NavigatorState>());


  int _selectedTabIndex = 0;
  String? _preselectedTestType;
  String _userName = '-----';
  int _testsCompleted = 0;
  int _totalTests = 3;
  bool _discUnlocked = true;
  bool _hollandUnlocked = false;
  bool _herrmannUnlocked = false;
  bool _discCompleted = false;
  bool _hollandCompleted = false;
  bool _herrmannCompleted = false;
  List<RecentResult> _recentResults = [];
  String _scenario = 'new';
  /// After first finished load, keep showing last data while refreshing (pull-to-retry).
  bool _hasLoadedOnce = false;

  int get selectedTabIndex => _selectedTabIndex;
  String? get preselectedTestType => _preselectedTestType;
  String get userName => _userName;
  int get testsCompleted => _testsCompleted;
  int get totalTests => _totalTests;
  bool get discUnlocked => _discUnlocked;
  bool get hollandUnlocked => _hollandUnlocked;
  bool get herrmannUnlocked => _herrmannUnlocked;
  bool get discCompleted => _discCompleted;
  bool get hollandCompleted => _hollandCompleted;
  bool get herrmannCompleted => _herrmannCompleted;
  List<RecentResult> get recentResults => _recentResults;
  String get scenario => _scenario;
  double get journeyProgress => _totalTests > 0 ? _testsCompleted / _totalTests : 0.0;
  bool get allComplete => _testsCompleted >= _totalTests;

  void setTabIndex(int index, {String? preselectedTestType}) {
    _preselectedTestType = preselectedTestType;
    if (_selectedTabIndex == index) {
      if (preselectedTestType != null) emit(HomeTabChangedState(index));
      return;
    }
    _selectedTabIndex = index;
    emit(HomeTabChangedState(index));
  }

  void clearPreselectedTestType() {
    _preselectedTestType = null;
  }

  Future<void> loadHome() async {
    if (!_hasLoadedOnce) {
      emit(HomeLoadingState());
    }

    final isArabic = Get.locale?.languageCode == 'ar';

    try {
      final token = await SharedPreference.getToken();
      final prefUser = await SharedPreference.getUser();

      if (token == null || token.isEmpty) {
        _applyGuestPrefs(prefUser);
        _hasLoadedOnce = true;
        emit(_loadedState());
        return;
      }

      final data = await HomeApiService().getHome(token: token);
      if (data != null) {
        _applyModel(HomeModel.fromJson(data, isArabic));
      }
      _hasLoadedOnce = true;
      emit(_loadedState());
    } catch (_) {
      _hasLoadedOnce = true;
      emit(_loadedState());
    }
  }

  HomeLoadedState _loadedState() {
    return HomeLoadedState(
      userName: _userName,
      testsCompleted: _testsCompleted,
      totalTests: _totalTests,
      discUnlocked: _discUnlocked,
      hollandUnlocked: _hollandUnlocked,
      herrmannUnlocked: _herrmannUnlocked,
      discCompleted: _discCompleted,
      hollandCompleted: _hollandCompleted,
      herrmannCompleted: _herrmannCompleted,
      recentResults: _recentResults,
      scenario: _scenario,
    );
  }

  void _applyModel(HomeModel model) {
    _userName = model.userName;
    _totalTests = model.totalTests;
    _testsCompleted = model.takenTests;
    _discUnlocked = true;
    _hollandUnlocked = true;
    _herrmannUnlocked = true;
    _discCompleted = model.discCompleted;
    _hollandCompleted = model.hollandCompleted;
    _herrmannCompleted = model.herrmannCompleted;
    _recentResults = model.recentResults;
    _scenario = 'returning';
  }

  /// Logged-out or no token: show name from storage only, no API, no placeholder results.
  void _applyGuestPrefs(Map<String, dynamic>? prefUser) {
    final n = prefUser?['name']?.toString().trim() ?? '';
    _userName = n.isEmpty ? '-----' : n;
    _testsCompleted = 0;
    _totalTests = 3;
    _discUnlocked = true;
    _hollandUnlocked = false;
    _herrmannUnlocked = false;
    _discCompleted = false;
    _hollandCompleted = false;
    _herrmannCompleted = false;
    _recentResults = [];
    _scenario = 'new';
  }

  Future<void> refresh() async => loadHome();

  Future<void> updateUserNameLive(String name) async {
    final trimmed = name.trim();
    _userName = trimmed.isEmpty ? '-----' : trimmed;
    await SharedPreference.updateUser({'name': _userName});
    emit(_loadedState());
  }

  Widget screenForIndex(HomeCubit cubit, int index) {
    switch (index) {
      case 0: return const HomeScreen();
      case 1: return TestsScreen(preselectedType: cubit.preselectedTestType);
      case 2: return ResultsScreen();
      case 3: return const MoreScreen();
      default: return const HomeScreen();
    }
  }

}

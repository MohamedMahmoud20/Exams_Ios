import 'package:flutter/material.dart';

abstract class InitStates {}

class InitInitialState extends InitStates {}

class SplashShowingState extends InitStates {}

class SplashFinishedState extends InitStates {}

class SplashNavigateState extends InitStates {
  final Widget nextScreen;
  SplashNavigateState(this.nextScreen);
}

class SlideChangedState extends InitStates {
  final int index;
  SlideChangedState(this.index);
}

class OnboardingFinishedState extends InitStates {}

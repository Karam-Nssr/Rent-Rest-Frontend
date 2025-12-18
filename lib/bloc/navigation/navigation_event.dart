import 'package:equatable/equatable.dart';

abstract class NavigationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class GoToRegisterEvent extends NavigationEvent {}

class GoToLoginEvent extends NavigationEvent {}

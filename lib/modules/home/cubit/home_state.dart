part of 'home_cubit.dart';

class HomeState extends Equatable {
  final User? user;

  const HomeState({this.user});

  HomeState copyWith({User? user}) => HomeState(user: user ?? this.user);

  @override
  List<Object?> get props => [user];
}

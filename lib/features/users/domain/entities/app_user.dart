import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  final int id;
  final String name;
  final String avatarUrl;

  const AppUser({required this.id, required this.name, required this.avatarUrl});

  @override
  List<Object?> get props => <Object?>[id, name, avatarUrl];
}



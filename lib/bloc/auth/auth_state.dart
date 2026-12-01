import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

class AuthState extends Equatable {
  final AppUser? user;

  const AuthState({this.user});

  bool get isAuthenticated => user != null;

  UserRole get currentRole => user?.role ?? UserRole.buyer;

  @override
  List<Object?> get props => [user];
}

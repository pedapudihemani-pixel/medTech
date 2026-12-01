import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Signs a verified or newly registered user in.
class SignInEvent extends AuthEvent {
  final AppUser user;
  const SignInEvent(this.user);

  @override
  List<Object?> get props => [user];
}

/// Switches between the demo buyer and vendor workspaces.
class SwitchRoleEvent extends AuthEvent {
  final UserRole role;
  const SwitchRoleEvent(this.role);

  @override
  List<Object?> get props => [role];
}

class SignOutEvent extends AuthEvent {
  const SignOutEvent();
}

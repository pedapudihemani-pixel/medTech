import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthState()) {
    on<SignInEvent>((event, emit) => emit(AuthState(user: event.user)));

    on<SwitchRoleEvent>((event, emit) {
      if (state.user != null) {
        emit(AuthState(
          user: state.user!.copyWith(role: event.role),
        ));
      }
    });

    on<SignOutEvent>((event, emit) => emit(const AuthState()));
  }
}

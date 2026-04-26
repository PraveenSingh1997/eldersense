import 'package:equatable/equatable.dart';

/// Base class for all domain-level failures.
///
/// Repositories convert platform exceptions (FirebaseException, SocketException,
/// etc.) into these so the UI can react without knowing where the error came
/// from.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  List<Object?> get props => [message, cause];
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network unavailable']);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.cause});
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.cause});
}

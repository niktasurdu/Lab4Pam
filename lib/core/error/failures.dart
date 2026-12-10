import 'package:equatable/equatable.dart';

/// Erori la nivel de Domain: ce vede restul aplicației când ceva nu merge.
/// Stratul Data transformă excepțiile tehnice în aceste Failure-uri.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Fără internet / serverul nu poate fi contactat.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Check your network and try again.',
  ]);
}

/// Serverul nu a răspuns în timpul alocat.
class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'The server took too long to respond. Please try again.',
  ]);
}

/// Serverul a răspuns cu un cod HTTP de eroare (4xx / 5xx).
class ServerFailure extends Failure {
  const ServerFailure(this.statusCode, [String? message])
      : super(message ?? 'Server error ($statusCode). Please try again later.');

  final int statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Răspunsul nu are formatul JSON așteptat.
class ParsingFailure extends Failure {
  const ParsingFailure([
    super.message = 'Received unexpected data from the server.',
  ]);
}

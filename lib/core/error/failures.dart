/// Greške domenskog nivoa. Sloj podataka prevodi izuzetke biblioteka
/// (Dio, sqflite) u ove klase, pa prezentacija ne zna za detalje izvora.
sealed class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message =
        'Nema internet veze ili server ne odgovara. Favoriti i plan rade i bez mreže.',
  ]);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Recept nije pronađen.']);
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Greška pri radu sa lokalnom bazom.']);
}

/// Poruka za prikaz korisniku za bilo koju grešku.
String errorMessage(Object error) =>
    error is Failure ? error.message : 'Došlo je do neočekivane greške.';

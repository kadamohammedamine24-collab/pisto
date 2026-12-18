/// Erreur métier avec un message déjà prêt à être affiché (en français).
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

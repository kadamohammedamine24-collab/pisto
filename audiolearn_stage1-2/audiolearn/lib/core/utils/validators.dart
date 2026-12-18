class Validators {
  Validators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? v) {
    if (v == null || v.trim().length < 2) {
      return 'Veuillez saisir votre nom (2 caractères minimum).';
    }
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Veuillez saisir votre adresse e-mail.';
    if (!_email.hasMatch(v.trim())) return 'Adresse e-mail invalide.';
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Veuillez saisir votre mot de passe.';
    if (v.length < 8) return 'Le mot de passe doit contenir au moins 8 caractères.';
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Veuillez confirmer votre mot de passe.';
    if (v != original) return 'Les mots de passe ne correspondent pas.';
    return null;
  }
}

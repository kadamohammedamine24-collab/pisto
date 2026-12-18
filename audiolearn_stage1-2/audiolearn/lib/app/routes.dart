/// Noms et chemins des routes (évite les chaînes dispersées dans le code).
class AppRoutes {
  AppRoutes._();

  // Authentification
  static const login = 'login';
  static const register = 'register';
  static const forgot = 'forgot';

  // Onglets principaux
  static const studies = 'studies';
  static const listening = 'listening';
  static const podcasts = 'podcasts';
  static const library = 'library';

  // Écrans secondaires
  static const search = 'search';
  static const profile = 'profile';
  static const player = 'player';
  static const book = 'book';
  static const bookList = 'bookList';
  static const history = 'history';
  static const settings = 'settings';

  // Chemins
  static const loginPath = '/connexion';
  static const registerPath = '/inscription';
  static const forgotPath = '/mot-de-passe-oublie';
  static const studiesPath = '/etudes';
  static const listeningPath = '/ecoute';
  static const podcastsPath = '/podcasts';
  static const libraryPath = '/bibliotheque';
}

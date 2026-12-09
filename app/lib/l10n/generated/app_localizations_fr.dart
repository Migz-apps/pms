// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'PMS';

  @override
  String get refresh => 'Actualiser';

  @override
  String get serverUnreachable => 'Impossible de joindre le serveur.';

  @override
  String get retry => 'Réessayer';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageFirstLaunchIntro =>
      'Choisissez la langue de l\'application. Vous pourrez la changer plus tard dans les paramètres.';

  @override
  String get continueButton => 'Continuer';

  @override
  String get syncTitle => 'Synchronisation';

  @override
  String syncLastSynced(String time) {
    return 'Dernière synchronisation $time';
  }

  @override
  String get syncNever => 'Pas encore synchronisé';

  @override
  String get syncNow => 'Synchroniser';

  @override
  String get syncFailed =>
      'Échec de la synchronisation. L\'application réessaiera.';

  @override
  String get dateDayLetters => 'JJ';

  @override
  String get dateMonthLetters => 'MM';

  @override
  String get dateYearLetters => 'AAAA';

  @override
  String dateInvalid(String format) {
    return 'Saisissez une date au format $format.';
  }

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get themeSystem => 'Comme le téléphone';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get rentPaid => 'Payé';

  @override
  String get rentPartial => 'Payé en partie';

  @override
  String get rentLate => 'En retard';

  @override
  String get rentVacant => 'Libre';

  @override
  String get cancel => 'Annuler';

  @override
  String get datePick => 'Choisir une date';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get consoleTitle => 'Console de la plateforme';

  @override
  String get navHome => 'Accueil';

  @override
  String get navProperties => 'Biens';

  @override
  String get navTenants => 'Locataires';

  @override
  String get navMoney => 'Argent';

  @override
  String get navMore => 'Plus';

  @override
  String get navPayments => 'Paiements';

  @override
  String get navLease => 'Bail';

  @override
  String get navRequests => 'Demandes';

  @override
  String get navTasks => 'Tâches';

  @override
  String get navBuildings => 'Bâtiments';

  @override
  String get navMaintenance => 'Entretien';

  @override
  String get navStaff => 'Personnel';

  @override
  String get navReports => 'Rapports';

  @override
  String get navOverview => 'Vue d\'ensemble';

  @override
  String get navEarnings => 'Revenus';

  @override
  String get navErrors => 'Erreurs';

  @override
  String get navPerformance => 'Performances';

  @override
  String get navUsers => 'Utilisateurs et organisations';

  @override
  String get navIdentityReviews => 'Vérifications d\'identité';

  @override
  String get navAuditLog => 'Journal d\'audit';

  @override
  String get navSupportSearch => 'Recherche support';

  @override
  String get signInTitle => 'Connexion';

  @override
  String get signInIntro =>
      'Saisissez votre numéro de téléphone. Nous vous enverrons un code pour vous connecter ou créer votre compte.';

  @override
  String get signInIntroEmail =>
      'Saisissez votre adresse e-mail. Nous vous enverrons un code pour vous connecter ou créer votre compte.';

  @override
  String get phoneLabel => 'Numéro de téléphone';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get useEmailInstead => 'Utiliser l\'e-mail';

  @override
  String get usePhoneInstead => 'Utiliser le numéro de téléphone';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get codeTitle => 'Saisissez le code';

  @override
  String codeSentTo(String destination) {
    return 'Nous avons envoyé un code à 6 chiffres à $destination.';
  }

  @override
  String get codeLabel => 'Code à 6 chiffres';

  @override
  String get resendCode => 'Envoyer un nouveau code';

  @override
  String resendIn(String time) {
    return 'Nouveau code dans $time';
  }

  @override
  String get errorInvalidCode => 'Ce code est incorrect ou a expiré.';

  @override
  String get errorTooManyCodes =>
      'Trop d\'essais. Patientez un peu et réessayez.';

  @override
  String get errorCountryNotSupported =>
      'Les codes ne peuvent pas encore être envoyés vers ce pays. Utilisez votre e-mail.';

  @override
  String get errorInvalidPhone =>
      'Saisissez un numéro de mobile valide, par ex. 0788 123 456.';

  @override
  String get errorInvalidEmail => 'Saisissez une adresse e-mail valide.';

  @override
  String get errorSomethingWrong => 'Un problème est survenu. Réessayez.';

  @override
  String get accountSuspended =>
      'Ce compte est suspendu. Contactez l\'assistance.';

  @override
  String get fieldRequired => 'Remplissez ce champ.';

  @override
  String get welcomeTitle => 'Bienvenue';

  @override
  String get yourNameLabel => 'Votre nom';

  @override
  String get welcomeChoose => 'Comment utiliserez-vous l\'application ?';

  @override
  String get roleLandlordTitle => 'Je possède ou gère des biens';

  @override
  String get roleLandlordText =>
      'Gérez bâtiments, locataires et loyers. Nous vérifions chaque bailleur avant d\'ouvrir l\'espace.';

  @override
  String get roleTenantTitle => 'Je loue un logement';

  @override
  String get roleTenantText =>
      'Demandez à votre bailleur de vous accepter, puis suivez votre loyer et vos demandes.';

  @override
  String get landlordRequestTitle => 'Demander l\'accès bailleur';

  @override
  String get organisationNameLabel => 'Nom de l\'entreprise ou du bien';

  @override
  String get unitCountLabel => 'Environ combien de logements ?';

  @override
  String get unitCountInvalid => 'Saisissez un nombre égal ou supérieur à 1.';

  @override
  String get areaLabel => 'Où se trouvent vos biens ?';

  @override
  String get areaHint => 'ex. Kicukiro, Kigali';

  @override
  String get sendRequest => 'Envoyer la demande';

  @override
  String get requestReviewTitle => 'Votre demande est en cours d\'examen';

  @override
  String get requestReviewText =>
      'Nous vérifions chaque bailleur avant d\'ouvrir l\'espace. Revenez plus tard ou vérifiez à nouveau.';

  @override
  String get requestRejectedTitle => 'Votre demande n\'a pas été approuvée';

  @override
  String requestRejectedReason(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get requestAgain => 'Envoyer une nouvelle demande';

  @override
  String get checkAgain => 'Vérifier à nouveau';

  @override
  String get tenantRequestTitle => 'Rejoindre votre bailleur';

  @override
  String get tenantRequestIntro =>
      'Saisissez le numéro ou l\'e-mail de votre bailleur. Demandez-le-lui si vous ne l\'avez pas.';

  @override
  String get landlordContactLabel => 'Téléphone ou e-mail du bailleur';

  @override
  String get findLandlord => 'Trouver le bailleur';

  @override
  String get landlordNotFound =>
      'Aucun bailleur n\'utilise encore ce numéro ou cet e-mail. Invitez-le à s\'inscrire.';

  @override
  String get chooseOrganisation => 'Auprès de qui louez-vous ?';

  @override
  String get tenantMessageLabel => 'Quel logement louez-vous ? (facultatif)';

  @override
  String get tenantMessageHint => 'ex. Appartement 3, deuxième étage';

  @override
  String get alreadyAsked => 'Vous avez déjà envoyé une demande à ce bailleur.';

  @override
  String get myRequestsTitle => 'Vos demandes';

  @override
  String tenantRequestWaiting(String name) {
    return 'En attente de la réponse de $name';
  }

  @override
  String tenantRequestDeclined(String name) {
    return '$name a refusé votre demande';
  }

  @override
  String get withdrawRequest => 'Retirer';

  @override
  String get accountMenu => 'Compte';

  @override
  String get switchRoleTitle => 'Vos rôles';

  @override
  String get roleOwner => 'Propriétaire';

  @override
  String get roleManager => 'Gestionnaire';

  @override
  String get roleStaff => 'Personnel';

  @override
  String get roleTenant => 'Locataire';

  @override
  String get profileTitle => 'Profil';

  @override
  String get save => 'Enregistrer';

  @override
  String get change => 'Modifier';

  @override
  String get add => 'Ajouter';

  @override
  String get notSet => 'Non renseigné';

  @override
  String get devicesTitle => 'Appareils connectés';

  @override
  String get thisDevice => 'Cet appareil';

  @override
  String lastActive(String date) {
    return 'Dernière activité le $date';
  }

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get signOutUnsentTitle =>
      'Certaines modifications ne sont pas encore envoyées';

  @override
  String signOutUnsentText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications n\'existent',
      one: '1 modification n\'existe',
    );
    return '$_temp0 encore que sur ce téléphone. Attendez la synchronisation, ou déconnectez-vous maintenant : elles restent sur ce téléphone, invisibles pour les autres comptes, et seront envoyées à votre prochaine connexion ici. D\'ici là, elles ne sont pas chiffrées.';
  }

  @override
  String get waitForSync => 'Attendre';

  @override
  String get signOutAnyway => 'Se déconnecter quand même';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountText =>
      'Vous serez déconnecté de tous vos appareils. Votre compte est effacé après 30 jours ; vous reconnecter avant annule la suppression. Les traces de paiement restent, sans votre nom.';

  @override
  String get deleteAccountConfirm => 'Supprimer';

  @override
  String get transferOwnershipFirst =>
      'Donnez d\'abord le rôle de propriétaire à quelqu\'un d\'autre.';

  @override
  String get contactInUse => 'Un autre compte l\'utilise déjà.';

  @override
  String get tenantRequestsIncomingTitle => 'Demandes d\'adhésion';

  @override
  String get noTenantRequests => 'Aucune demande en attente';

  @override
  String get noTenantRequestsText =>
      'Quand un de vos locataires demande à vous rejoindre, sa demande apparaît ici.';

  @override
  String get accept => 'Accepter';

  @override
  String get decline => 'Refuser';

  @override
  String get alreadyMember => 'Vous faites déjà partie de cette organisation.';

  @override
  String waitBeforeRetry(String time) {
    return 'Vous pourrez réessayer dans $time.';
  }
}

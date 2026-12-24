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
  String get serverUnreachable => 'Impossible de joindre le serveur.';

  @override
  String get retry => 'Réessayer';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsAccount => 'Compte';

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
  String get navPayments => 'Paiements';

  @override
  String get navLease => 'Bail';

  @override
  String get navTasks => 'Tâches';

  @override
  String get navBuildings => 'Bâtiments';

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

  @override
  String get addBuilding => 'Ajouter un bâtiment';

  @override
  String get editBuilding => 'Modifier le bâtiment';

  @override
  String get buildingName => 'Nom du bâtiment';

  @override
  String get buildingNameHint => 'ex. Kimironko Heights';

  @override
  String get buildingAddress => 'Adresse ou nom du bâtiment';

  @override
  String get buildingAddressHint => 'ex. KG 7 Ave, ou bâtiment CHIC';

  @override
  String get buildingLandmark => 'Point de repère (facultatif)';

  @override
  String get buildingLandmarkHint => 'ex. Portail bleu derrière le marché';

  @override
  String get locationNeeded =>
      'Indiquez une adresse ou un nom de bâtiment, ou placez le lieu sur la carte.';

  @override
  String get noBuildings => 'Aucun bâtiment pour l\'instant';

  @override
  String get noBuildingsText =>
      'Ajoutez votre premier bâtiment, puis ses étages et ses unités.';

  @override
  String get noBuildingsStaffText =>
      'Les bâtiments ajoutés par le propriétaire ou un gestionnaire apparaissent ici.';

  @override
  String unitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unités',
      one: '1 unité',
      zero: 'Aucune unité',
    );
    return '$_temp0';
  }

  @override
  String get showArchived => 'Afficher les archives';

  @override
  String get archived => 'Archivé';

  @override
  String get archive => 'Archiver';

  @override
  String get restore => 'Restaurer';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get moreActions => 'Plus d\'actions';

  @override
  String get buildingGone => 'Ce bâtiment n\'existe plus.';

  @override
  String get unitGone => 'Cette unité n\'existe plus.';

  @override
  String get archiveBuildingTitle => 'Archiver ce bâtiment ?';

  @override
  String get archiveUnitTitle => 'Archiver cette unité ?';

  @override
  String get archiveText =>
      'Masqué des listes, l\'historique est conservé. Vous pouvez le restaurer à tout moment.';

  @override
  String get deleteBuildingTitle => 'Supprimer ce bâtiment ?';

  @override
  String deleteBuildingText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il est effacé pour tout le monde, avec ses $count unités.',
      one: 'Il est effacé pour tout le monde, avec son unité.',
      zero: 'Il est effacé pour tout le monde.',
    );
    return '$_temp0 Cette action est irréversible.';
  }

  @override
  String get deleteUnitTitle => 'Supprimer cette unité ?';

  @override
  String get deleteUnitText =>
      'Elle est effacée pour tout le monde. Cette action est irréversible.';

  @override
  String get locationTitle => 'Emplacement';

  @override
  String get setLocation => 'Placer sur la carte';

  @override
  String get noMapLocation => 'Pas encore sur la carte';

  @override
  String get openInGoogleMaps => 'Ouvrir dans Google Maps';

  @override
  String get openMapsFailed => 'Aucune application n\'a pu ouvrir la carte.';

  @override
  String get useMyLocation => 'Utiliser ma position actuelle';

  @override
  String get locationTurnedOff =>
      'La localisation est désactivée sur ce téléphone.';

  @override
  String get locationDenied =>
      'L\'application n\'a pas le droit d\'utiliser votre position.';

  @override
  String get locationUnavailable =>
      'Votre position est introuvable. Essayez dehors, ou collez les coordonnées.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get coordinatesHelp =>
      'Dans Google Maps, appuyez longuement sur le lieu, puis copiez les chiffres affichés.';

  @override
  String get shortLinkNotSupported =>
      'Les liens courts ne contiennent pas les coordonnées. Copiez plutôt les chiffres.';

  @override
  String get findPlace => 'Chercher';

  @override
  String get findPlaceLabel => 'Adresse, nom du bâtiment ou coordonnées';

  @override
  String get findPlaceHint =>
      'ex. KG 7 Ave, bâtiment CHIC, ou -1.944100, 30.061900';

  @override
  String get findNoResults =>
      'Rien trouvé. Essayez un autre nom, ou déplacez la carte.';

  @override
  String get moveMapHint =>
      'Déplacez la carte pour mettre l\'épingle sur le lieu.';

  @override
  String get removeLocation => 'Retirer de la carte';

  @override
  String get done => 'Terminé';

  @override
  String get mapLabel => 'Carte de l\'emplacement';

  @override
  String get floorsTitle => 'Étages';

  @override
  String get addFloor => 'Ajouter un étage';

  @override
  String get editFloor => 'Modifier l\'étage';

  @override
  String get floorName => 'Nom de l\'étage';

  @override
  String get floorNameHint => 'ex. Rez-de-chaussée';

  @override
  String get floorLevel => 'Niveau';

  @override
  String get floorLevelHelp =>
      '0 pour le rez-de-chaussée, 1 pour le premier étage, -1 pour un sous-sol.';

  @override
  String get noFloors =>
      'Les étages sont facultatifs. Ajoutez-les si vos unités sont sur plusieurs niveaux.';

  @override
  String get noFloor => 'Aucun étage';

  @override
  String get floorLabel => 'Étage';

  @override
  String get unitsTitle => 'Unités';

  @override
  String get addUnit => 'Ajouter une unité';

  @override
  String get editUnit => 'Modifier l\'unité';

  @override
  String get unitName => 'Nom ou numéro de l\'unité';

  @override
  String get unitNameHint => 'ex. A3 ou Boutique 2';

  @override
  String get unitType => 'Type';

  @override
  String get noUnits =>
      'Aucune unité pour l\'instant. Ajoutez les appartements, chambres, boutiques ou espaces que vous louez.';

  @override
  String get unitTypeApartment => 'Appartement';

  @override
  String get unitTypeHouse => 'Maison';

  @override
  String get unitTypeRoom => 'Chambre';

  @override
  String get unitTypeOffice => 'Bureau';

  @override
  String get unitTypeShop => 'Boutique';

  @override
  String get unitTypeMarketStall => 'Étal de marché';

  @override
  String get unitTypeWarehouse => 'Entrepôt';

  @override
  String get unitTypeParkingSpace => 'Place de parking';

  @override
  String get categoryResidential => 'Résidentiel';

  @override
  String get categoryCommercial => 'Commercial';

  @override
  String get categoryEither => 'Résidentiel ou commercial';

  @override
  String get sizeLabel => 'Surface (m²)';

  @override
  String get sizeRequired =>
      'Indiquez la surface : ce type d\'unité se loue à la surface.';

  @override
  String get sizeInvalid => 'Indiquez une surface, ex. 45 ou 45,5.';

  @override
  String get bedrooms => 'Chambres';

  @override
  String get bathrooms => 'Salles de bain';

  @override
  String get furnished => 'Meublé';

  @override
  String get privateBathroom => 'Salle de bain privée';

  @override
  String get streetFacing => 'Donne sur la rue';

  @override
  String get covered => 'Couverte';

  @override
  String get notesLabel => 'Notes (facultatif)';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get numberInvalid => 'Indiquez un nombre entier.';

  @override
  String get photosTitle => 'Photos';

  @override
  String get photosOptional =>
      'Facultatif : ajoutez des photos si vous le souhaitez, par exemple pour montrer le lieu plus tard.';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get choosePhoto => 'Choisir dans la galerie';

  @override
  String get photoNeedsConnection =>
      'Ajouter ou supprimer des photos nécessite une connexion.';

  @override
  String get photoUploading => 'Envoi de la photo…';

  @override
  String get deletePhotoTitle => 'Supprimer cette photo ?';

  @override
  String photoLabel(int number) {
    return 'Photo $number';
  }

  @override
  String get photoUnavailable => 'Photo indisponible hors connexion';

  @override
  String get floorLevelTaken => 'Ce bâtiment a déjà un étage à ce niveau.';

  @override
  String get unitNameTaken => 'Ce bâtiment a déjà une unité portant ce nom.';

  @override
  String get cannotBeUndone => 'Cette action est irréversible.';

  @override
  String get unitCategory => 'Catégorie';

  @override
  String get unitDetailsTitle => 'Détails';

  @override
  String get deleteFloorTitle => 'Supprimer cet étage ?';

  @override
  String get deleteFloorText =>
      'Ses unités restent dans le bâtiment, sans étage.';

  @override
  String get needsAttention => 'À traiter';

  @override
  String reminderEndsIn(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Le bail se termine dans $days jours, le $date',
      one: 'Le bail se termine demain, le $date',
    );
    return '$_temp0';
  }

  @override
  String get reminderEndsToday => 'Le bail se termine aujourd\'hui';

  @override
  String reminderEnded(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'La date de fin est passée il y a $days jours ($date) : terminez ou modifiez le bail.',
      one:
          'La date de fin est passée hier ($date) : terminez ou modifiez le bail.',
    );
    return '$_temp0';
  }

  @override
  String reminderNoticeIn(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dernier jour pour donner le préavis dans $days jours, le $date',
      one: 'Dernier jour pour donner le préavis : demain, le $date',
    );
    return '$_temp0';
  }

  @override
  String get reminderNoticeToday =>
      'Aujourd\'hui est le dernier jour pour donner le préavis';

  @override
  String seeAll(int count) {
    return 'Tout voir ($count)';
  }

  @override
  String get noTenants => 'Aucun locataire pour l\'instant';

  @override
  String get noTenantsText =>
      'Ajoutez les personnes qui vous louent. Elles n\'ont pas besoin de l\'application ; vous pourrez les y inviter plus tard.';

  @override
  String get addTenant => 'Ajouter un locataire';

  @override
  String get editTenant => 'Modifier le locataire';

  @override
  String get tenantName => 'Nom complet';

  @override
  String get tenantPhone => 'Téléphone (facultatif)';

  @override
  String get tenantEmail => 'E-mail (facultatif)';

  @override
  String get tenantContactHelp =>
      'Avec un numéro ou un e-mail, il pourra rejoindre l\'application plus tard.';

  @override
  String get tenantContactInUse => 'Un autre locataire l\'a déjà.';

  @override
  String get noActiveLease => 'Aucun bail en cours';

  @override
  String get usesTheApp => 'Utilise l\'application';

  @override
  String get notInTheApp => 'Pas encore dans l\'application';

  @override
  String get tenantGone => 'Ce locataire n\'existe plus.';

  @override
  String get contactTitle => 'Contact';

  @override
  String get leasesTitle => 'Baux';

  @override
  String get noLeases => 'Aucun bail pour l\'instant.';

  @override
  String leaseActiveSince(String date) {
    return 'Depuis le $date';
  }

  @override
  String leaseEndedOn(String start, String end) {
    return 'Du $start au $end';
  }

  @override
  String get archiveTenantTitle => 'Archiver ce locataire ?';

  @override
  String get deleteTenantTitle => 'Supprimer ce locataire ?';

  @override
  String get deleteTenantText =>
      'Il est effacé pour tout le monde. Cette action est irréversible.';

  @override
  String get inviteToApp => 'Inviter dans l\'application';

  @override
  String inviteTitle(String name) {
    return 'Inviter $name dans l\'application';
  }

  @override
  String inviteValidUntil(String date) {
    return 'Valable une fois, jusqu\'au $date.';
  }

  @override
  String inviteHowTo(String choice) {
    return 'Donnez-lui ce code. Dans l\'application, il choisit « $choice » et le saisit. Un nouveau code remplace celui-ci.';
  }

  @override
  String get copyCode => 'Copier le code';

  @override
  String get codeCopied => 'Code copié';

  @override
  String get sameContact => 'Même téléphone ou e-mail';

  @override
  String linkRequestTitle(String name) {
    return 'Qui est $name ?';
  }

  @override
  String get linkRequestText =>
      'Si vous l\'avez déjà ajouté comme locataire, choisissez sa fiche : ses baux apparaîtront dans son application.';

  @override
  String get newTenantRecord => 'Un nouveau locataire';

  @override
  String get unitTenancyTitle => 'Locataire';

  @override
  String get addLease => 'Ajouter un bail';

  @override
  String get editLease => 'Modifier le bail';

  @override
  String get leaseTitle => 'Bail';

  @override
  String get leaseGone => 'Ce bail n\'existe plus.';

  @override
  String get leaseUnit => 'Unité';

  @override
  String get leaseTenant => 'Locataire';

  @override
  String get leaseStart => 'Date de début';

  @override
  String get leaseEnd => 'Date de fin';

  @override
  String get leaseEndOptional => 'Date de fin (facultatif)';

  @override
  String get leaseNoEnd => 'Sans date de fin';

  @override
  String get leaseRent => 'Loyer';

  @override
  String get leasePeriod => 'Paiement du loyer';

  @override
  String get rentPeriodMonthly => 'Chaque mois';

  @override
  String get rentPeriodQuarterly => 'Tous les 3 mois';

  @override
  String get rentPeriodHalfYearly => 'Tous les 6 mois';

  @override
  String get rentPeriodYearly => 'Chaque année';

  @override
  String get leaseDueDay => 'Jour d\'échéance';

  @override
  String dueDayValue(int day) {
    return 'Le $day';
  }

  @override
  String get dueDayHelp => 'Jusqu\'au 28, pour que ce jour existe chaque mois.';

  @override
  String get leaseDeposit => 'Caution';

  @override
  String get leaseDepositOptional => 'Caution (facultatif)';

  @override
  String get leaseNoDeposit => 'Aucune';

  @override
  String get leaseNotice => 'Préavis';

  @override
  String get leaseNoticeOptional => 'Préavis en jours (facultatif)';

  @override
  String get noticeHelp =>
      'Délai pour annoncer un départ, de part et d\'autre. Les rappels l\'utilisent.';

  @override
  String noticeDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get amountInvalid =>
      'Saisissez un montant supérieur à zéro, ex. 150000.';

  @override
  String get leaseStartNeeded => 'Indiquez la date de début.';

  @override
  String get leaseEndAfterStart =>
      'La date de fin doit suivre la date de début.';

  @override
  String get noFreeUnits =>
      'Aucune unité libre. Ajoutez une unité ou terminez d\'abord un bail.';

  @override
  String get noTenantsToChoose => 'Aucun locataire. Ajoutez-en un d\'abord.';

  @override
  String get changeAsksConfirmation =>
      'Le locataire a confirmé ce bail. Changer une date ou un montant lui demande de le confirmer à nouveau.';

  @override
  String get readFromDocument => 'Lire depuis un document';

  @override
  String get readingLease => 'Lecture du document…';

  @override
  String get readFromDocumentHelp =>
      'Le téléphone lit un PDF ou des photos du bail, sans internet, et propose ce qu\'il trouve.';

  @override
  String get choosePdf => 'Choisir un PDF';

  @override
  String get choosePhotos => 'Choisir des photos dans la galerie';

  @override
  String get foundInLeaseTitle => 'Trouvé dans le bail';

  @override
  String get foundInLeaseText =>
      'Vérifiez chaque valeur dans le bail. Décochez ce qui est faux ; vous pourrez tout modifier ensuite.';

  @override
  String get useTheseValues => 'Utiliser ces valeurs';

  @override
  String get nothingFoundInLease =>
      'Aucune condition trouvée dans ce document. Remplissez-les vous-même.';

  @override
  String get leaseReadFailed =>
      'Le document n\'a pas pu être lu. Remplissez les conditions vous-même.';

  @override
  String get leaseActive => 'En cours';

  @override
  String leaseEndedBadge(String date) {
    return 'Terminé le $date';
  }

  @override
  String get confirmedByTenant => 'Confirmé par le locataire';

  @override
  String get notConfirmedYet => 'Pas encore confirmé par le locataire';

  @override
  String get leaseTermsTitle => 'Conditions';

  @override
  String get endLease => 'Terminer le bail';

  @override
  String get endLeaseOn => 'Dernier jour du bail';

  @override
  String get endLeaseTitle => 'Terminer ce bail ?';

  @override
  String endLeaseText(String date) {
    return 'Le bail prend fin le $date. Il reste dans l\'historique du locataire et l\'unité devient libre.';
  }

  @override
  String get deleteLeaseTitle => 'Supprimer ce bail ?';

  @override
  String get leaseHasEnded => 'Ce bail est terminé.';

  @override
  String get depositTitle => 'Caution';

  @override
  String get depositHeld => 'Détenu actuellement';

  @override
  String depositHeldNow(String amount) {
    return 'Détenu actuellement : $amount';
  }

  @override
  String get recordDeposit => 'Enregistrer la caution';

  @override
  String get depositKind => 'Mouvement';

  @override
  String get depositReceived => 'Reçue';

  @override
  String get depositDeduction => 'Retenue';

  @override
  String get depositRefund => 'Remboursée';

  @override
  String get depositAmount => 'Montant';

  @override
  String get depositDate => 'Date';

  @override
  String get depositReason => 'Motif de la retenue';

  @override
  String get depositReasonOptional => 'Note (facultatif)';

  @override
  String get depositReasonNeeded => 'Indiquez pourquoi ce montant est retenu.';

  @override
  String get depositReversal => 'Contrepassation';

  @override
  String get depositReverse => 'Contrepasser';

  @override
  String get depositReverseTitle => 'Contrepasser cette écriture ?';

  @override
  String depositReverseText(String amount) {
    return 'Une contrepassation de $amount, datée d\'aujourd\'hui, est enregistrée. L\'écriture reste, marquée comme contrepassée. Après 7 jours, seule l\'équipe de la plateforme peut contrepasser une écriture.';
  }

  @override
  String get depositReverseReason => 'Motif de la contrepassation';

  @override
  String get depositReverseReasonNeeded =>
      'Indiquez pourquoi cette écriture est contrepassée.';

  @override
  String get depositReversed => 'Contrepassée';

  @override
  String depositReversedOn(String date, String reason) {
    return 'Contrepassée le $date : $reason';
  }

  @override
  String get depositReverseAskPlatform =>
      'Pour la contrepasser maintenant, adressez-vous à l\'équipe de la plateforme.';

  @override
  String get moreThanHeld => 'C\'est plus que la caution détenue.';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get noDocument => 'Aucun document joint';

  @override
  String get addDocument => 'Ajouter un document';

  @override
  String get documentPdf => 'Bail (PDF)';

  @override
  String documentPhoto(int number) {
    return 'Photo $number';
  }

  @override
  String documentPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get documentNeedsConnection =>
      'Ajouter ou supprimer des documents nécessite une connexion.';

  @override
  String get deleteDocumentTitle => 'Supprimer ce document ?';

  @override
  String get documentInvalid =>
      'Ce fichier ne peut pas être ajouté. Envoyez un PDF simple, ou une photo JPEG, PNG ou WebP.';

  @override
  String get documentTooLarge =>
      'Ce PDF est trop lourd : 15 Mo et 30 pages au plus.';

  @override
  String get pdfEncrypted => 'Envoyez le PDF sans mot de passe.';

  @override
  String get tooManyDocuments => 'Un bail peut avoir 20 documents au plus.';

  @override
  String get notSyncedYet =>
      'Ce n\'est pas encore sur le serveur. Attendez la synchronisation, puis réessayez.';

  @override
  String get tenantAlreadyLinked => 'Ce locataire utilise déjà l\'application.';

  @override
  String get alreadyTenant =>
      'Cette personne est déjà locataire de ce bailleur.';

  @override
  String get tenantContactTaken =>
      'Une de vos fiches de locataire a déjà ce téléphone ou cet e-mail. Choisissez plutôt cette fiche.';

  @override
  String get invitationCodeChoice => 'J\'ai un code d\'invitation';

  @override
  String get invitationCodeChoiceText =>
      'Votre bailleur vous a donné un code : rejoignez-le directement.';

  @override
  String get invitationCodeTitle => 'Rejoindre avec un code';

  @override
  String get invitationCodeIntro =>
      'Saisissez le code que votre bailleur vous a donné. Il fonctionne une fois, pendant 7 jours.';

  @override
  String get invitationCodeLabel => 'Code d\'invitation';

  @override
  String get invitationCodeLength => 'Le code compte 8 lettres et chiffres.';

  @override
  String get joinLandlord => 'Rejoindre';

  @override
  String get invitationInvalid =>
      'Ce code ne fonctionne pas. Vérifiez-le ou demandez-en un nouveau à votre bailleur.';

  @override
  String get invitationTooManyTries =>
      'Trop de codes erronés. Réessayez dans une heure.';

  @override
  String get noLeaseYet => 'Pas encore de bail';

  @override
  String get noLeaseYetText =>
      'Quand votre bailleur ajoutera votre bail, vous pourrez le lire et le confirmer ici.';

  @override
  String get youConfirmed => 'Vous avez confirmé ce bail';

  @override
  String get pleaseConfirm => 'À lire et confirmer';

  @override
  String get confirmLease => 'Confirmer le bail';

  @override
  String get confirmLeaseTitle => 'Confirmer ce bail ?';

  @override
  String confirmLeaseText(String landlord) {
    return 'Vous confirmez que ces conditions et documents sont ceux convenus avec $landlord.';
  }

  @override
  String get placeTitle => 'Logement';

  @override
  String get landlord => 'Bailleur';

  @override
  String get landmark => 'Point de repère';

  @override
  String get chargeRent => 'Loyer';

  @override
  String get chargeServiceCharge => 'Charges de service';

  @override
  String get chargeUtilities => 'Eau et électricité';

  @override
  String get chargeLateFee => 'Pénalité de retard';

  @override
  String get chargeOther => 'Autre';

  @override
  String get chargeOpeningBalance => 'Dû auparavant';

  @override
  String get chargeCredit => 'Jours rendus';

  @override
  String get paymentCash => 'Espèces';

  @override
  String get paymentBank => 'Banque';

  @override
  String get paymentMobileMoney => 'Mobile money';

  @override
  String get reversedBadge => 'Contrepassé';

  @override
  String get unpaidBadge => 'Impayé';

  @override
  String get reverseInvoiceTitle => 'Contrepasser ces frais ?';

  @override
  String get reversePaymentTitle => 'Contrepasser ce paiement ?';

  @override
  String billingReverseText(String amount) {
    return 'Une contrepassation de $amount, datée d\'aujourd\'hui, est enregistrée. L\'enregistrement reste, marqué comme contrepassé. Après 7 jours, seule l\'équipe de la plateforme peut le contrepasser.';
  }

  @override
  String get billingReverseReasonNeeded =>
      'Indiquez pourquoi ceci est contrepassé.';

  @override
  String get recordPayment => 'Enregistrer un paiement';

  @override
  String get paymentAmount => 'Montant payé';

  @override
  String stillOwedNow(String amount) {
    return 'Reste dû maintenant : $amount';
  }

  @override
  String get paidOn => 'Payé le';

  @override
  String get paidOnFuture => 'Cette date n\'est pas encore arrivée.';

  @override
  String get paidBy => 'Mode de paiement';

  @override
  String get paymentMethodNeeded => 'Choisissez comment il a été payé.';

  @override
  String get paymentReferenceOptional => 'Référence (facultatif)';

  @override
  String get paymentReferenceHelp =>
      'Par exemple l\'identifiant de la transaction mobile money ou la référence bancaire.';

  @override
  String get noteOptional => 'Note (facultatif)';

  @override
  String get leaseEndedShort => 'terminé';

  @override
  String get addCharge => 'Ajouter des frais';

  @override
  String get chargeKind => 'Pour quoi';

  @override
  String get openingBalanceHelp =>
      'Ce que le locataire devait déjà avant que vous utilisiez l\'application. Ce n\'est pas compté comme revenu de cette année.';

  @override
  String get chargeAmount => 'Montant';

  @override
  String get chargeDueDate => 'Échéance';

  @override
  String get chargeNote => 'Description';

  @override
  String get chargeNoteNeeded => 'Précisez à quoi correspondent ces frais.';

  @override
  String get paymentTitle => 'Paiement';

  @override
  String get paymentGone => 'Ce paiement n\'existe plus';

  @override
  String get receiptAfterSync => 'Reçu après la synchronisation';

  @override
  String get receiptTitle => 'Reçu';

  @override
  String get receiptNumber => 'Numéro';

  @override
  String get numberAfterSync => 'Numéro après la synchronisation';

  @override
  String get receivedFrom => 'Reçu de';

  @override
  String get paymentReference => 'Référence';

  @override
  String get note => 'Note';

  @override
  String get openReceipt => 'Ouvrir le reçu';

  @override
  String get shareReceipt => 'Partager';

  @override
  String get creditAfterPayment => 'Crédit après ce paiement';

  @override
  String get owedAfterPayment => 'Reste dû après ce paiement';

  @override
  String get billingNotStarted =>
      'Le loyer est facturé dès que ce bail arrive sur le serveur.';

  @override
  String billingStartsOn(String date) {
    return 'Le loyer est facturé à partir du $date, avant chaque échéance.';
  }

  @override
  String get chargesTitle => 'Frais';

  @override
  String get paymentsTitle => 'Paiements';

  @override
  String get showAll => 'Tout afficher';

  @override
  String lateSince(String date) {
    return 'En retard depuis le $date';
  }

  @override
  String get tenantCredit => 'Payé d\'avance';

  @override
  String get stillOwed => 'Reste dû';

  @override
  String dueOn(String date) {
    return 'Échéance le $date';
  }

  @override
  String paidOnDay(String date) {
    return 'Payé le $date';
  }

  @override
  String get lateFee => 'Pénalité de retard';

  @override
  String get lateFeeHelp =>
      'Seulement si votre bail en prévoit une. Elle s\'ajoute une fois à chaque frais encore impayé après les jours de grâce.';

  @override
  String get lateFeeNone => 'Aucune';

  @override
  String get lateFeeFixed => 'Un montant fixe';

  @override
  String get lateFeePercent => 'Un pourcentage de l\'impayé';

  @override
  String get lateFeeAmount => 'Montant de la pénalité';

  @override
  String get lateFeePercentOfUnpaid => 'Pourcentage de l\'impayé';

  @override
  String get lateFeePercentInvalid =>
      'Saisissez un pourcentage supérieur à 0, jusqu\'à 100.';

  @override
  String get lateFeeGraceDays => 'Jours de grâce';

  @override
  String get lateFeeGraceHelp =>
      'Jours après l\'échéance avant que la pénalité s\'ajoute.';

  @override
  String percentOfUnpaid(String percent) {
    return '$percent % de l\'impayé';
  }

  @override
  String lateFeeValue(String fee, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return '$fee après $_temp0';
  }

  @override
  String get billingTitle => 'Loyer et paiements';

  @override
  String get moneySummary => 'Au total';

  @override
  String get arrearsTitle => 'Locataires en retard';

  @override
  String arrearsDetail(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return '$amount en retard depuis $_temp0';
  }

  @override
  String get recentPayments => 'Paiements récents';

  @override
  String get noPaymentsYet => 'Aucun paiement pour l\'instant';

  @override
  String get noPaymentsYetText =>
      'Les paiements que vous enregistrez, en espèces, par banque ou par mobile money, apparaissent ici avec leurs reçus.';

  @override
  String get lateInAll => 'En retard';

  @override
  String get owedInAll => 'Reste dû';

  @override
  String get billingShow => 'Afficher';

  @override
  String billingUnpaid(int count) {
    return 'Impayés ($count)';
  }

  @override
  String billingPaid(int count) {
    return 'Payés ($count)';
  }

  @override
  String get billingNothingUnpaid => 'Plus rien à payer.';

  @override
  String get tenantNothingBilled =>
      'Votre propriétaire ne vous a encore rien facturé.';

  @override
  String leaseFrom(String date) {
    return 'Depuis le $date';
  }

  @override
  String nextCharge(String date) {
    return 'Prochains frais, échéance le $date';
  }

  @override
  String get seePayments => 'Voir les paiements';

  @override
  String get seeLease => 'Voir le bail';

  @override
  String get importTenants => 'Importer des locataires';

  @override
  String importIntro(int max) {
    return 'Ajoutez les locataires que vous avez déjà, avec leurs logements ou locaux, leurs baux, leurs cautions et ce qu\'ils doivent encore. Rien n\'est enregistré avant que vous ne vérifiiez les lignes et les importiez. Jusqu\'à $max lignes à la fois.';
  }

  @override
  String get importFromFile => 'Un tableur (CSV ou Excel)';

  @override
  String get importFromFileText =>
      'Enregistrez d\'abord un ancien fichier .xls en .xlsx ou en CSV.';

  @override
  String get importFromCamera => 'Photographier un registre';

  @override
  String get importFromGallery => 'Choisir des photos d\'un registre';

  @override
  String get importPhotosText =>
      'Les registres imprimés se lisent le mieux. L\'écriture à la main se lit souvent mal : vous saisissez alors ce que le téléphone n\'a pas pu lire.';

  @override
  String get importReading => 'Lecture du document…';

  @override
  String get importNeedsConnection => 'L\'importation nécessite une connexion.';

  @override
  String get importFileNotSupported =>
      'Ce fichier ne peut pas être lu. Enregistrez-le en .xlsx ou en CSV et réessayez.';

  @override
  String get importFileTooLarge =>
      'Ce fichier est trop volumineux : 5 Mo au maximum.';

  @override
  String get importNothingFound =>
      'Aucune ligne n\'a été trouvée dans ce document.';

  @override
  String importTooManyRows(int count, int max) {
    return 'Ce document a $count lignes. Importez-en jusqu\'à $max à la fois : divisez-le, par exemple un fichier par bâtiment.';
  }

  @override
  String get importColumnsTitle => 'Associer les colonnes';

  @override
  String get importColumnsHelp =>
      'Indiquez ce que contient chaque colonne. Les colonnes écartées ne sont pas importées.';

  @override
  String get importFirstRowHeadings => 'La première ligne contient les titres';

  @override
  String importColumn(int number) {
    return 'Colonne $number';
  }

  @override
  String importColumnSample(String values) {
    return 'Par exemple : $values';
  }

  @override
  String get importColumnHolds => 'Contient';

  @override
  String get importColumnLeaveOut => 'Écarter';

  @override
  String get importColumnsNeeded =>
      'Choisissez les colonnes avec le nom du locataire et le logement ou local.';

  @override
  String get importFieldBuildingAddress => 'Adresse du bâtiment';

  @override
  String get importFieldBalanceOwed => 'Dû avant (solde d\'ouverture)';

  @override
  String get importFieldBalanceDueDate => 'Dû depuis';

  @override
  String get importFieldDepositPaid => 'Caution versée';

  @override
  String get importFieldRentPeriod => 'Période du loyer';

  @override
  String get importFieldNotes => 'Notes';

  @override
  String get importReviewTitle => 'Vérifier l\'importation';

  @override
  String get importReviewHelp =>
      'Rien n\'est enregistré avant l\'importation. Ouvrez une ligne pour la corriger ou l\'écarter.';

  @override
  String get importDefaultsTitle => 'Pour les lignes qui ne le précisent pas';

  @override
  String get importDefaultBuilding => 'Bâtiment';

  @override
  String get importBuildingFromDocument => 'Comme dans le document';

  @override
  String get importNoDefault => 'Non défini';

  @override
  String get importCheck => 'Vérifier les lignes';

  @override
  String importChecking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '1 ligne',
    );
    return 'Vérification de $_temp0…';
  }

  @override
  String importSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '1 ligne',
    );
    return 'Importer $_temp0';
  }

  @override
  String get importSaving => 'Importation…';

  @override
  String importAllReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count lignes sont prêtes.',
      one: 'La ligne est prête.',
    );
    return '$_temp0';
  }

  @override
  String get importNoRowIncluded => 'Toutes les lignes sont écartées.';

  @override
  String get importNoLongerValid =>
      'Certaines lignes ne sont plus valides. Vérifiez à nouveau les lignes.';

  @override
  String get importConfirmUnsure =>
      'Ouvrez les lignes marquées « à vérifier », confirmez leurs valeurs, puis vérifiez à nouveau les lignes.';

  @override
  String get importRowReady => 'Prête';

  @override
  String importRowToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à corriger',
      one: '1 à corriger',
    );
    return '$_temp0';
  }

  @override
  String importRowToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à vérifier',
      one: '1 à vérifier',
    );
    return '$_temp0';
  }

  @override
  String get importRowNotChecked => 'Pas encore vérifiée';

  @override
  String get importRowLeftOut => 'Écartée';

  @override
  String importRowTitle(int number) {
    return 'Ligne $number';
  }

  @override
  String get importUnsureNote =>
      'Le téléphone n\'était pas sûr de cette valeur : vérifiez-la.';

  @override
  String get importUnreadableNote =>
      'Cette valeur ne peut pas être lue. Corrigez-la.';

  @override
  String get importCreditNote =>
      'Payé d\'avance : laissez ce champ vide et enregistrez un paiement après l\'importation.';

  @override
  String get importLeaveOut => 'Écarter cette ligne';

  @override
  String importSameTenantAs(int row) {
    return 'Même locataire qu\'à la ligne $row';
  }

  @override
  String importTenantExists(String name) {
    return '$name a déjà ce numéro de téléphone ou cet e-mail.';
  }

  @override
  String importLinkTenant(String name) {
    return 'Lier à $name';
  }

  @override
  String importLinkedTo(String name) {
    return 'Lié à $name';
  }

  @override
  String get importUnlinkTenant => 'Retirer le lien';

  @override
  String get importSeePhoto => 'Voir la photo';

  @override
  String get importDoneTitle => 'Importation terminée';

  @override
  String importDoneText(int tenants, int leases, int units, int buildings) {
    String _temp0 = intl.Intl.pluralLogic(
      tenants,
      locale: localeName,
      other: '$tenants locataires importés',
      one: '1 locataire importé',
    );
    String _temp1 = intl.Intl.pluralLogic(
      leases,
      locale: localeName,
      other: '$leases baux',
      one: '1 bail',
    );
    String _temp2 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units nouveaux logements ou locaux',
      one: '1 nouveau logement ou local',
    );
    String _temp3 = intl.Intl.pluralLogic(
      buildings,
      locale: localeName,
      other: '$buildings nouveaux bâtiments',
      one: '1 nouveau bâtiment',
    );
    return '$_temp0 et $_temp1, avec $_temp2 et $_temp3. Ils apparaissent sur ce téléphone après la prochaine synchronisation.';
  }

  @override
  String get navInbox => 'Notifications';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get inboxEmpty => 'Aucune notification pour l\'instant';

  @override
  String get inboxEmptyText =>
      'Les rappels, les paiements et les messages apparaissent ici.';

  @override
  String get inboxMarkAllRead => 'Tout marquer comme lu';

  @override
  String get inboxUnread => 'Non lu';

  @override
  String get pushCardTitle => 'Recevez les rappels de loyer et les reçus';

  @override
  String get pushCardText =>
      'Autorisez les notifications pour être averti des paiements, du loyer à payer et des messages, même quand l\'application est fermée.';

  @override
  String get pushAllow => 'Autoriser';

  @override
  String get pushNotNow => 'Plus tard';

  @override
  String get pushOffTitle => 'Les notifications sont désactivées';

  @override
  String get pushOffText =>
      'Vous manquerez les rappels de loyer et les confirmations de paiement.';

  @override
  String get pushTurnOn => 'Activer';

  @override
  String get pushStatusOn =>
      'Activées : les rappels et les paiements arrivent sur ce téléphone.';

  @override
  String get pushStatusOff =>
      'Désactivées : vous ne voyez les notifications qu\'en ouvrant l\'application.';

  @override
  String get pushStatusUnavailable =>
      'Ce téléphone ne peut pas recevoir de notifications : vous les voyez en ouvrant l\'application.';

  @override
  String get channelMoney => 'Paiements et montants à payer';

  @override
  String get channelMoneyText =>
      'Paiements enregistrés, montants à payer, cautions et contrepassations.';

  @override
  String get channelReminders => 'Rappels';

  @override
  String get channelRemindersText =>
      'Loyer à payer, loyer en retard et dates de bail.';

  @override
  String get channelActions => 'Actions à faire';

  @override
  String get channelActionsText => 'Demandes d\'adhésion et baux à confirmer.';

  @override
  String get channelAccount => 'Compte';

  @override
  String get channelAccountText =>
      'Votre accès, votre rôle et les modifications non enregistrées.';

  @override
  String get channelAnnouncements => 'Annonces';

  @override
  String get channelAnnouncementsText =>
      'Messages de votre propriétaire à votre immeuble.';

  @override
  String notifWho(String tenant, String place) {
    return '$tenant ($place)';
  }

  @override
  String get notifChargeIssued => 'Nouveau montant à payer';

  @override
  String notifChargeIssuedText(
    String charge,
    String amount,
    String place,
    String date,
  ) {
    return '$charge de $amount pour $place, à payer le $date.';
  }

  @override
  String get notifPaymentRecorded => 'Paiement enregistré';

  @override
  String notifPaymentRecordedText(String amount, String date, String place) {
    return '$amount payé le $date pour $place.';
  }

  @override
  String get notifReversed => 'Une écriture a été contrepassée';

  @override
  String notifReversedText(
    String record,
    String amount,
    String place,
    String reason,
  ) {
    return '$record de $amount pour $place a été contrepassé : $reason';
  }

  @override
  String get notifDeposit => 'Mise à jour de la caution';

  @override
  String notifDepositText(String entry, String amount, String place) {
    return '$entry : $amount pour $place.';
  }

  @override
  String get notifLeaseToConfirm => 'Veuillez confirmer votre bail';

  @override
  String notifLeaseToConfirmText(String place) {
    return 'Vérifiez les conditions de votre bail pour $place et confirmez-les.';
  }

  @override
  String get notifLeaseConfirmed => 'Bail confirmé';

  @override
  String notifLeaseConfirmedText(String tenant, String place) {
    return '$tenant a confirmé le bail pour $place.';
  }

  @override
  String get notifLeaseEnded => 'Bail terminé';

  @override
  String notifLeaseEndedText(String place, String date) {
    return 'Votre bail pour $place s\'est terminé le $date.';
  }

  @override
  String get notifJoinRequest => 'Nouvelle demande d\'adhésion';

  @override
  String notifJoinRequestText(String name) {
    return '$name demande à être ajouté comme locataire.';
  }

  @override
  String notifJoinRequestMessage(String name, String message) {
    return '$name demande à être ajouté comme locataire : $message';
  }

  @override
  String get notifJoinAccepted => 'Demande acceptée';

  @override
  String notifJoinAcceptedText(String organisation) {
    return '$organisation a accepté votre demande.';
  }

  @override
  String get notifJoinDeclined => 'Demande refusée';

  @override
  String notifJoinDeclinedText(String organisation) {
    return '$organisation a refusé votre demande.';
  }

  @override
  String get notifLandlordApproved => 'Votre compte propriétaire est approuvé';

  @override
  String get notifLandlordApprovedText =>
      'Vous pouvez maintenant ajouter vos biens et vos locataires.';

  @override
  String get notifLandlordRefused => 'Demande de compte propriétaire refusée';

  @override
  String notifLandlordRefusedText(String reason) {
    return 'Raison : $reason';
  }

  @override
  String notifMemberAdded(String organisation) {
    return 'Ajouté à $organisation';
  }

  @override
  String get notifRoleChanged => 'Votre rôle a changé';

  @override
  String notifRoleText(String organisation, String role) {
    return 'Votre rôle chez $organisation : $role.';
  }

  @override
  String get notifRentDue => 'Loyer à payer aujourd\'hui';

  @override
  String notifRentDueText(String amount, String place) {
    return '$amount est à payer aujourd\'hui pour $place.';
  }

  @override
  String get notifRentLate => 'Loyer en retard';

  @override
  String notifRentLateText(String amount, String place, String date) {
    return '$amount pour $place est impayé depuis le $date.';
  }

  @override
  String get notifTenantLate => 'Un locataire est en retard';

  @override
  String get notifTenantReminded => 'Locataire relancé';

  @override
  String notifTenantRemindedText(String amount, String place, String date) {
    return 'Relancé : $amount pour $place, impayé depuis le $date.';
  }

  @override
  String get notifLeaseEnding => 'Bail bientôt terminé';

  @override
  String notifLeaseEndingText(String place, String date) {
    return 'Le bail de $place se termine le $date.';
  }

  @override
  String get notifNoticeDeadline => 'Date limite de préavis proche';

  @override
  String notifNoticeDeadlineText(String place, String date) {
    return 'Dernier jour pour donner le préavis pour $place : $date.';
  }

  @override
  String notifAnnouncementFrom(String sender) {
    return 'De $sender';
  }

  @override
  String get notifChangeRefused => 'Modification non enregistrée';

  @override
  String notifChangeRefusedText(String record) {
    return 'Votre modification hors ligne de $record n\'a pas été enregistrée : quelqu\'un l\'a modifié après vous.';
  }

  @override
  String get notifSomeRecord => 'un élément';

  @override
  String get notifYouEntered => 'Ce que vous aviez saisi';

  @override
  String get notifFieldName => 'Nom';

  @override
  String get notifFieldEndedOn => 'Terminé le';

  @override
  String get notifApplyAgain => 'Appliquer à nouveau';

  @override
  String get notifAppliedAgain =>
      'Renvoyé. La modification apparaît après la synchronisation.';

  @override
  String get notifRefusedGone =>
      'Ce que vous aviez saisi n\'est plus conservé (50 jours sont passés).';

  @override
  String get notifUnknown => 'Nouvelle notification';

  @override
  String get notifUnknownText => 'Mettez l\'application à jour pour la voir.';

  @override
  String get notifOpen => 'Ouvrir';

  @override
  String get announceNew => 'Nouvelle annonce';

  @override
  String get announceTo => 'Envoyer à';

  @override
  String get announceAllBuildings => 'Tous les immeubles';

  @override
  String get announceTitleField => 'Titre';

  @override
  String get announceBody => 'Message';

  @override
  String get announceSend => 'Envoyer';

  @override
  String announceConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyer à $count locataires ?',
      one: 'Envoyer à 1 locataire ?',
    );
    return '$_temp0';
  }

  @override
  String get announceConfirmText =>
      'Les locataires qui ont l\'application et un bail en cours la reçoivent. Elle ne peut plus être modifiée une fois envoyée.';

  @override
  String get announceNobody =>
      'Aucun locataire à cet endroit n\'a encore l\'application avec un bail en cours.';

  @override
  String get announceSent => 'Annonce envoyée';

  @override
  String get announceSentList => 'Annonces envoyées';

  @override
  String announceSentTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'À $count locataires',
      one: 'À 1 locataire',
    );
    return '$_temp0';
  }

  @override
  String get announceNoneSent => 'Aucune annonce envoyée pour l\'instant';

  @override
  String get announceNeedsConnection =>
      'L\'envoi d\'une annonce nécessite une connexion.';

  @override
  String get navRepairs => 'Réparations';

  @override
  String get repairCategoryWater => 'Eau et plomberie';

  @override
  String get repairCategoryElectricity => 'Électricité';

  @override
  String get repairCategoryAppliances => 'Appareils';

  @override
  String get repairCategoryOpenings => 'Portes, fenêtres et serrures';

  @override
  String get repairCategoryStructure => 'Murs, toit et sols';

  @override
  String get repairCategoryPests => 'Nuisibles';

  @override
  String get repairCategoryCleaning => 'Propreté et déchets';

  @override
  String get repairCategorySecurity => 'Sécurité';

  @override
  String get repairCategoryOther => 'Autre';

  @override
  String get repairUrgencyEmergency => 'Urgence';

  @override
  String get repairUrgencyEmergencyHint =>
      'Danger, inondation, pas d\'eau ni d\'électricité, ou le logement ne ferme plus.';

  @override
  String get repairUrgencyUrgent => 'Urgent';

  @override
  String get repairUrgencyUrgentHint =>
      'À réparer dans les jours qui viennent.';

  @override
  String get repairUrgencyNormal => 'Normal';

  @override
  String get repairUrgencyNormalHint => 'Peut attendre un moment pratique.';

  @override
  String get repairStatusReported => 'Signalée';

  @override
  String get repairStatusAssigned => 'Attribuée';

  @override
  String get repairStatusInProgress => 'En cours';

  @override
  String get repairStatusDone => 'Terminée';

  @override
  String get repairStatusConfirmed => 'Confirmée';

  @override
  String get repairStatusCancelled => 'Annulée';

  @override
  String repairsOpen(int count) {
    return 'En cours ($count)';
  }

  @override
  String repairsClosed(int count) {
    return 'Terminées ($count)';
  }

  @override
  String get repairsEmptyTitle => 'Aucune réparation';

  @override
  String get repairsEmptyText =>
      'Les problèmes signalés par les locataires, le personnel ou vous apparaissent ici.';

  @override
  String get myRepairsEmptyText =>
      'Signalez un problème chez vous et suivez-le ici.';

  @override
  String get repairsNoneClosed => 'Aucune réparation terminée pour l\'instant.';

  @override
  String get repairReport => 'Signaler un problème';

  @override
  String get repairCommonAreas => 'Parties communes';

  @override
  String repairReportedBy(String name, String date) {
    return 'Signalée par $name le $date';
  }

  @override
  String get repairFieldWhere => 'Où';

  @override
  String get repairFieldCategory => 'De quoi il s\'agit';

  @override
  String get repairFieldUrgency => 'Urgence';

  @override
  String get repairFieldDescription => 'Ce qui ne va pas';

  @override
  String get repairFieldDescriptionHint =>
      'Par exemple : le robinet de la cuisine fuit sans arrêt.';

  @override
  String get repairDescriptionNeeded => 'Dites ce qui ne va pas.';

  @override
  String get repairFieldMayEnter =>
      'Quelqu\'un peut entrer en l\'absence du locataire';

  @override
  String get repairFieldMayEnterMine => 'Quelqu\'un peut entrer en mon absence';

  @override
  String get repairFieldVisitTimes =>
      'Meilleur moment pour passer (facultatif)';

  @override
  String get repairFieldVisitTimesHint => 'Par exemple : en semaine après 17 h';

  @override
  String get repairEditTitle => 'Modifier les détails';

  @override
  String get repairMayEnterNo => 'Seulement quand le locataire est là';

  @override
  String get repairAssignedTo => 'Attribuée à';

  @override
  String get repairNotAssigned => 'Pas encore attribuée';

  @override
  String get repairWorkerPhone => 'Téléphone';

  @override
  String get repairPhotosProblem => 'Photos du problème';

  @override
  String get repairPhotosWork => 'Photos du travail fait';

  @override
  String get repairHistory => 'Historique';

  @override
  String get repairActionAssign => 'Attribuer';

  @override
  String get repairActionStart => 'Commencer le travail';

  @override
  String get repairActionDone => 'Marquer comme terminée';

  @override
  String get repairActionConfirm => 'C\'est réparé';

  @override
  String get repairActionNotFixed => 'Pas réparé';

  @override
  String get repairActionCancel => 'Annuler la réparation';

  @override
  String get repairActionNote => 'Ajouter une note';

  @override
  String repairHistoryReported(String name) {
    return 'Signalée par $name';
  }

  @override
  String repairHistoryChanged(String name) {
    return '$name a modifié les détails';
  }

  @override
  String repairHistoryAssigned(String name, String assignee) {
    return '$name l\'a attribuée à $assignee';
  }

  @override
  String repairHistoryStarted(String name) {
    return '$name a commencé le travail';
  }

  @override
  String repairHistoryDone(String name) {
    return '$name l\'a marquée comme terminée';
  }

  @override
  String repairHistoryConfirmed(String name) {
    return '$name a confirmé que c\'est réparé';
  }

  @override
  String repairHistoryNotFixed(String name) {
    return '$name a dit que ce n\'est pas réparé';
  }

  @override
  String repairHistoryCancelled(String name) {
    return '$name l\'a annulée';
  }

  @override
  String repairHistoryNote(String name) {
    return '$name a ajouté une note';
  }

  @override
  String get repairYou => 'Vous';

  @override
  String repairRating(int rating) {
    return 'Note : $rating sur 5';
  }

  @override
  String get repairWhy => 'Dites pourquoi';

  @override
  String get repairWhyNeeded => 'Dites pourquoi.';

  @override
  String get repairDoneNote => 'Ce qui a été fait (facultatif)';

  @override
  String get repairAssignTitle => 'Qui répare ?';

  @override
  String get repairAssignMember => 'Quelqu\'un de votre équipe';

  @override
  String get repairAssignWorker => 'Quelqu\'un de l\'extérieur';

  @override
  String get repairWorkerName => 'Nom';

  @override
  String get repairWorkerNameNeeded => 'Indiquez son nom.';

  @override
  String get repairWorkerPhoneOptional => 'Téléphone (facultatif)';

  @override
  String get repairChooseMember => 'Choisissez une personne.';

  @override
  String get repairConfirmTitle => 'Est-ce réparé ?';

  @override
  String get repairRateLabel =>
      'Comment s\'est passé le travail ? (facultatif)';

  @override
  String repairStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étoiles',
      one: '1 étoile',
    );
    return '$_temp0';
  }

  @override
  String get repairCommentOptional => 'Commentaire (facultatif)';

  @override
  String get repairCancelTitle => 'Annuler cette réparation ?';

  @override
  String get repairNotFixedTitle => 'Qu\'est-ce qui ne va toujours pas ?';

  @override
  String get repairDoneTitle => 'Marquer la réparation comme terminée ?';

  @override
  String get repairCosts => 'Coûts';

  @override
  String get repairCostsTotal => 'Total';

  @override
  String get repairCostRecord => 'Enregistrer un coût';

  @override
  String get repairCostTitle => 'Coût de réparation';

  @override
  String get repairCostPaidTo => 'Payé à (facultatif)';

  @override
  String get repairCostReverseTitle => 'Contrepasser ce coût ?';

  @override
  String get repairCostsNone => 'Aucun coût enregistré.';

  @override
  String tenantHomeRepairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réparations en cours',
      one: '1 réparation en cours',
    );
    return '$_temp0';
  }

  @override
  String get repairTenantDoneHint =>
      'Le travail est marqué comme terminé. Est-ce réparé ?';

  @override
  String get channelRepairs => 'Réparations';

  @override
  String get channelRepairsText =>
      'Les demandes de réparation et leur avancement.';

  @override
  String get notifRepairReported => 'Nouvelle demande de réparation';

  @override
  String get notifRepairEmergency => 'Demande de réparation urgente';

  @override
  String notifRepairReportedText(String category, String place, String name) {
    return '$category à $place, signalé par $name.';
  }

  @override
  String notifRepairLoggedText(String category, String place) {
    return 'Votre bailleur a enregistré une réparation pour vous : $category à $place.';
  }

  @override
  String get notifRepairChanged => 'Détails de la réparation modifiés';

  @override
  String notifRepairChangedText(String category, String place, String name) {
    return '$category à $place : $name a modifié les détails.';
  }

  @override
  String get notifRepairAssigned => 'Réparation qui vous est attribuée';

  @override
  String notifRepairPlaceText(String category, String place) {
    return '$category à $place.';
  }

  @override
  String get notifRepairMoved => 'Réparation confiée à quelqu\'un d\'autre';

  @override
  String notifRepairMovedText(String category, String place, String assignee) {
    return '$category à $place est maintenant confiée à $assignee.';
  }

  @override
  String get notifRepairTenantAssigned => 'Votre réparation a été attribuée';

  @override
  String notifRepairTenantAssignedText(
    String assignee,
    String category,
    String place,
  ) {
    return '$assignee s\'occupe de : $category à $place.';
  }

  @override
  String get notifRepairStarted => 'Travaux de réparation commencés';

  @override
  String get notifRepairDone => 'Réparation marquée comme terminée';

  @override
  String notifRepairDoneByText(String category, String place, String name) {
    return '$category à $place, par $name.';
  }

  @override
  String get notifRepairDoneTenant => 'Réparation terminée : est-ce réparé ?';

  @override
  String notifRepairDoneTenantText(String category, String place) {
    return '$category à $place. Confirmez, ou dites que ce n\'est pas réparé.';
  }

  @override
  String get notifRepairConfirmed => 'Réparation confirmée';

  @override
  String notifRepairConfirmedText(String category, String place) {
    return '$category à $place : le locataire a confirmé que c\'est réparé.';
  }

  @override
  String get notifRepairNotFixed => 'Réparation non résolue';

  @override
  String notifRepairNoteText(String category, String place, String note) {
    return '$category à $place : $note';
  }

  @override
  String get notifRepairCancelled => 'Réparation annulée';

  @override
  String get notifRepairNote => 'Nouvelle note sur une réparation';

  @override
  String get notifRepairPhotos => 'Nouvelles photos d\'une réparation';

  @override
  String notifRepairPhotosText(String name, String category, String place) {
    return '$name a ajouté des photos : $category à $place.';
  }

  @override
  String get notifRepairRefused =>
      'Votre action sur une réparation n\'a pas été enregistrée';

  @override
  String notifRepairRefusedText(
    String category,
    String place,
    String status,
    String action,
  ) {
    return '$category à $place est maintenant « $status » : « $action », fait hors connexion, n\'a pas été enregistré.';
  }

  @override
  String get notifExpenseRecorded => 'Dépense enregistrée';

  @override
  String notifExpenseRecordedText(
    String amount,
    String category,
    String place,
  ) {
    return '$amount payé pour $category à $place.';
  }

  @override
  String get repairFieldBuilding => 'Bâtiment';

  @override
  String get repairSend => 'Envoyer';

  @override
  String get repairDetails => 'Détails';

  @override
  String get repairGone => 'Cette réparation n\'est plus là.';

  @override
  String get repairAccess => 'Accès';

  @override
  String get repairSeeAll => 'Voir les réparations';

  @override
  String get channelTasks => 'Tâches';

  @override
  String get channelTasksText =>
      'Les tâches qui vous sont confiées, faites ou à faire.';

  @override
  String get notifMemberInvited => 'Vous avez une invitation';

  @override
  String notifMemberInvitedText(String organisation, String role) {
    return '$organisation vous invite à rejoindre l\'équipe en tant que $role. Répondez dans les Paramètres.';
  }

  @override
  String get notifMemberJoined => 'Nouveau membre de l\'équipe';

  @override
  String notifMemberJoinedText(String name, String role) {
    return '$name a rejoint l\'équipe en tant que $role.';
  }

  @override
  String get notifBuildingsChanged => 'Vos bâtiments ont changé';

  @override
  String notifBuildingsChangedText(String organisation) {
    return '$organisation a changé les bâtiments où vous travaillez.';
  }

  @override
  String get notifTaskAssigned => 'Nouvelle tâche';

  @override
  String notifTaskAssignedText(String name, String title, String place) {
    return '$name vous a confié une tâche : $title ($place).';
  }

  @override
  String get notifTaskChanged => 'Tâche modifiée';

  @override
  String notifTaskChangedText(String name, String title, String place) {
    return '$name a modifié $title ($place).';
  }

  @override
  String get notifTaskDone => 'Tâche terminée';

  @override
  String notifTaskDoneText(String name, String title, String place) {
    return '$name a terminé $title ($place).';
  }

  @override
  String get notifTaskReopened => 'Tâche rouverte';

  @override
  String notifTaskReopenedText(String name, String title, String place) {
    return '$name a rouvert $title ($place).';
  }

  @override
  String get notifTaskCancelled => 'Tâche annulée';

  @override
  String notifTaskCancelledText(String name, String title, String place) {
    return '$name a annulé $title ($place).';
  }

  @override
  String get notifTaskDue => 'Tâche à faire aujourd\'hui';

  @override
  String notifTaskDueText(String title, String place) {
    return '$title ($place) est à faire aujourd\'hui.';
  }

  @override
  String get notifTaskOverdue => 'Tâche en retard';

  @override
  String notifTaskOverdueText(String title, String place, String date) {
    return '$title ($place) était à faire le $date.';
  }

  @override
  String get navMyWork => 'Mon travail';

  @override
  String get tasksGive => 'Confier une tâche';

  @override
  String tasksOpen(int count) {
    return 'Ouvertes ($count)';
  }

  @override
  String tasksClosed(int count) {
    return 'Closes ($count)';
  }

  @override
  String get tasksEmptyTitle => 'Aucune tâche pour l\'instant';

  @override
  String get tasksEmptyText =>
      'Confiez des tâches à votre équipe, avec une date et des photos du travail.';

  @override
  String get tasksNoneClosed => 'Aucune tâche close';

  @override
  String get taskEditTitle => 'Modifier la tâche';

  @override
  String get taskFieldTitle => 'Ce qu\'il faut faire';

  @override
  String get taskFieldDetails => 'Détails (facultatif)';

  @override
  String get taskFieldAssignee => 'Confiée à';

  @override
  String get taskFieldDue => 'À faire avant le (facultatif)';

  @override
  String get taskFieldPhotoNeeded => 'Une photo du travail est demandée';

  @override
  String get taskFieldGivenBy => 'Confiée par';

  @override
  String get taskStatusOpen => 'Ouverte';

  @override
  String get taskStatusDone => 'Terminée';

  @override
  String get taskStatusCancelled => 'Annulée';

  @override
  String taskDueOn(String date) {
    return 'À faire le $date';
  }

  @override
  String get taskOverdue => 'En retard';

  @override
  String get taskActionDone => 'Marquer comme faite';

  @override
  String get taskActionReopen => 'Rouvrir';

  @override
  String get taskActionCancel => 'Annuler la tâche';

  @override
  String get taskReopenTitle => 'Rouvrir la tâche ?';

  @override
  String get taskCancelTitle => 'Annuler la tâche ?';

  @override
  String get taskPhotoFirst => 'Ajoutez d\'abord une photo du travail.';

  @override
  String get taskPhotosTitle => 'Photos du travail';

  @override
  String get taskGone => 'Cette tâche n\'est plus là.';

  @override
  String taskHistoryCreated(String name, String assignee) {
    return '$name l\'a confiée à $assignee';
  }

  @override
  String taskHistoryChanged(String name) {
    return '$name a modifié les détails';
  }

  @override
  String taskHistoryDone(String name) {
    return '$name l\'a marquée comme faite';
  }

  @override
  String taskHistoryReopened(String name) {
    return '$name l\'a rouverte';
  }

  @override
  String taskHistoryCancelled(String name) {
    return '$name l\'a annulée';
  }

  @override
  String myWorkTasks(int count) {
    return 'Tâches ($count)';
  }

  @override
  String myWorkRepairs(int count) {
    return 'Réparations ($count)';
  }

  @override
  String get myWorkEmpty => 'Rien à faire pour l\'instant.';

  @override
  String get teamTitle => 'Équipe';

  @override
  String get teamInvite => 'Inviter';

  @override
  String get teamInvitations => 'Invitations';

  @override
  String teamInvitationPending(String date) {
    return 'En attente jusqu\'au $date';
  }

  @override
  String get teamInvitationExpired => 'Expirée';

  @override
  String get teamInvitationDeclined => 'Refusée';

  @override
  String get teamCancelInvitation => 'Annuler l\'invitation';

  @override
  String teamBuildingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bâtiments',
      one: '1 bâtiment',
      zero: 'Aucun bâtiment',
    );
    return '$_temp0';
  }

  @override
  String get inviteMemberTitle => 'Inviter quelqu\'un';

  @override
  String get inviteContact => 'Numéro de téléphone ou e-mail';

  @override
  String get inviteContactHint =>
      'La personne accepte après s\'être connectée avec.';

  @override
  String get inviteRole => 'Rôle';

  @override
  String get inviteJobTitle => 'Poste (facultatif)';

  @override
  String get inviteBuildings => 'Bâtiments où la personne travaille';

  @override
  String get inviteSend => 'Envoyer l\'invitation';

  @override
  String inviteSent(String contact) {
    return 'Invitation envoyée. Demandez-lui d\'ouvrir l\'application et de se connecter avec $contact.';
  }

  @override
  String get jobCaretaker => 'Gardien';

  @override
  String get jobSecurity => 'Sécurité';

  @override
  String get jobCleaner => 'Agent d\'entretien';

  @override
  String get jobAccountant => 'Comptable';

  @override
  String get jobOther => 'Autre';

  @override
  String get memberNoBuildings =>
      'Aucun bâtiment pour l\'instant : la personne ne voit que ses tâches et réparations.';

  @override
  String get memberGone => 'Cette personne ne fait plus partie de l\'équipe.';

  @override
  String get memberRemove => 'Retirer de l\'équipe';

  @override
  String memberRemoveTitle(String name) {
    return 'Retirer $name de l\'équipe ?';
  }

  @override
  String myInvitationTitle(String organisation) {
    return 'Invitation de $organisation';
  }

  @override
  String myInvitationText(String name, String role) {
    return '$name vous invite à rejoindre l\'équipe en tant que $role.';
  }

  @override
  String get myInvitationAccept => 'Accepter';

  @override
  String get myInvitationDecline => 'Refuser';

  @override
  String get navExpenses => 'Dépenses';

  @override
  String get allBuildings => 'Tous les bâtiments';

  @override
  String get allCategories => 'Toutes les catégories';

  @override
  String get periodLabel => 'Période';

  @override
  String get periodThisMonth => 'Ce mois-ci';

  @override
  String get periodLastMonth => 'Le mois dernier';

  @override
  String get periodLastThreeMonths => 'Les 3 derniers mois';

  @override
  String get periodThisYear => 'Cette année';

  @override
  String get periodChoose => 'Choisir les dates';

  @override
  String get periodTooLong => 'Choisissez une période d\'un an au plus.';

  @override
  String get unitLet => 'Loué';

  @override
  String get dashboardDueThisMonth => 'À payer ce mois-ci';

  @override
  String dashboardPaidOf(String amount) {
    return '$amount déjà payés';
  }

  @override
  String dashboardReceived(String amount) {
    return 'Reçu ce mois-ci : $amount';
  }

  @override
  String get dashboardOccupancy => 'Unités louées';

  @override
  String dashboardLetOf(int let, int total) {
    return '$let sur $total';
  }

  @override
  String get dashboardNoBuildings => 'Aucun bâtiment pour l\'instant';

  @override
  String get dashboardNoBuildingsText =>
      'Ajoutez vos bâtiments dans Biens pour voir ici vos loyers et vos unités.';

  @override
  String get dashboardNothingNeedsAttention => 'Rien à traiter';

  @override
  String attentionRepairUnassigned(String urgency) {
    return '$urgency · personne n\'est encore désigné';
  }

  @override
  String attentionTaskOverdue(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'En retard de $days jours',
      one: 'En retard d\'1 jour',
    );
    return '$_temp0, prévu le $date';
  }

  @override
  String get attentionJoinRequest => 'Demande à devenir locataire';

  @override
  String get moneyPaidOutThisMonth => 'Dépensé ce mois-ci';

  @override
  String get moneyPaidOutInAll => 'Total des dépenses';

  @override
  String get seeExpenses => 'Voir les dépenses';

  @override
  String get recordExpense => 'Enregistrer une dépense';

  @override
  String get expenseCategory => 'Catégorie';

  @override
  String get expenseCategoryNeeded => 'Choisissez une catégorie.';

  @override
  String get expenseCategoryRepairs => 'Réparations';

  @override
  String get expenseCategoryStaff => 'Salaires du personnel';

  @override
  String get expenseCategoryCleaning => 'Nettoyage';

  @override
  String get expenseCategorySecurity => 'Sécurité';

  @override
  String get expenseCategoryUtilities => 'Eau et électricité';

  @override
  String get expenseCategoryInsurance => 'Assurance';

  @override
  String get expenseCategoryTaxesAndFees => 'Impôts et frais';

  @override
  String get expenseCategoryOther => 'Autre';

  @override
  String get expenseBuilding => 'Bâtiment';

  @override
  String get expenseUnit => 'Unité';

  @override
  String get expenseWholeBuilding => 'Tout le bâtiment';

  @override
  String get expenseDetails => 'Détails';

  @override
  String get expensePaidTo => 'Payé à';

  @override
  String get expenseNote => 'Note';

  @override
  String get expenseSeeRepair => 'Voir la réparation';

  @override
  String get expenseReceiptPhotos => 'Photos du reçu';

  @override
  String get expenseNoReceipt => 'Aucune photo du reçu.';

  @override
  String get expenseGone => 'Cette dépense n\'est plus là.';

  @override
  String get noExpensesYet => 'Aucune dépense pour l\'instant';

  @override
  String get noExpensesYetText =>
      'Enregistrez ce que vous payez pour vos bâtiments : réparations, salaires, nettoyage et plus.';

  @override
  String get noExpensesFound => 'Aucune dépense pour ce choix';

  @override
  String get reportCharged => 'Facturé';

  @override
  String get reportChargedTotal => 'Revenus facturés';

  @override
  String get reportChargedNote =>
      'Les montants comptent le jour de leur émission, moins les jours rendus et les contrepassations. Les cautions sont détenues, pas gagnées : seules les retenues conservées comptent. Les montants dus auparavant sont exclus.';

  @override
  String get reportDepositDeductions => 'Retenues sur caution conservées';

  @override
  String get reportMoneyInOut => 'Entrées et sorties';

  @override
  String get reportReceived => 'Reçu des locataires';

  @override
  String get reportPaidOut => 'Dépensé';

  @override
  String get reportNet => 'Reçu moins dépensé';

  @override
  String get reportNothing => 'Rien de facturé pendant cette période.';

  @override
  String get statementTitle => 'Relevé';

  @override
  String get statementText =>
      'La même période et le même bâtiment en PDF : le solde de chaque locataire, les revenus, les dépenses et le net.';

  @override
  String get statementOpen => 'Ouvrir le relevé';

  @override
  String get statementShare => 'Partager';

  @override
  String get updateAppTitle => 'Mettez à jour l\'application';

  @override
  String get updateAppMessage =>
      'Cette version de l\'application est trop ancienne pour continuer à fonctionner. Mettez-la à jour depuis la boutique d\'applications. Ce que vous avez modifié sans connexion reste sur ce téléphone et sera envoyé après la mise à jour.';

  @override
  String get updateAppOpenStore => 'Ouvrir la boutique';

  @override
  String get updateAppCheckAgain => 'Vérifier à nouveau';

  @override
  String get navFailures => 'Failures';

  @override
  String get navAppVersions => 'App versions';

  @override
  String get navLandlordApprovals => 'Landlord approvals';

  @override
  String get navTeam => 'Team';

  @override
  String get consoleSignInTitle => 'Platform console sign-in';

  @override
  String get consoleSignInIntro =>
      'Your phone number or email and your password. A code is then sent to the same phone or email.';

  @override
  String get consolePhoneOrEmail => 'Phone number or email';

  @override
  String get consolePassword => 'Password';

  @override
  String get consoleNoPasswordYet => 'First sign-in, or a new password?';

  @override
  String get consoleWrongPassword =>
      'The phone number, email or password is wrong.';

  @override
  String get consoleTooManyTries =>
      'Too many wrong passwords. Wait, then try again.';

  @override
  String get consolePasswordSetupTitle => 'Choose a password';

  @override
  String get consolePasswordSetupIntro =>
      'Your phone number or email. A code is sent to it if it belongs to a team member who has no password yet.';

  @override
  String consolePasswordSetupCodeSent(String destination) {
    return 'If $destination belongs to a team member without a password, a 6-digit code was sent to it. Type it here with the password you choose.';
  }

  @override
  String get consoleNewPassword => 'New password';

  @override
  String get consolePasswordAgain => 'The same password again';

  @override
  String get consolePasswordsDiffer => 'The two passwords are different.';

  @override
  String consolePasswordRule(int count) {
    return 'At least $count characters.';
  }

  @override
  String get consoleChoosePassword => 'Choose this password';

  @override
  String get consoleCurrentPassword => 'Current password';

  @override
  String get consoleChangePassword => 'Change password';

  @override
  String get consolePasswordChanged =>
      'Password changed. Your other sessions have ended.';

  @override
  String get consoleLoadMore => 'Load more';

  @override
  String get consoleAccount => 'Account';

  @override
  String get consoleAccounts => 'Accounts';

  @override
  String get consoleLandlords => 'Landlords';

  @override
  String get consoleOrganisations => 'Organisations';

  @override
  String get consoleBuildings => 'Buildings';

  @override
  String get consoleUnits => 'Units';

  @override
  String get consoleUnitsLet => 'Units let';

  @override
  String get consoleTenants => 'Tenant records';

  @override
  String get consoleActivePeople => 'People active (30 days)';

  @override
  String consoleActiveRecently(String today, String week) {
    return '$today today, $week in the last 7 days';
  }

  @override
  String get consoleGrowth => 'Growth, month by month';

  @override
  String get consoleGrowthShows => 'Show';

  @override
  String get consoleSignUps => 'Sign-ups';

  @override
  String get consoleActiveCountedDaily =>
      'People active are counted each night, from the first night the platform kept the count.';

  @override
  String get consolePlatformEarnings => 'Platform earnings';

  @override
  String get consolePlatformFees => 'Platform fees';

  @override
  String get consoleSubscriptions => 'Subscriptions';

  @override
  String get consoleStartsWithPayments => 'Starts with online payments';

  @override
  String get consoleInAppPayments => 'Payments made in the app';

  @override
  String get consoleRentRecorded => 'Rent recorded, month by month';

  @override
  String get consoleNothingRecorded => 'Nothing recorded';

  @override
  String consoleLandlordsRecording(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count landlords recorded payments',
      one: '1 landlord recorded payments',
    );
    return '$_temp0';
  }

  @override
  String get consoleErrorStatus => 'Showing';

  @override
  String get consoleErrorsOpen => 'Open';

  @override
  String get consoleErrorsResolved => 'Resolved';

  @override
  String get consoleErrorSource => 'From';

  @override
  String get consoleAllSources => 'All';

  @override
  String get consoleSourceServer => 'Server';

  @override
  String get consoleSourceAndroid => 'Android';

  @override
  String get consoleSourceIos => 'iOS';

  @override
  String get consoleSourceWeb => 'Web console';

  @override
  String get consoleNoOpenErrors => 'No open errors';

  @override
  String get consoleNoErrors => 'No errors';

  @override
  String consoleLastSeen(String when) {
    return 'Last seen $when';
  }

  @override
  String get consoleCameBack => 'Came back';

  @override
  String get consoleLatestOccurrences => 'Latest occurrences';

  @override
  String get consoleMarkResolved => 'Mark resolved';

  @override
  String get consoleReopen => 'Open again';

  @override
  String get consoleWhere => 'Where';

  @override
  String get consoleOccurrences => 'Occurrences';

  @override
  String get consoleFirstSeen => 'First seen';

  @override
  String get consoleLastSeenLabel => 'Last seen';

  @override
  String get consoleResolved => 'Resolved';

  @override
  String consoleRequestId(String id) {
    return 'Request $id';
  }

  @override
  String get consoleRequestIdLabel => 'Request ID';

  @override
  String get consolePeriod => 'Period';

  @override
  String get consoleLastDay => 'Last 24 hours';

  @override
  String get consoleLastWeek => 'Last 7 days';

  @override
  String get consoleRequests => 'Requests';

  @override
  String get consoleServerErrors => 'Server errors';

  @override
  String get consoleDatabaseSize => 'Database size';

  @override
  String get consoleDatabaseConnections => 'Database connections';

  @override
  String get consoleEndpoints => 'Endpoints, where the most time went first';

  @override
  String get consoleEndpoint => 'Endpoint';

  @override
  String get consoleAverage => 'Average';

  @override
  String get consoleMedian => 'Median';

  @override
  String get consoleP95 => '95%';

  @override
  String get consoleSlowest => 'Slowest';

  @override
  String get consoleOverFiveSeconds => 'over 5 s';

  @override
  String get consoleNoRequests => 'No requests in this period.';

  @override
  String get consoleLargestTables => 'Largest tables';

  @override
  String get consoleSlowRequests => 'Slow requests';

  @override
  String get consoleNoSlowRequests => 'No slow requests';

  @override
  String get consoleJobs => 'Scheduled jobs';

  @override
  String get consoleLate => 'Late';

  @override
  String get consoleFailed => 'Failed';

  @override
  String get consoleRunning => 'Running';

  @override
  String get consoleOk => 'OK';

  @override
  String get consoleNeverRan => 'Never ran';

  @override
  String consoleLastStarted(String when) {
    return 'Last started $when';
  }

  @override
  String consoleFailuresInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Failed $count times in a row',
      one: 'Failed once',
    );
    return '$_temp0';
  }

  @override
  String get consoleBackups => 'Backups';

  @override
  String get consoleNoBackupRecorded => 'No backup recorded yet.';

  @override
  String get consoleLastBackup => 'Last backup';

  @override
  String get consoleBackupResult => 'Result';

  @override
  String get consoleSize => 'Size';

  @override
  String get consoleNote => 'Note';

  @override
  String consoleUndeliveredNotifications(int days) {
    return 'Notifications not delivered (last $days days)';
  }

  @override
  String get consoleTooOldToSend => 'Too old to send';

  @override
  String get consoleNoDevice => 'No device';

  @override
  String get consoleRefusedChanges => 'Refused offline changes';

  @override
  String get consoleSeeAll => 'See all';

  @override
  String get consoleLast30Days => 'Last 30 days';

  @override
  String get consoleServer => 'Server';

  @override
  String get consoleDiskFree => 'Disk free';

  @override
  String get consoleMemoryAvailable => 'Memory available';

  @override
  String get consoleLoad => 'Load (1, 5, 15 minutes)';

  @override
  String get consoleUptime => 'Running for';

  @override
  String consoleDaysHours(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String get consoleNotOnThisSystem => 'Not available on this system';

  @override
  String get consoleNoRefusedChanges => 'No refused changes';

  @override
  String consoleTyped(String name) {
    return 'What $name typed';
  }

  @override
  String get consoleServerHad => 'What the server had then';

  @override
  String get consoleSetMinimum => 'Set the minimum';

  @override
  String get consoleMinimumVersion => 'Minimum version';

  @override
  String consoleMinimumSet(String version, String day) {
    return '$version, since $day';
  }

  @override
  String get consoleNoMinimum => 'None';

  @override
  String get consoleNewestBuild => 'Newest build in use';

  @override
  String consoleWeekOf(String day) {
    return 'Week of $day';
  }

  @override
  String consoleDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices',
      one: '1 device',
    );
    return '$_temp0';
  }

  @override
  String get consoleVersionsInUse => 'Versions in use';

  @override
  String get consoleNotCountedYet =>
      'Not counted yet: the count runs every Monday morning.';

  @override
  String get consoleVersionNotReported => 'Version not reported yet';

  @override
  String consoleMinimumFor(String platform) {
    return 'Minimum version for $platform';
  }

  @override
  String get consoleMinimumWarning =>
      'Apps older than this build stop working and ask to be updated. What their users changed offline stays on their phones until they update.';

  @override
  String get consoleBuildNumber => 'Build number';

  @override
  String get consoleNoBuildReported =>
      'No device has reported its version yet.';

  @override
  String consoleNewestBuildIs(int build) {
    return 'The newest build in use is $build.';
  }

  @override
  String get consoleAboveNewest =>
      'No device has reached this build yet: it would stop every phone.';

  @override
  String get consoleVersionName => 'Version name, as people see it';

  @override
  String get consoleRemoveMinimum => 'Remove the minimum';

  @override
  String get consoleWaiting => 'Waiting';

  @override
  String get consoleApproved => 'Approved';

  @override
  String get consoleRejected => 'Rejected';

  @override
  String get consoleWithdrawn => 'Withdrawn';

  @override
  String get consoleApprove => 'Approve';

  @override
  String get consoleReject => 'Reject';

  @override
  String consoleApproveTitle(String organisation) {
    return 'Approve $organisation?';
  }

  @override
  String get consoleApproveMessage =>
      'This creates the landlord\'s organisation and opens their landlord portal.';

  @override
  String consoleRejectTitle(String organisation) {
    return 'Reject $organisation?';
  }

  @override
  String get consoleRejectReason => 'Why (the applicant sees this)';

  @override
  String consoleUnitsInArea(int count, String area) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units',
      one: '1 unit',
    );
    return '$_temp0 in $area';
  }

  @override
  String consoleAskedOn(String when) {
    return 'Asked $when';
  }

  @override
  String get consoleRegisteredByTeam => 'Registered by the platform team';

  @override
  String consoleReviewed(String when, String who) {
    return 'Reviewed $when by $who';
  }

  @override
  String get consoleRegisterLandlord => 'Register a landlord';

  @override
  String get consoleShowing => 'Showing';

  @override
  String get consoleNoneWaiting => 'No request is waiting';

  @override
  String get consoleNoApplications => 'No requests with this status';

  @override
  String get consoleRegisterIntro =>
      'Registers the landlord and approves them at once. Their account is made when the phone number or email is new.';

  @override
  String get consoleFullName => 'Full name';

  @override
  String get consoleOrganisationName => 'Organisation name';

  @override
  String get consoleUnitCount => 'About how many units';

  @override
  String get consoleArea => 'Where their properties are';

  @override
  String get consoleRegister => 'Register';

  @override
  String get consoleSearchLabel => 'Search';

  @override
  String get consoleSearchHelp =>
      'People by name, or by their full phone number or email; buildings by name or address; payments by receipt number or reference; charges by number.';

  @override
  String get consoleNothingFound => 'Nothing found';

  @override
  String get consolePeople => 'People';

  @override
  String get consolePayments => 'Payments';

  @override
  String get consoleCharges => 'Charges';

  @override
  String consoleJoined(String day) {
    return 'Joined $day';
  }

  @override
  String get consoleDeleted => 'Deleted';

  @override
  String get consoleSuspended => 'Suspended';

  @override
  String get consolePlatformTeam => 'Platform team';

  @override
  String get consoleReversed => 'Reversed';

  @override
  String get consolePerson => 'Person';

  @override
  String get consoleShowContact => 'Show';

  @override
  String get consoleAccountStatus => 'Status';

  @override
  String get consoleActive => 'Active';

  @override
  String consoleDeletionAsked(String day) {
    return 'Deletion asked on $day';
  }

  @override
  String get consoleJoinedLabel => 'Joined';

  @override
  String get consoleLastSignIn => 'Last sign-in';

  @override
  String get consoleNever => 'Never';

  @override
  String get consoleRoles => 'Where they work or rent';

  @override
  String consoleLandlordRequest(String name) {
    return 'Landlord request: $name';
  }

  @override
  String get consoleNoRoles => 'Not a landlord, tenant or staff member.';

  @override
  String get consoleDevicesTitle => 'Signed-in devices';

  @override
  String consoleLastUsed(String when) {
    return 'Last used $when';
  }

  @override
  String get consoleNoDevices => 'No signed-in device.';

  @override
  String get consoleBuilding => 'Building';

  @override
  String get consoleAddress => 'Address';

  @override
  String get consoleLandmark => 'Landmark';

  @override
  String get consoleExpenses => 'Expenses';

  @override
  String get consoleNoneYet => 'None yet';

  @override
  String get consoleLease => 'Lease';

  @override
  String get consoleOrganisation => 'Organisation';

  @override
  String get consoleRent => 'Rent';

  @override
  String consoleRentEvery(String amount, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$amount every $months months',
      one: '$amount a month',
    );
    return '$_temp0';
  }

  @override
  String get consoleStarts => 'Starts';

  @override
  String get consoleEnds => 'Ends';

  @override
  String get consoleDepositEntries => 'Deposit entries';

  @override
  String get consolePayment => 'Payment';

  @override
  String get consoleCharge => 'Charge';

  @override
  String get consolePaidOn => 'Paid on';

  @override
  String get consoleDueOn => 'Due on';

  @override
  String get consoleOpen => 'Open';

  @override
  String consoleSince(String day) {
    return 'since $day';
  }

  @override
  String get consoleReverse => 'Reverse';

  @override
  String get consoleReverseTitle => 'Reverse this record?';

  @override
  String get consoleReverseReason => 'Why (the people involved are told)';

  @override
  String consoleReversedOn(String day, String reason) {
    return 'Reversed on $day: $reason';
  }

  @override
  String get consoleAction => 'Action';

  @override
  String get consoleAllActions => 'All actions';

  @override
  String get consoleOnOrAfter => 'From';

  @override
  String get consoleOnOrBefore => 'To';

  @override
  String get consoleNothingLogged => 'Nothing logged';

  @override
  String get consoleThePlatform => 'The platform';

  @override
  String get consoleWhen => 'When';

  @override
  String get consoleWho => 'Who';

  @override
  String get consoleRecord => 'Record';

  @override
  String get consoleAmount => 'Amount';

  @override
  String get consoleAddressIp => 'Internet address';

  @override
  String get consoleOwner => 'Owner';

  @override
  String get consoleSupport => 'Support';

  @override
  String get consoleFoundingOwner => 'Founding owner';

  @override
  String get consoleNoPasswordYetShort => 'No password yet';

  @override
  String consoleLastSignedIn(String when) {
    return 'Last signed in $when';
  }

  @override
  String get consoleNeverSignedIn => 'Never signed in';

  @override
  String get consoleAddMember => 'Add a member';

  @override
  String get consoleAddMemberIntro =>
      'They sign in with this phone number or email: at their first sign-in, a code proves it is theirs and they choose a password. An account that works in or rents from an organisation cannot join the team.';

  @override
  String get consoleRole => 'Role';

  @override
  String get consoleOwnerCan =>
      'Owners do everything, including reversing money records and setting the minimum app version.';

  @override
  String get consoleSupportCan =>
      'Support members see every page, approve landlords, resolve errors and show contacts, but cannot reverse money records or set the minimum app version.';

  @override
  String get consoleMakeOwner => 'Make an owner';

  @override
  String get consoleMakeSupport => 'Make support';

  @override
  String get consoleResetSignIn => 'Reset sign-in';

  @override
  String consoleResetSignInMessage(String name) {
    return '$name\'s sessions end, and a new password is chosen at the next sign-in, after a code.';
  }

  @override
  String get consoleRemoveFromTeam => 'Remove from the team';

  @override
  String consoleRemoveMessage(String name) {
    return '$name can no longer sign in to the console. The account itself stays.';
  }
}

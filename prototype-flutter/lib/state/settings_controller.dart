import 'package:flutter/material.dart';

/// Mode d'apparence choisi dans Paramètres > Apparence.
enum AppThemeMode { system, light, dark }

/// Préférences du compte, en mémoire. Notifie l'UI à chaque changement pour
/// un effet immédiat (thème, taille du texte, interrupteurs, langue…).
class SettingsController extends ChangeNotifier {
  // --- Apparence ---
  AppThemeMode themeMode = AppThemeMode.system;
  double textScale = 1.0;
  bool reduceMotion = false;

  // --- Notifications ---
  bool notifPush = true;
  bool notifEmail = true;
  bool notifSms = false;
  bool notifReminders = true;
  bool notifNewsletter = false;

  // --- Confidentialité ---
  bool privateProfile = false;
  bool activityStatus = true;
  bool searchableEmail = true;
  bool searchablePhone = false;
  bool dataSharing = false;

  // --- Sécurité ---
  bool twoFactor = true;
  bool loginAlerts = true;
  bool biometric = false;
  bool saveLogin = true;

  // --- Compte ---
  String contactPhone = '+33 6 12 34 56 78';
  String language = 'fr';

  void setThemeMode(AppThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  void setTextScale(double value) {
    textScale = value;
    notifyListeners();
  }

  void setLanguage(String code) {
    language = code;
    notifyListeners();
  }

  void setContactPhone(String value) {
    contactPhone = value;
    notifyListeners();
  }

  /// Bascule générique pilotée par les interrupteurs des sous-écrans.
  void setFlag(String key, bool value) {
    switch (key) {
      case 'reduceMotion':
        reduceMotion = value;
      case 'notifPush':
        notifPush = value;
      case 'notifEmail':
        notifEmail = value;
      case 'notifSms':
        notifSms = value;
      case 'notifReminders':
        notifReminders = value;
      case 'notifNewsletter':
        notifNewsletter = value;
      case 'privateProfile':
        privateProfile = value;
      case 'activityStatus':
        activityStatus = value;
      case 'searchableEmail':
        searchableEmail = value;
      case 'searchablePhone':
        searchablePhone = value;
      case 'dataSharing':
        dataSharing = value;
      case 'twoFactor':
        twoFactor = value;
      case 'loginAlerts':
        loginAlerts = value;
      case 'biometric':
        biometric = value;
      case 'saveLogin':
        saveLogin = value;
    }
    notifyListeners();
  }

  bool flag(String key) => switch (key) {
        'reduceMotion' => reduceMotion,
        'notifPush' => notifPush,
        'notifEmail' => notifEmail,
        'notifSms' => notifSms,
        'notifReminders' => notifReminders,
        'notifNewsletter' => notifNewsletter,
        'privateProfile' => privateProfile,
        'activityStatus' => activityStatus,
        'searchableEmail' => searchableEmail,
        'searchablePhone' => searchablePhone,
        'dataSharing' => dataSharing,
        'twoFactor' => twoFactor,
        'loginAlerts' => loginAlerts,
        'biometric' => biometric,
        'saveLogin' => saveLogin,
        _ => false,
      };

  /// Résout le mode système vers la luminosité effective.
  ThemeMode get materialThemeMode => switch (themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      };
}

/// Diffuse le [SettingsController] à tout l'arbre ; rebuild à chaque notify.
class SettingsScope extends InheritedNotifier<SettingsController> {
  const SettingsScope({
    super.key,
    required SettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static SettingsController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'SettingsScope manquant au-dessus de ce widget.');
    return scope!.notifier!;
  }
}

import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';

/// Moyens d'entrée proposés à l'utilisateur.
enum AuthMethod { email, google, apple }

/// Utilisateur connecté. Les données viennent d'une session en mémoire :
/// aucun appel réseau, aucun identifiant réel.
class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    required this.method,
    this.username = '',
  });

  final String name;
  final String email;
  final AuthMethod method;
  final String username;

  String get initials {
    final List<String> parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'C';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts[1].characters.first)
        .toUpperCase();
  }

  /// Prénom affiché dans les écrans.
  String get firstName =>
      name.trim().split(RegExp(r'\s+')).first.replaceAll('-', ' ');

  String get lastName {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    return parts.length > 1 ? parts.skip(1).join(' ') : '';
  }

  AuthUser copyWith({String? name, String? email, String? username}) =>
      AuthUser(
        name: name ?? this.name,
        email: email ?? this.email,
        method: method,
        username: username ?? this.username,
      );
}

class _StoredPassword {
  const _StoredPassword(this.salt, this.hash, this.iterations);

  final String salt;
  final String hash;
  final int iterations;
}

class _Attempt {
  int failures = 0;
  DateTime? lockedUntil;
}

/// Session factice du prototype : comptes en mémoire, mots de passe dérivés
/// avec PBKDF2-SHA256 et sel aléatoire, limitation des tentatives. Cette
/// protection ne remplace pas une authentification serveur en production.
class AuthController extends ChangeNotifier {
  AuthController({
    AuthUser? session,
    DateTime Function()? clock,
    String? demoPassword,
  })  : _user = session,
        _now = clock ?? DateTime.now,
        demoPassword = demoPassword ?? _passwordFromBuild {
    if (hasDemoAccount) {
      _credentials[demoEmail] = _hashPassword(this.demoPassword);
      _names[demoEmail] = 'Léo Martin';
      _knownEmails.add(demoEmail);
    }
    if (session != null) {
      _knownEmails.add(session.email);
      _names[session.email] = session.name;
      if (session.username.isNotEmpty) {
        _usernames[session.email] = session.username;
      }
    }
  }

  /// Compte de démonstration pré-existant. Aucun mot de passe n'est écrit dans le
  /// dépôt : il est fourni à la compilation
  /// (`flutter run --dart-define=CC_DEMO_PASSWORD=...`), comme pour l'app web, ou
  /// passé au constructeur. Sans cette valeur, le prototype n'a aucun compte pré-rempli.
  static const String demoEmail = 'demo@citeconnect.fr';

  static const String _passwordFromBuild =
      String.fromEnvironment('CC_DEMO_PASSWORD');

  final String demoPassword;

  bool get hasDemoAccount => demoPassword.isNotEmpty;

  static const int _iterations = 120000;
  static const int _maxAttempts = 5;
  static const Duration _lockDuration = Duration(seconds: 30);
  static const String _dummySalt = 'citeconnect-demo-salt';

  final Map<String, _StoredPassword> _credentials = {};
  final Map<String, String> _names = {};
  final Map<String, String> _usernames = {};
  final Set<String> _knownEmails = {};
  final Map<String, _Attempt> _attempts = {};
  final math.Random _random = math.Random.secure();
  final DateTime Function() _now;

  AuthUser? _user;
  bool _busy = false;
  String? _error;

  AuthUser? get user => _user;
  bool get isSignedIn => _user != null;
  bool get isBusy => _busy;
  String? get error => _error;

  static final RegExp _emailPattern =
      RegExp(r'^[\w.\-+]+@[\w\-]+\.[\w\-.]{2,}$');
  static final RegExp _usernamePattern = RegExp(r'^[a-z0-9._-]+$');

  static String? validateEmail(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Saisissez votre e-mail.';
    if (!_emailPattern.hasMatch(v)) return 'Adresse e-mail invalide.';
    return null;
  }

  static String? validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Saisissez votre mot de passe.';
    return null;
  }

  static String? validateNewPassword(String? value) {
    final String v = value ?? '';
    if (v.length < 8) return '8 caractères minimum.';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'[0-9]').hasMatch(v)) {
      return 'Ajoutez au moins une lettre et un chiffre.';
    }
    return null;
  }

  static String? validateName(String? value) {
    if ((value ?? '').trim().length < 2) return 'Indiquez votre nom complet.';
    return null;
  }

  static String normalizeUsername(String value) =>
      value.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();

  static String? validateUsername(String? value) {
    final String v = normalizeUsername(value ?? '');
    if (v.isEmpty) return null;
    if (v.length < 3) return '3 caractères minimum.';
    if (v.length > 30) return '30 caractères maximum.';
    if (!_usernamePattern.hasMatch(v)) {
      return 'Utilisez des lettres, chiffres, . _ ou -.';
    }
    return null;
  }

  String? validateEmailChange(String value) {
    final String? formatError = validateEmail(value);
    if (formatError != null) return formatError;
    final String mail = value.trim().toLowerCase();
    if (mail == _user?.email) return null;
    if (_knownEmails.contains(mail)) {
      return 'Cette adresse e-mail est déjà utilisée.';
    }
    return null;
  }

  String? validateUsernameChange(String value) {
    final String? formatError = validateUsername(value);
    if (formatError != null) return formatError;
    final String username = normalizeUsername(value);
    if (username.isEmpty || username == _user?.username) return null;
    final taken = _usernames.entries.any(
      (entry) => entry.key != _user?.email && entry.value == username,
    );
    return taken ? 'Ce nom d’utilisateur est déjà utilisé.' : null;
  }

  /// Connexion e-mail / mot de passe.
  Future<bool> signIn({required String email, required String password}) async {
    if (_busy) return false;
    final String mail = email.trim().toLowerCase();
    if (_isLocked(mail)) {
      _fail(_lockedMessage());
      return false;
    }

    await _simulate();
    final _StoredPassword? credential = _credentials[mail];
    final String derived = _derivePassword(
      password,
      credential?.salt ?? _dummySalt,
      credential?.iterations ?? _iterations,
    );
    final bool ok =
        credential != null && _constantTimeEquals(derived, credential.hash);
    if (!ok) {
      _recordFailure(mail);
      _fail(_isLocked(mail)
          ? _lockedMessage()
          : 'Compte ou mot de passe incorrect.');
      return false;
    }

    _attempts.remove(mail);
    _user = AuthUser(
      name: _names[mail] ?? 'CiteConnect',
      email: mail,
      username: _usernames[mail] ?? '',
      method: AuthMethod.email,
    );
    _busy = false;
    _error = null;
    notifyListeners();
    return true;
  }

  /// Création d'un compte puis connexion immédiate.
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_busy) return false;
    final String mail = email.trim().toLowerCase();
    final String? emailError = validateEmail(mail);
    final String? passwordError = validateNewPassword(password);
    final String? nameError = validateName(name);
    if (emailError != null || passwordError != null || nameError != null) {
      _fail(emailError ?? passwordError ?? nameError!);
      return false;
    }
    if (_knownEmails.contains(mail)) {
      await _simulate();
      _fail('Un compte existe déjà avec cette adresse. Connectez-vous.');
      return false;
    }

    await _simulate();
    _credentials[mail] = _hashPassword(password);
    _names[mail] = name.trim();
    _knownEmails.add(mail);
    _user = AuthUser(name: name.trim(), email: mail, method: AuthMethod.email);
    _busy = false;
    _error = null;
    notifyListeners();
    return true;
  }

  /// Connexion via un fournisseur tiers : le prototype crée une session
  /// locale correspondante, sans réel consentement OAuth.
  Future<bool> signInWith(AuthMethod method) async {
    if (method == AuthMethod.email || _busy) return false;
    await _simulate();
    final String domain =
        method == AuthMethod.google ? 'gmail.com' : 'icloud.com';
    final String email = 'leo.martin@$domain';
    _knownEmails.add(email);
    _names[email] = 'Léo Martin';
    _user = AuthUser(name: 'Léo Martin', email: email, method: method);
    _busy = false;
    _error = null;
    notifyListeners();
    return true;
  }

  /// Renvoie une réponse uniforme pour ne pas révéler l'existence d'un compte.
  Future<bool> requestReset(String email) async {
    await _simulate();
    return true;
  }

  bool updateEmail(String value) {
    final AuthUser? current = _user;
    if (current == null) return false;
    final String? error = validateEmailChange(value);
    if (error != null) {
      _fail(error);
      return false;
    }
    final String mail = value.trim().toLowerCase();
    if (mail == current.email) return true;

    final _StoredPassword? credential = _credentials.remove(current.email);
    if (credential != null) _credentials[mail] = credential;
    _names[mail] = _names.remove(current.email) ?? current.name;
    final String? username = _usernames.remove(current.email);
    if (username != null) _usernames[mail] = username;
    _knownEmails.remove(current.email);
    _knownEmails.add(mail);
    _attempts.remove(current.email);
    _user = current.copyWith(email: mail);
    _error = null;
    notifyListeners();
    return true;
  }

  bool updateUsername(String value) {
    final AuthUser? current = _user;
    if (current == null) return false;
    final String? error = validateUsernameChange(value);
    if (error != null) {
      _fail(error);
      return false;
    }
    final String username = normalizeUsername(value);
    if (username == current.username) return true;
    if (username.isEmpty) {
      _usernames.remove(current.email);
    } else {
      _usernames[current.email] = username;
    }
    _user = current.copyWith(username: username);
    _error = null;
    notifyListeners();
    return true;
  }

  bool updateName(String value) {
    final AuthUser? current = _user;
    if (current == null) return false;
    final String? error = validateName(value);
    if (error != null) {
      _fail(error);
      return false;
    }
    final String name = value.trim();
    _names[current.email] = name;
    _user = current.copyWith(name: name);
    _error = null;
    notifyListeners();
    return true;
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final AuthUser? current = _user;
    if (current == null || current.method != AuthMethod.email) {
      _fail('Connectez-vous avec votre e-mail pour définir un mot de passe.');
      return false;
    }
    final String mail = current.email;
    if (_isLocked(mail)) {
      _fail(_lockedMessage());
      return false;
    }
    final String? passwordError = validateNewPassword(newPassword);
    if (passwordError != null) {
      _fail(passwordError);
      return false;
    }

    await _simulate();
    final _StoredPassword? credential = _credentials[mail];
    final String derived = _derivePassword(
      currentPassword,
      credential?.salt ?? _dummySalt,
      credential?.iterations ?? _iterations,
    );
    if (credential == null || !_constantTimeEquals(derived, credential.hash)) {
      _recordFailure(mail);
      _fail(_isLocked(mail)
          ? _lockedMessage()
          : 'Mot de passe actuel incorrect.');
      return false;
    }

    _credentials[mail] = _hashPassword(newPassword);
    _attempts.remove(mail);
    _busy = false;
    _error = null;
    notifyListeners();
    return true;
  }

  void startBusy() {
    _busy = true;
    _error = null;
    notifyListeners();
  }

  void signOut() {
    _user = null;
    _busy = false;
    _error = null;
    notifyListeners();
  }

  bool _isLocked(String email) {
    final _Attempt? attempt = _attempts[email];
    final DateTime? until = attempt?.lockedUntil;
    if (until == null) return false;
    if (until.isAfter(_now())) return true;
    _attempts.remove(email);
    return false;
  }

  void _recordFailure(String email) {
    final _Attempt attempt = _attempts.putIfAbsent(email, _Attempt.new);
    attempt.failures++;
    if (attempt.failures >= _maxAttempts) {
      attempt.lockedUntil = _now().add(_lockDuration);
    }
  }

  String _lockedMessage() => 'Trop de tentatives. Réessayez dans 30 secondes.';

  Future<void> _simulate() async {
    _busy = true;
    _error = null;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }

  void _fail(String message) {
    _busy = false;
    _error = message;
    notifyListeners();
  }

  _StoredPassword _hashPassword(String password) {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    final salt = base64Url.encode(bytes).replaceAll('=', '');
    return _StoredPassword(
        salt, _derivePassword(password, salt, _iterations), _iterations);
  }

  static String _derivePassword(String password, String salt, int iterations) {
    final passwordBytes = utf8.encode(password);
    final saltBytes = utf8.encode(salt);
    final hmac = Hmac(sha256, passwordBytes);
    final output = <int>[];
    const blockCount = 2;

    for (var block = 1; block <= blockCount; block++) {
      var u = hmac.convert(<int>[
        ...saltBytes,
        (block >> 24) & 0xff,
        (block >> 16) & 0xff,
        (block >> 8) & 0xff,
        block & 0xff,
      ]).bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      output.addAll(t);
    }
    return base64Url.encode(output).replaceAll('=', '');
  }

  static bool _constantTimeEquals(String a, String b) {
    final ba = utf8.encode(a);
    final bb = utf8.encode(b);
    var diff = ba.length ^ bb.length;
    final length = math.max(ba.length, bb.length);
    for (var i = 0; i < length; i++) {
      diff |= (i < ba.length ? ba[i] : 0) ^ (i < bb.length ? bb[i] : 0);
    }
    return diff == 0;
  }
}

/// Diffuse la session dans l'arbre de widgets.
class AuthScope extends InheritedNotifier<AuthController> {
  const AuthScope({
    super.key,
    required AuthController controller,
    required super.child,
  }) : super(notifier: controller);

  static AuthController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope manquant au-dessus de ce widget.');
    return scope!.notifier!;
  }
}

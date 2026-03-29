import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null, 'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false) ? locale.languageCode : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;
      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null, 'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  String get appTitle => Intl.message('Smart Bank', name: 'appTitle');
  String get login => Intl.message('Login', name: 'login');
  String get register => Intl.message('Register', name: 'register');
  String get username => Intl.message('Username', name: 'username');
  String get password => Intl.message('Password', name: 'password');
  String get confirmPassword => Intl.message('Confirm Password', name: 'confirmPassword');
  String get email => Intl.message('Email', name: 'email');
  String get fullName => Intl.message('Full Name', name: 'fullName');
  String get initialBalance => Intl.message('Initial Balance', name: 'initialBalance');
  String get currency => Intl.message('Currency', name: 'currency');
  String get rememberMe => Intl.message('Remember me', name: 'rememberMe');
  String get forgotPassword => Intl.message('Forgot password?', name: 'forgotPassword');
  String get createAccount => Intl.message('Create Account', name: 'createAccount');
  String get logout => Intl.message('Logout', name: 'logout');
  String get settings => Intl.message('Settings', name: 'settings');
  String get profile => Intl.message('Profile', name: 'profile');
  String get dashboard => Intl.message('Dashboard', name: 'dashboard');
  String get balance => Intl.message('Balance', name: 'balance');
  String get deposit => Intl.message('Deposit', name: 'deposit');
  String get withdraw => Intl.message('Withdraw', name: 'withdraw');
  String get transfer => Intl.message('Transfer', name: 'transfer');
  String get transactions => Intl.message('Transactions', name: 'transactions');
  String get noTransactions => Intl.message('No transactions', name: 'noTransactions');
  String get amount => Intl.message('Amount', name: 'amount');
  String get date => Intl.message('Date', name: 'date');
  String get type => Intl.message('Type', name: 'type');
  String get fromAccount => Intl.message('From account', name: 'fromAccount');
  String get toAccount => Intl.message('To account', name: 'toAccount');
  String get confirm => Intl.message('Confirm', name: 'confirm');
  String get cancel => Intl.message('Cancel', name: 'cancel');
  String get success => Intl.message('Success', name: 'success');
  String get error => Intl.message('Error', name: 'error');
  String get loading => Intl.message('Loading...', name: 'loading');
  String get fieldRequired => Intl.message('Field is required', name: 'fieldRequired');
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}

Future<void> initializeMessages(String localeName) async {
  // Manual initialization for English and Arabic
}
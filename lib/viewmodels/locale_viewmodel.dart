import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/budget_repository.dart';
import 'auth_viewmodel.dart';

// sync account language and keep a separate guest preference
class LocaleViewModel extends ChangeNotifier {
  LocaleViewModel(this._auth, this._repositoryFor) {
    _auth.addListener(_accountChanged);
    _accountChanged();
  }

  static const _key = 'interface_language';
  final AuthViewModel _auth;
  final BudgetRepository Function(String) _repositoryFor;
  StreamSubscription<String?>? _subscription;
  BudgetRepository? _repository;
  String? _userId;
  String? _guestCode;
  String? _accountCode;
  String? _pendingCode;
  int _generation = 0;
  bool _disposed = false;
  bool saveFailed = false;

  bool get saving => _pendingCode != null;
  Locale? get locale {
    final code = _pendingCode ?? _accountCode ?? _guestCode;
    return code == null ? null : Locale(code);
  }

  // ignore cloud events and saves after the account changes
  void _accountChanged() {
    final userId = _auth.state.account?.id;
    if (userId == _userId) return;
    _userId = userId;
    final generation = ++_generation;
    unawaited(_subscription?.cancel());
    _accountCode = null;
    _pendingCode = null;
    saveFailed = false;
    _repository = userId == null ? null : _repositoryFor(userId);
    _subscription = _repository?.watchLanguage().listen(
      (code) {
        if (_disposed || generation != _generation) return;
        _accountCode = code == 'en' || code == 'zh' ? code : null;
        notifyListeners();
      },
      onError: (Object error) {
        // retain the last known language if the cloud is unavailable
      },
    );
    notifyListeners();
  }

  // restore the saved language when the app starts
  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final code = preferences.getString(_key);
    if (_disposed) return;
    if (code == 'en' || code == 'zh') _guestCode ??= code;
    notifyListeners();
  }

  // update the app first and then save the choice
  Future<void> select(Locale locale) async {
    final code = locale.languageCode;
    if (_disposed || saving || (code != 'en' && code != 'zh')) return;
    final repository = _repository;
    final generation = _generation;
    saveFailed = false;
    _pendingCode = code;
    notifyListeners();
    try {
      if (repository != null) {
        await repository.saveLanguage(code);
        if (!_disposed && generation == _generation) _accountCode = code;
      } else {
        final preferences = await SharedPreferences.getInstance();
        if (!await preferences.setString(_key, code)) {
          throw StateError('Could not save language');
        }
        if (!_disposed) _guestCode = code;
      }
    } catch (_) {
      if (!_disposed && generation == _generation) saveFailed = true;
    } finally {
      if (!_disposed && generation == _generation) {
        _pendingCode = null;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_accountChanged);
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}

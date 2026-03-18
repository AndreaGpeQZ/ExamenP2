import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  User? _user;
  bool _initialized = false;
  bool _loading = false;
  String? _error;
  String? _notice;
  StreamSubscription<AuthState>? _authSub;

  User? get user => _user;
  bool get initialized => _initialized;
  bool get loading => _loading;
  String? get error => _error;
  String? get notice => _notice;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _user = _supabase.auth.currentUser;
    _initialized = true;

    _authSub = _supabase.auth.onAuthStateChange.listen((state) {
      _user = state.session?.user;
      notifyListeners();
    });
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    _notice = null;
    notifyListeners();

    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
      return true;
    } on AuthException catch (e) {
      _error = _mapAuthError(e.message);
      return false;
    } catch (_) {
      _error = 'Error inesperado al iniciar sesión.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    _error = null;
    _notice = null;
    notifyListeners();

    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );

      if (response.session == null) {
        _notice = 'Revisa tu correo para confirmar la cuenta y después inicia sesión.';
      }

      return true;
    } on AuthException catch (e) {
      _error = _mapAuthError(e.message);
      return false;
    } catch (_) {
      _error = 'Error inesperado al registrar la cuenta.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _error = null;
    _notice = null;
    notifyListeners();
    await _supabase.auth.signOut();
  }

  void clearMessages() {
    _error = null;
    _notice = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String _mapAuthError(String message) {
    final lower = message.toLowerCase();

    if (lower.contains('invalid login credentials')) {
      return 'Correo o contraseña incorrectos.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Debes confirmar tu correo antes de iniciar sesión.';
    }
    if (lower.contains('user already registered')) {
      return 'Ese correo ya está registrado.';
    }
    if (lower.contains('password should be at least')) {
      return 'La contraseña es muy débil (mínimo 6 caracteres).';
    }
    if (lower.contains('unable to validate email address')) {
      return 'El correo electrónico no es válido.';
    }
    if (lower.contains('network')) {
      return 'Sin conexión a internet. Verifica tu red.';
    }

    return 'Error de autenticación: $message';
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

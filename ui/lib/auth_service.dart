import 'dart:developer';

import 'package:oidc/oidc.dart';
import 'package:oidc_default_store/oidc_default_store.dart';

final _redirectUri = Uri.parse('dev.hasali.tress://auth/callback');

class AuthService {
  final OidcUserManager _manager;

  AuthService._({required Uri issuerUri, required String clientId})
    : _manager = OidcUserManager.lazy(
        discoveryDocumentUri: OidcUtils.getOpenIdConfigWellKnownUri(issuerUri),
        clientCredentials: OidcClientAuthentication.none(clientId: clientId),
        store: OidcDefaultStore(),
        settings: OidcUserManagerSettings(
          redirectUri: _redirectUri,
          scope: ['openid', 'profile'],
          supportOfflineAuth: true,
        ),
      );

  static Future<AuthService> init({
    required Uri issuerUri,
    required String clientId,
  }) async {
    final service = AuthService._(issuerUri: issuerUri, clientId: clientId);
    await service._manager.init();
    return service;
  }

  bool get isAuthenticated => _manager.currentUser != null;

  Future<String?> getAccessToken({bool forceRefresh = false}) async {
    try {
      return await _manager.getAccessToken(forceRefresh: forceRefresh);
    } catch (e, st) {
      log(
        'Failed to get access token',
        name: 'tress.auth',
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }

  Stream<OidcUser?> get userChanges => _manager.userChanges();

  Future<void> login() async {
    await _manager.loginAuthorizationCodeFlow();
  }

  Future<void> logout() async {
    await _manager.logout();
  }
}

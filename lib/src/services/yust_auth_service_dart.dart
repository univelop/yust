import 'dart:async';
import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:googleapis/iamcredentials/v1.dart';
import 'package:googleapis/identitytoolkit/v1.dart';
import 'package:googleapis_auth/googleapis_auth.dart'
    show ServiceAccountCredentials;
import 'package:http/http.dart';
import 'package:uuid/uuid.dart';

import '../models/yust_filter.dart';
import '../models/yust_user.dart';
import '../util/yust_exception.dart';
import '../yust.dart';
import 'yust_auth_service_shared.dart';

/// Handles auth request for Firebase Auth.
class YustAuthService {
  final IdentityToolkitApi _api;
  final Yust _yust;
  final ServiceAccountCredentials? _credentials;

  /// The Firebase Auth ID (uid) used to generate tokens for backend-to-backend
  /// API calls. When set, [getJWTToken] signs in as this user via a custom
  /// token exchange instead of throwing [UnsupportedError].
  ///
  /// On the backend this is typically the admin service account uid.
  final String? _backendAuthId;

  YustAuthService(
    Yust yust, {
    String? emulatorAddress,
    ServiceAccountCredentials? credentials,
    String? backendAuthId,
  }) : _yust = yust,
       _credentials = credentials,
       _backendAuthId = backendAuthId,
       _api = emulatorAddress != null
           ? IdentityToolkitApi(
               yust.authClient!,
               rootUrl: 'http://$emulatorAddress:9099/',
               servicePath: 'identitytoolkit.googleapis.com/',
             )
           : IdentityToolkitApi(yust.authClient!);

  /// Returns the current [AuthState] in a Stream.
  Stream<AuthState> getAuthStateStream() {
    throw UnsupportedError('Not supported. No UI available.');
  }

  String? getCurrentUserId() => null;

  /// Sign in by email and password.
  Future<void> signIn(String email, String password) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Sign in with a token.
  Future<void> signInWithToken(String token) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Sign in with Microsoft. If a new user was created, return the user.
  /// A Microsoft app must be registered in the Firebase console.
  Future<YustUser?> signInWithMicrosoft({bool redirect = false}) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Sign in with GitHub. If a new user was created, return the user.
  /// A GitHub app must be registered in the Firebase console.
  Future<YustUser?> signInWithGithub({bool redirect = false}) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Sign in with Google. If a new user was created, return the user.
  /// The Google Authentication method must be activated in the Firebase console.
  Future<YustUser?> signInWithGoogle({bool redirect = false}) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Sign in with Apple. If a new user was created, return the user.
  /// The Apple Authentication method must be activated in the Firebase console.
  Future<YustUser?> signInWithApple({bool redirect = false}) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Sign in with a configured OpenID. If a new user was created, return the user.
  /// The Authentication method must be configured in the Firebase console.
  Future<YustUser?> signInWithOpenId(
    String providerId, {
    List<String>? scopes,
    bool redirect = false,
  }) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Completes an OAuth redirect sign-in. Web-only concept; on the server this
  /// is a no-op so shared code can call it unconditionally.
  Future<YustUser?> completeSignInWithRedirect() async => null;

  /// Sign out the current user.
  Future<void> signOut() async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Send an email to reset the user password.
  Future<void> sendPasswordResetEmail(String email) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Change the user email.
  Future<void> changeEmail(String email, String password) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Change the user password.
  Future<void> changePassword(String newPassword, String oldPassword) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Checks if the password is valid.
  /// Throws an error if the password is invalid or the user does not exist / has no email.
  Future<void> checkPassword(String password) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  Future<YustUser?> createAccount(
    String firstName,
    String lastName,
    String email,
    String password, {
    YustGender? gender,
    bool useOAuth = false,
  }) async {
    // ignore: parameter_assignments
    email = YustUser.normalizeEmail(email);
    GoogleCloudIdentitytoolkitV1SignUpResponse? response;
    final uuid = Uuid().v4();

    if (useOAuth != true) {
      final newUserRequest = GoogleCloudIdentitytoolkitV1SignUpRequest(
        displayName:
            // ignore: avoid_dynamic_calls
            ('$firstName $lastName').trim(),
        email: email,
        emailVerified: true,
        password: password,
      );
      response = await _api.accounts.signUp(newUserRequest);

      if (response.localId == null) {
        throw YustException('Error creating user: ${response.toJson()}');
      }

      final successfullyLinked = await YustAuthServiceShared.tryLinkYustUser(
        _yust,
        email,
        response.localId ?? uuid,
        YustAuthenticationMethod.mail,
      );
      if (successfullyLinked) return null;
    }

    return await YustAuthServiceShared.createYustUser(
      yust: _yust,
      firstName: firstName,
      email: email,
      lastName: lastName,
      id: response?.localId ?? uuid,
      authId: response?.localId ?? uuid,
      gender: gender,
      authenticationMethod: useOAuth == true
          ? YustAuthenticationMethod.openId
          : YustAuthenticationMethod.mail,
    );
  }

  /// Add a username and password to an existing account.
  ///
  /// The user account is identified by the email address provided.
  /// This is only allowed if the user account does not already have a password.
  /// If [allowedProviderIds] is provided, the user mustn't
  /// have one of the specified providers.
  /// This can be used to restrict the use of password login to users that
  /// have only been created with a 3rd party provider.
  Future<YustUser> addUserNamePasswordToAccount(
    String email,
    String password, {
    List<String> allowedProviderIds = const [],
  }) async {
    // ignore: parameter_assignments
    email = YustUser.normalizeEmail(email);
    final user = await _yust.dbService.getFirst<YustUser>(
      Yust.userSetup,
      filters: [
        YustFilter(
          field: 'email',
          comparator: YustFilterComparator.equal,
          value: email,
        ),
      ],
    );

    if (user == null) {
      throw YustException('User not found');
    }

    if (user.authenticationMethod == YustAuthenticationMethod.mail) {
      throw YustUserAlreadyHasPasswordException('User already has a password');
    }

    if (user.authId == null) {
      throw YustException('User has no authId');
    }

    if (user.email.toLowerCase() != email.toLowerCase()) {
      throw YustException('YustUser email does not match');
    }

    final firebaseUsers = await _lookupAuthAccounts(
      GoogleCloudIdentitytoolkitV1GetAccountInfoRequest(
        localId: [user.authId!],
      ),
    );

    if (firebaseUsers.isEmpty) {
      throw YustException(
        'User for authId ${user.authId} not found in Firebase Auth',
      );
    }

    if (firebaseUsers.length > 1) {
      throw YustException(
        'Multiple users found for authId ${user.authId} in Firebase Auth',
      );
    }

    final firebaseUser = firebaseUsers.first;

    if (firebaseUser.email?.toLowerCase() != email.toLowerCase()) {
      throw YustException('Firebase User email does not match');
    }

    final providerIds = _providerIdsOf(firebaseUser);

    if (providerIds.isEmpty) {
      throw YustException('Firebase User has no configured auth providers');
    }

    if (providerIds.contains('password')) {
      throw YustUserAlreadyHasPasswordException('User already has a password');
    }

    if (allowedProviderIds.isNotEmpty &&
        providerIds.any((id) => !allowedProviderIds.contains(id))) {
      throw YustProviderNotAllowed(
        'User has an unsupported auth provider',
        providerIds: providerIds,
      );
    }

    final info = GoogleCloudIdentitytoolkitV1SetAccountInfoRequest(
      localId: firebaseUser.localId,
      password: password,
    );
    // Simply updating the user with the password is enough to enable password login
    await _api.projects.accounts_1.update(info, Yust.projectId);
    return user;
  }

  /// Returns the provider ids (e.g. `password`, `microsoft.com`) of the
  /// Firebase Auth account with the given [email].
  ///
  /// Looks up the Firebase Auth account itself, not the [YustUser], because
  /// [YustUser.authenticationMethod] can be outdated. Returns an empty list if
  /// no account exists for the email.
  Future<List<String>> getAuthProviderIds(String email) async {
    final firebaseUsers = await _lookupAuthAccounts(
      GoogleCloudIdentitytoolkitV1GetAccountInfoRequest(
        email: [YustUser.normalizeEmail(email)],
      ),
    );

    return firebaseUsers.expand(_providerIdsOf).toSet().toList();
  }

  /// Looks up the Firebase Auth accounts matching the given [request].
  ///
  /// Returns an empty list if no account matches.
  Future<List<GoogleCloudIdentitytoolkitV1UserInfo>> _lookupAuthAccounts(
    GoogleCloudIdentitytoolkitV1GetAccountInfoRequest request,
  ) async {
    final lookupResult = await _api.projects.accounts_1.lookup(
      request,
      Yust.projectId,
    );
    return lookupResult.users ?? [];
  }

  /// Returns the provider ids (e.g. `password`, `microsoft.com`) of the given
  /// Firebase Auth account.
  List<String> _providerIdsOf(GoogleCloudIdentitytoolkitV1UserInfo user) =>
      (user.providerUserInfo ?? [])
          .map((info) => info.providerId)
          .whereType<String>()
          .toList();

  /// Create an unsigned JWT for a given authId.
  JWT _createUnsignedJWTForAuthId(
    String authId,
    String subjectAccountMail,
    String issuerAccountMail, {
    String? targetUrl,
  }) {
    return JWT(
      {
        'uid': authId,
        if (targetUrl != null) 'claims': {'resource': targetUrl},
      },
      subject: subjectAccountMail,
      issuer: issuerAccountMail,
      header: {'alg': 'RS256', 'typ': 'JWT'},
      audience: Audience([
        'https://identitytoolkit.googleapis.com/google.identity.identitytoolkit.v1.IdentityToolkit',
      ]),
    );
  }

  /// Get the service account email from the metadata server.
  /// This is only available in Google Cloud environments.
  Future<String> _getServiceAccountEmailFromMetadata() async {
    final uri = Uri.parse(
      'http://metadata/computeMetadata/v1/instance/service-accounts/default/email',
    );
    final result = await get(uri, headers: {'Metadata-Flavor': 'Google'});
    return result.body;
  }

  /// Get a valid sign in token for a given auth Id
  ///
  /// If a Service Account File exists (e.g. in tools & emulator),
  /// we use the private key & email from the file to create the JWT.
  /// Else we use credentials from the Cloud Run environment.
  ///
  /// If [targetUrl] is provided, it is embedded as a `resource` custom claim
  /// in the JWT. Firebase copies `claims.*` into the resulting ID token, so
  /// the API server can validate the claim to restrict the token to that URL.
  Future<String> getAuthTokenForAuthId(
    String authId, {
    String? overrideEmail,
    String? targetUrl,
  }) async {
    String issuerAccountMail;
    String? subjectServiceAccountMail = overrideEmail;

    if (_credentials != null) {
      issuerAccountMail = _credentials.email;
      subjectServiceAccountMail ??= issuerAccountMail;

      // Sign directly with the private key from the credentials.
      final jwt = _createUnsignedJWTForAuthId(
        authId,
        subjectServiceAccountMail,
        issuerAccountMail,
        targetUrl: targetUrl,
      );
      final signedJwt = jwt.sign(
        RSAPrivateKey(_credentials.privateKey),
        algorithm: JWTAlgorithm.RS256,
        expiresIn: const Duration(seconds: 3600),
      );
      return signedJwt;
    } else {
      try {
        final metadataEmail = await _getServiceAccountEmailFromMetadata();
        subjectServiceAccountMail ??= metadataEmail;
        issuerAccountMail = metadataEmail;

        final iamClient = IAMCredentialsApi(_yust.authClient!);
        final delegate =
            'projects/-/serviceAccounts/$subjectServiceAccountMail';
        final payload = jsonEncode({
          'uid': authId,
          if (targetUrl != null) 'claims': {'resource': targetUrl},
          'iss': issuerAccountMail,
          'sub': subjectServiceAccountMail,
          'aud':
              'https://identitytoolkit.googleapis.com/google.identity.identitytoolkit.v1.IdentityToolkit',
          'iat': DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000,
          'exp': (DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000) + 3600,
        });
        final signRequest = SignJwtRequest(payload: payload);
        final SignJwtResponse signingResponse;
        try {
          signingResponse = await iamClient.projects.serviceAccounts.signJwt(
            signRequest,
            delegate,
          );
        } catch (e) {
          throw YustException('Could not sign JWT: $e');
        }
        final signedJwt = signingResponse.signedJwt;
        if (signedJwt == null) {
          throw YustException('Could not sign JWT');
        }

        return signedJwt;
      } catch (e) {
        throw YustException(
          'Could not get service account email from metadata: $e',
        );
      }
    }
  }

  Future<void> deleteAccount([String? password]) async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  /// Returns a Firebase ID token for the backend service account.
  ///
  /// Generates a custom token for [_backendAuthId] and exchanges it for a
  /// Firebase ID token via [IdentityToolkitApi.signInWithCustomToken].
  /// Throws [UnsupportedError] if [_backendAuthId] is not set (i.e. when
  /// running in a Flutter context).
  ///
  /// If [targetUrl] is provided, it is embedded as a `resource` claim so the
  /// token is bound to that URL (validated server-side by the API middleware).
  Future<String?> getJWTToken({String? targetUrl}) async {
    if (_backendAuthId == null) {
      throw UnsupportedError('Not supported. No UI available.');
    }
    final customToken = await getAuthTokenForAuthId(
      _backendAuthId,
      targetUrl: targetUrl,
    );
    final response = await _api.accounts.signInWithCustomToken(
      GoogleCloudIdentitytoolkitV1SignInWithCustomTokenRequest(
        token: customToken,
        returnSecureToken: true,
      ),
    );
    if (response.idToken == null) {
      throw YustException('Failed to get ID token from custom token exchange');
    }
    return response.idToken;
  }

  Future<bool?> isEmailVerified() async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  Future<void> sendEmailVerification() async {
    throw UnsupportedError('Not supported. No UI available.');
  }

  Future<void> reloadCurrentUser() async {
    throw UnsupportedError('Not supported. No UI available.');
  }
}

import 'package:boldtron_driver/_lib.dart';

final authControllerProvider = ChangeNotifierProvider<AuthViewModel>((ref) {
  return AuthViewModel(ref);
});

/// Holds everything for sign in, sign up (both rider types) and password
/// reset. All network calls go through [AuthService], which currently returns
/// demo data.
class AuthViewModel extends BaseViewModel {
  AuthViewModel(this.ref);

  final Ref ref;
  final AuthService _authService = locator<AuthService>();
  final ImagePicker _picker = ImagePicker();

  static const _riderKey = 'rider_profile';
  static const _riderStatusKey = 'rider_status';
  static const maxDocumentBytes = 5 * 1024 * 1024;

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Rider state
  // ---------------------------------------------------------------------------

  RiderProfile profile = RiderProfile();
  MotorcycleInfo motorcycle = MotorcycleInfo();
  FleetRiderDetails? fleetDetails;

  final List<RiderDocument> documents = RiderDocumentType.values
      .map(RiderDocument.new)
      .toList();

  bool get allDocumentsUploaded =>
      documents.every((d) => d.status == UploadStatus.uploaded);

  bool get anyDocumentUploading =>
      documents.any((d) => d.status == UploadStatus.uploading);

  bool locationEnabled = false;
  bool notificationsEnabled = false;

  void selectRiderType(RiderType type) {
    profile.riderType = type;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Start-up
  // ---------------------------------------------------------------------------

  /// Decides the first screen after the splash.
  Future<String> getInitialRoute() async {
    final token = await UserSharedPreference.getSavedToken();
    final status = RiderStatus.fromName(
      await UserSharedPreference.getResponse(_riderStatusKey),
    );
    final saved = await UserSharedPreference.getResponse(_riderKey);
    if (saved is Map<String, dynamic>) {
      profile = RiderProfile.fromJson(saved);
    }

    if (token != null && token.isNotEmpty) {
      switch (status) {
        case RiderStatus.pendingReview:
          return Routes.applicationReviewRoute;
        case RiderStatus.approved:
          return Routes.appPermissionsRoute;
        case RiderStatus.active:
        case RiderStatus.none:
          return Routes.dashboardRoute;
      }
    }

    final seenLogin = await UserSharedPreference.hasSeenLogin();
    return seenLogin ? Routes.loginRoute : Routes.onboardingRoute;
  }

  Future<void> _saveSession({
    required String token,
    required RiderStatus status,
  }) async {
    await UserSharedPreference.saveToken(token);
    await UserSharedPreference.setHasSeenLogin();
    await _saveStatus(status);
    await UserSharedPreference.saveResponse(_riderKey, profile.toJson());
    setUserToken(token);
  }

  Future<void> _saveStatus(RiderStatus status) =>
      UserSharedPreference.saveResponse(_riderStatusKey, status.name);

  // ---------------------------------------------------------------------------
  // Sign in
  // ---------------------------------------------------------------------------

  Future<bool> login({
    required String phone,
    required String password,
    required bool rememberMe,
  }) async {
    _setBusy(true);
    final response = await performAPIAction2(
      action: () => _authService.login(phone, password),
      showLoader: false,
      showSuccessToast: false,
    );
    _setBusy(false);
    if (response == null || !response.success) return false;

    final data = response.data as Map<String, dynamic>;
    profile = RiderProfile.fromJson(data['rider'] as Map<String, dynamic>);
    await _saveSession(token: data['token'], status: RiderStatus.active);

    if (rememberMe) {
      await UserSharedPreference.saveRememberedCredentials(phone, password);
    } else {
      await UserSharedPreference.clearRememberedCredentials();
    }
    return true;
  }

  Future<({String phone, String password})?> rememberedCredentials() =>
      UserSharedPreference.getRememberedCredentials();

  Future<void> logout() async {
    final token = await UserSharedPreference.getSavedToken() ?? '';
    await performAPIAction2(
      action: () => _authService.logout(token),
      showSuccessToast: false,
      showErrorToast: false,
      loadingMessage: 'Signing out...',
    );
    await UserSharedPreference.clearUser();
    await _saveStatus(RiderStatus.none);
    profile = RiderProfile();
    motorcycle = MotorcycleInfo();
    fleetDetails = null;
    for (final doc in documents) {
      doc
        ..status = UploadStatus.notUploaded
        ..progress = 0
        ..fileName = null;
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Sign up
  // ---------------------------------------------------------------------------

  Future<bool> createAccount({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    profile
      ..fullName = fullName.trim()
      ..phone = phone.trim()
      ..email = email.trim();
    final response = await performAPIAction2(
      action: () => _authService.register({
        ...profile.toJson(),
        'password': password,
      }),
      showLoader: false,
      showSuccessToast: false,
    );
    _setBusy(false);
    if (response == null || !response.success) return false;

    final data = response.data as Map<String, dynamic>;
    await _saveSession(token: data['token'], status: RiderStatus.none);
    return true;
  }

  void savePersonalInfo({
    required String fullName,
    required String phone,
    required String email,
    required String address,
    required String city,
    required String state,
  }) {
    profile
      ..fullName = fullName.trim()
      ..phone = phone.trim()
      ..email = email.trim()
      ..address = address.trim()
      ..city = city.trim()
      ..state = state;
    notifyListeners();
  }

  void saveMotorcycle(MotorcycleInfo info) {
    motorcycle = info;
    notifyListeners();
  }

  /// Picks a file for [type] and uploads it (upload is simulated for now).
  Future<void> pickAndUploadDocument(
    RiderDocumentType type,
    UploadSource source,
  ) async {
    final XFile? file;
    try {
      file = switch (source) {
        UploadSource.camera => await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        ),
        UploadSource.gallery => await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        ),
        UploadSource.files => await _picker.pickMedia(imageQuality: 80),
      };
    } catch (e) {
      log('Picker failed: $e');
      NotificationUtil.toast(
        'Could not open ${source == UploadSource.camera ? 'camera' : 'your files'}',
        type: ToastType.error,
      );
      return;
    }
    if (file == null) return; // user cancelled

    final doc = documents.firstWhere((d) => d.type == type);
    final size = await file.length();
    final name = file.name.toLowerCase();
    final supported = ['.jpg', '.jpeg', '.png', '.heic', '.webp', '.pdf'];

    doc
      ..fileName = file.name
      ..sizeBytes = size
      ..error = null;

    if (!supported.any(name.endsWith) || size > maxDocumentBytes) {
      doc
        ..status = UploadStatus.failed
        ..error = 'Upload failed · File too large or unsupported';
      notifyListeners();
      return;
    }

    await _simulateUpload(doc);
  }

  Future<void> retryDocument(RiderDocumentType type) async {
    final doc = documents.firstWhere((d) => d.type == type);
    doc
      ..status = UploadStatus.notUploaded
      ..error = null;
    notifyListeners();
  }

  void removeDocument(RiderDocumentType type) {
    final doc = documents.firstWhere((d) => d.type == type);
    doc
      ..status = UploadStatus.notUploaded
      ..progress = 0
      ..fileName = null
      ..sizeBytes = null;
    notifyListeners();
  }

  // TODO(api): replace with FileUploader once the rider upload endpoint exists.
  Future<void> _simulateUpload(RiderDocument doc) async {
    doc
      ..status = UploadStatus.uploading
      ..progress = 0;
    notifyListeners();
    for (var i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 150));
      doc.progress = i / 10;
      notifyListeners();
    }
    doc.status = UploadStatus.uploaded;
    notifyListeners();
  }

  Future<bool> submitApplication() async {
    _setBusy(true);
    final response = await performAPIAction2(
      action: () => _authService.submitApplication({
        'profile': profile.toJson(),
        'motorcycle': motorcycle.toJson(),
        'documents': documents
            .map((d) => {'type': d.type.name, 'file': d.fileName})
            .toList(),
      }),
      showLoader: false,
      showSuccessToast: false,
    );
    _setBusy(false);
    if (response == null || !response.success) return false;
    await _saveStatus(RiderStatus.pendingReview);
    return true;
  }

  /// Returns true once the application has been approved.
  Future<bool> checkApplicationStatus() async {
    _setBusy(true);
    final response = await performAPIAction2(
      action: _authService.getApplicationStatus,
      showLoader: false,
    );
    _setBusy(false);
    final approved =
        response?.success == true &&
        (response!.data as Map)['status'] == 'approved';
    if (approved) await _saveStatus(RiderStatus.approved);
    return approved;
  }

  // ---------------------------------------------------------------------------
  // Fleet rider
  // ---------------------------------------------------------------------------

  Future<bool> verifyFleetCode(String code) async {
    _setBusy(true);
    final response = await performAPIAction2(
      action: () => _authService.verifyFleetCode(code.trim()),
      showLoader: false,
      showSuccessToast: false,
    );
    _setBusy(false);
    if (response == null || !response.success) return false;
    fleetDetails = FleetRiderDetails.fromJson(
      response.data as Map<String, dynamic>,
    );
    profile.riderId = fleetDetails!.riderId;
    notifyListeners();
    return true;
  }

  Future<void> confirmFleetDetails() async {
    await _saveStatus(RiderStatus.approved);
    await UserSharedPreference.saveResponse(_riderKey, profile.toJson());
  }

  // ---------------------------------------------------------------------------
  // App permissions
  // ---------------------------------------------------------------------------

  Future<void> enableLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
      }
      locationEnabled =
          permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (e) {
      log('Location permission error: $e');
      // Demo fallback so the flow can be tested on simulators.
      locationEnabled = true;
    }
    if (!locationEnabled) {
      NotificationUtil.toast(
        'Location is required to receive jobs',
        type: ToastType.warning,
      );
    }
    notifyListeners();
  }

  // TODO(push): request the real notification permission once FCM is set up.
  Future<void> enableNotifications() async {
    notificationsEnabled = true;
    notifyListeners();
  }

  Future<void> finishSetup() async {
    await _saveStatus(RiderStatus.active);
    await UserSharedPreference.saveResponse(_riderKey, profile.toJson());
  }

  // ---------------------------------------------------------------------------
  // Password reset
  // ---------------------------------------------------------------------------

  String _resetIdentifier = '';
  String get resetIdentifier => _resetIdentifier;
  String _resetToken = '';

  Future<bool> sendResetCode(String identifier) async {
    _setBusy(true);
    _resetIdentifier = identifier.trim();
    final response = await performAPIAction2(
      action: () => _authService.forgotPassword(_resetIdentifier),
      showLoader: false,
    );
    _setBusy(false);
    return response?.success == true;
  }

  Future<bool> resendResetCode() async {
    final response = await performAPIAction2(
      action: () => _authService.forgotPassword(_resetIdentifier),
      loadingMessage: 'Resending code...',
    );
    return response?.success == true;
  }

  Future<bool> verifyResetCode(String code) async {
    _setBusy(true);
    final response = await performAPIAction2(
      action: () => _authService.verifyResetCode(_resetIdentifier, code),
      showLoader: false,
      showSuccessToast: false,
    );
    _setBusy(false);
    if (response == null || !response.success) return false;
    _resetToken = (response.data as Map)['reset_token']?.toString() ?? '';
    return true;
  }

  Future<bool> resetPassword(String password) async {
    _setBusy(true);
    final response = await performAPIAction2(
      action: () => _authService.resetPassword(_resetToken, password),
      showLoader: false,
      showSuccessToast: false,
    );
    _setBusy(false);
    return response?.success == true;
  }
}

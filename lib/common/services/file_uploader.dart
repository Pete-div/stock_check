import 'package:stock_check/_lib.dart';

/// Uploads a file for use as a message attachment (support requests, support
/// chat, rider chat): reserve the upload, send the bytes to the storage link
/// the API returns, then confirm it.
class FileUploader {
  FileUploader._();

  static String mimeTypeOf(XFile file) {
    final declared = file.mimeType;
    if (declared != null && declared.isNotEmpty) return declared;

    final name = file.name.toLowerCase();
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.webp')) return 'image/webp';
    if (name.endsWith('.heic')) return 'image/heic';
    if (name.endsWith('.pdf')) return 'application/pdf';
    return 'image/jpeg';
  }

  /// Returns the id to put in `attachment_file_ids`. On failure the id is
  /// null and [error] says why, when the server gave a reason.
  static Future<({String? fileId, String? error})> upload(
    XFile file, {
    required String purpose,
  }) async {
    final appService = locator<AppService>();

    try {
      final token = await UserSharedPreference.getSavedToken() ?? '';
      final bytes = await file.readAsBytes();
      final mimeType = mimeTypeOf(file);

      final created = await appService.createFileUpload(
        token,
        FileUploadRequest(
          purpose: purpose,
          mimeType: mimeType,
          sizeBytes: bytes.length,
        ).toJson(),
      );
      log("the response create file upload : ${created.data}");
      if (!created.success) return (fileId: null, error: created.msg);

      final reserved = FileUploadResponse.tryParse(created.data);
      if (reserved == null) return (fileId: null, error: null);

      final stored = await appService.uploadFileBytes(
        reserved.uploadUrl,
        bytes,
        method: reserved.method,
        headers: reserved.headers,
        mimeType: mimeType,
      );
      if (!stored) return (fileId: null, error: null);

      final completed = await appService.completeFileUpload(
        reserved.fileId,
        token,
        const {},
      );
      if (!completed.success) return (fileId: null, error: completed.msg);

      return (fileId: reserved.fileId, error: null);
    } catch (e) {
      log('Could not upload file: $e');
      return (fileId: null, error: e is ErrorResponse ? e.message : null);
    }
  }
}

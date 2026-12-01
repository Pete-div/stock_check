/// Body of `POST customer/v1/files/uploads`.
class FileUploadRequest {
  const FileUploadRequest({
    required this.purpose,
    required this.mimeType,
    required this.sizeBytes,
  });

  static const ticketAttachment = 'ticket_attachment';

  static const chatAttachment = 'chat_attachment';

  final String purpose;
  final String mimeType;
  final int sizeBytes;

  Map<String, dynamic> toJson() {
    return {"purpose": purpose, "mime_type": mimeType, "size_bytes": sizeBytes};
  }
}

/// `data` of `POST customer/v1/files/uploads`: the reserved file, and where
/// and how to send its bytes.
class FileUploadResponse {
  const FileUploadResponse({
    required this.fileId,
    required this.uploadUrl,
    this.method = 'PUT',
    this.headers = const {},
    this.expiresInSeconds = 0,
  });

  /// What goes in `attachment_file_ids` once the upload is completed.
  final String fileId;
  final String uploadUrl;
  final String method;

  /// Headers the storage link expects, e.g. `content-type`.
  final Map<String, String> headers;
  final int expiresInSeconds;

  static FileUploadResponse? tryParse(Object? data) {
    if (data is! Map) return null;
    final file = data['file'];
    final upload = data['upload'];
    if (file is! Map || upload is! Map) return null;

    final id = file['id']?.toString() ?? '';
    final url = upload['url']?.toString() ?? '';
    if (id.isEmpty || url.isEmpty) return null;

    final method = upload['method']?.toString().trim().toUpperCase() ?? '';
    final headers = upload['headers'];
    final expires = upload['expires_in_seconds'];

    return FileUploadResponse(
      fileId: id,
      uploadUrl: url,
      method: method.isEmpty ? 'PUT' : method,
      headers: headers is Map
          ? {
              for (final entry in headers.entries)
                if (entry.value != null)
                  entry.key.toString(): entry.value.toString(),
            }
          : const {},
      expiresInSeconds: expires is num ? expires.toInt() : 0,
    );
  }
}

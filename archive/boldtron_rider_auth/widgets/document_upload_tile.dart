import 'package:boldtron_driver/_lib.dart';

/// One row on "Verify your rider profile" with its upload state.
class DocumentUploadTile extends StatelessWidget {
  const DocumentUploadTile({
    super.key,
    required this.document,
    required this.onUpload,
    required this.onRemove,
    required this.onRetry,
  });

  final RiderDocument document;
  final VoidCallback onUpload;
  final VoidCallback onRemove;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final status = document.status;
    final failed = status == UploadStatus.failed;
    final uploaded = status == UploadStatus.uploaded;
    final uploading = status == UploadStatus.uploading;

    return AppCard(
      padding: EdgeInsets.zero,
      color: failed ? AppColor.dangerSoft : Colors.white,
      borderColor: failed ? const Color(0xFFF9CFCF) : AppColor.border,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                IconBox(
                  icon: uploaded
                      ? Icons.check_rounded
                      : failed
                      ? Icons.insert_drive_file_outlined
                      : Icons.description_outlined,
                  color: uploaded
                      ? AppColor.success
                      : failed
                      ? AppColor.danger
                      : AppColor.ink,
                  background: uploaded
                      ? AppColor.successSoft
                      : failed
                      ? Colors.white
                      : AppColor.surfaceMuted,
                  size: 34,
                ),
                const XMargin(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BoldText(
                        document.type.label,
                        size: 12,
                        weight: FontWeight.w700,
                        maxLines: 1,
                      ),
                      const YMargin(3),
                      BoldText(
                        document.statusText,
                        size: 10,
                        color: failed ? AppColor.danger : AppColor.muted,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
                const XMargin(8),
                if (failed)
                  LinkText('Retry', onTap: onRetry, size: 11)
                else ...[
                  _UploadChip(onTap: uploading ? null : onUpload),
                  if (uploaded) ...[
                    const XMargin(6),
                    _RemoveButton(onTap: onRemove),
                  ],
                ],
              ],
            ),
          ),
          if (uploading)
            LinearProgressIndicator(
              value: document.progress,
              minHeight: 3,
              backgroundColor: Colors.transparent,
              valueColor: const AlwaysStoppedAnimation(AppColor.blue),
            ),
        ],
      ),
    );
  }
}

class _UploadChip extends StatelessWidget {
  const _UploadChip({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColor.warningSoft,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColor.yellow.withValues(alpha: 0.6)),
        ),
        child: const BoldText(
          'Upload',
          size: 10,
          weight: FontWeight.w700,
          color: AppColor.yellowDeep,
        ),
      ),
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColor.border),
        ),
        child: const Icon(Icons.close_rounded, size: 14, color: AppColor.muted),
      ),
    );
  }
}

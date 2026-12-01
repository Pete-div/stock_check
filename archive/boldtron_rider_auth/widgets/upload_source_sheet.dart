import 'package:boldtron_driver/_lib.dart';

/// "Choose a source" bottom sheet. Resolves to the picked [UploadSource].
Future<UploadSource?> showUploadSourceSheet(BuildContext context) {
  return showAppBottomSheet<UploadSource>(
    context,
    child: const _UploadSourceSheet(),
  );
}

class _UploadSourceSheet extends StatelessWidget {
  const _UploadSourceSheet();

  @override
  Widget build(BuildContext context) {
    Widget option(UploadSource source, IconData icon, String label) {
      return AppCard(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        onTap: () => Navigator.pop(context, source),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColor.blue),
            const XMargin(12),
            Expanded(child: BoldText(label, size: 12, weight: FontWeight.w600)),
            const Icon(Icons.chevron_right_rounded, color: AppColor.muted),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BoldText.overline('UPLOAD DOCUMENT', color: AppColor.blue),
                    YMargin(4),
                    BoldText('Choose a source', size: 16, weight: FontWeight.w800),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, color: AppColor.muted),
              ),
            ],
          ),
          const YMargin(14),
          option(UploadSource.camera, Icons.photo_camera_outlined, 'Take Photo'),
          option(UploadSource.gallery, Icons.photo_library_outlined, 'Choose From Gallery'),
          option(UploadSource.files, Icons.folder_open_outlined, 'Browse Files'),
          const YMargin(8),
          AppButton(text: 'Cancel', onTap: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

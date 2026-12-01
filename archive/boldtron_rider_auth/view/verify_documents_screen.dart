import 'package:boldtron_driver/_lib.dart';

/// Step 3 – "Verify your rider profile" (document uploads).
class VerifyDocumentsScreen extends ConsumerStatefulWidget {
  const VerifyDocumentsScreen({super.key});

  @override
  ConsumerState<VerifyDocumentsScreen> createState() =>
      _VerifyDocumentsScreenState();
}

class _VerifyDocumentsScreenState extends ConsumerState<VerifyDocumentsScreen> {
  bool _confirmed = false;

  Future<void> _upload(RiderDocumentType type) async {
    final source = await showUploadSourceSheet(context);
    if (source == null || !mounted) return;
    await ref.read(authControllerProvider).pickAndUploadDocument(type, source);
  }

  Future<void> _submit() async {
    final auth = ref.read(authControllerProvider);
    if (!auth.allDocumentsUploaded) {
      NotificationUtil.toast(
        'Upload all documents to continue',
        type: ToastType.warning,
      );
      return;
    }
    if (!_confirmed) {
      NotificationUtil.toast(
        'Confirm that your information is correct',
        type: ToastType.warning,
      );
      return;
    }
    final ok = await auth.submitApplication();
    if (!ok || !mounted) return;
    Constant.sendToAndClear(context, Routes.requestSubmittedRoute);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final ready = auth.allDocumentsUploaded && _confirmed;

    return BoldScaffold(
      title: 'Rider specifications',
      bottom: AppButton(
        text: 'Continue',
        enabled: ready && !auth.anyDocumentUploading,
        isLoading: auth.isBusy,
        loadingText: 'Submitting...',
        onTap: _submit,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const YMargin(4),
          const StepProgressHeader(
            step: 3,
            total: 3,
            label: 'Verification documents',
          ),
          const YMargin(22),
          const ScreenHeader(
            title: 'Verify your rider profile',
            subtitle:
                'Upload the information Boldtron needs to review your rider '
                'application.',
          ),
          const YMargin(16),
          const InfoBanner(
            title: 'Upload from Camera or Files. Images and PDF supported.',
          ),
          const YMargin(14),
          for (final doc in auth.documents) ...[
            DocumentUploadTile(
              document: doc,
              onUpload: () => _upload(doc.type),
              onRemove: () => auth.removeDocument(doc.type),
              onRetry: () async {
                await auth.retryDocument(doc.type);
                _upload(doc.type);
              },
            ),
            const YMargin(10),
          ],
          const YMargin(6),
          AppCard(
            padding: const EdgeInsets.all(12),
            child: AppCheckbox(
              value: _confirmed,
              label: 'I confirm that the information I provided is correct.',
              onChanged: (v) => setState(() => _confirmed = v),
            ),
          ),
          const YMargin(24),
        ],
      ),
    );
  }
}

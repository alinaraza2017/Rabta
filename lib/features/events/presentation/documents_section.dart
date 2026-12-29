import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/file_types.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/external_launcher.dart';
import '../../../core/services/file_picking.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/app_document.dart';
import 'event_providers.dart';

/// Files attached to a partner, event or MOU.
class DocumentsSection extends ConsumerStatefulWidget {
  const DocumentsSection({
    super.key,
    required this.ownerType,
    required this.ownerId,
  });

  final DocumentOwner ownerType;
  final String ownerId;

  @override
  ConsumerState<DocumentsSection> createState() => _DocumentsSectionState();
}

class _DocumentsSectionState extends ConsumerState<DocumentsSection> {
  bool _uploading = false;

  Future<void> _upload() async {
    final picked = await Result.guard(ref.read(filePickingProvider).document);
    if (!mounted || !context.report(picked)) return;
    final file = picked.valueOrNull;
    if (file == null) return;
    setState(() => _uploading = true);
    final result = await ref.read(uploadDocumentProvider)(
      ownerType: widget.ownerType,
      ownerId: widget.ownerId,
      name: file.name,
      bytes: file.bytes,
    );
    if (!mounted) return;
    setState(() => _uploading = false);
    context.report(result, success: '${file.name} uploaded');
  }

  Future<void> _open(AppDocument d) async {
    final result = await Result.guard(() async {
      final url = await ref.read(documentRepositoryProvider).downloadUrl(d);
      await ref.read(externalLauncherProvider).open(url);
    });
    if (mounted) context.report(result);
  }

  Future<void> _delete(AppDocument d) async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Delete ${d.name}?',
      message: 'The file will be removed for good.',
    );
    if (!sure || !mounted) return;
    final result = await Result.guard(
      () => ref.read(documentRepositoryProvider).delete(d),
    );
    if (mounted) context.report(result, success: 'File deleted');
  }

  static IconData _icon(String name) => switch (extensionOf(name)) {
    'pdf' => Icons.picture_as_pdf_outlined,
    'xlsx' => Icons.table_chart_outlined,
    _ => Icons.image_outlined,
  };

  @override
  Widget build(BuildContext context) => SectionCard(
    title: 'Documents',
    action: AppButton.text(
      label: 'Upload',
      icon: Icons.upload_file_outlined,
      loading: _uploading,
      onPressed: _upload,
    ),
    child: AsyncView<List<AppDocument>>(
      value: ref.watch(documentsProvider(widget.ownerId)),
      onRetry: () => ref.invalidate(documentsProvider(widget.ownerId)),
      loading: const LoadingSkeleton(items: 1, itemHeight: 48),
      data: (docs) => docs.isEmpty
          ? const MutedText('No files yet. PDF, XLSX and images up to 10 MB.')
          : Column(
              children: [
                for (final d in docs)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(_icon(d.name)),
                    title: Text(
                      d.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${(d.size / 1024).ceil()} KB · '
                      '${Dates.day(d.uploadedAt)}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Delete file',
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => _delete(d),
                    ),
                    onTap: () => _open(d),
                  ),
              ],
            ),
    ),
  );
}

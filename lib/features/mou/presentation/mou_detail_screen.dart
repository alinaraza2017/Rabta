import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../core/errors/result.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../../events/domain/app_document.dart';
import '../../events/presentation/documents_section.dart';
import '../../events/presentation/event_providers.dart';
import '../domain/mou.dart';
import 'mou_list_screen.dart';
import 'mou_providers.dart';

/// Safe file name for sharing and storage.
String mouFileName(Mou mou) {
  final name = mou.partnerName.replaceAll(RegExp('[^A-Za-z0-9]+'), '_');
  return 'MOU_$name.pdf';
}

class MouDetailScreen extends ConsumerStatefulWidget {
  const MouDetailScreen({super.key, required this.mouId});
  final String mouId;

  @override
  ConsumerState<MouDetailScreen> createState() => _MouDetailScreenState();
}

class _MouDetailScreenState extends ConsumerState<MouDetailScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await action();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _setStatus(Mou mou, MouStatus status) async {
    if (status == MouStatus.signed) {
      final sure = await ConfirmDialog.show(
        context,
        title: 'Mark as signed?',
        message: 'A signed MOU can no longer be edited.',
        confirmLabel: 'Mark signed',
      );
      if (!sure || !mounted) return;
    }
    await _run(() async {
      final result = await ref.read(setMouStatusProvider)(mou.id, status);
      if (!mounted) return;
      final moved = result.valueOrNull?.partnerMoved ?? false;
      context.report(
        result,
        success: switch (status) {
          MouStatus.signed when moved =>
            'Signed. ${mou.partnerName} moved to MOU signed',
          MouStatus.signed =>
            'Signed. Update the partner stage in the pipeline if needed',
          _ => 'MOU marked as ${status.label.toLowerCase()}',
        },
      );
    });
  }

  Future<void> _withPdf(
    Mou mou,
    Future<Result<Object?>> Function(Uint8List bytes) use, {
    String? success,
  }) => _run(() async {
    final pdf = await ref.read(buildMouPdfProvider)(mou);
    final result = switch (pdf) {
      Success(:final value) => await use(value),
      Failure(:final error) => Failure<Object?>(error),
    };
    if (mounted) context.report(result, success: success);
  });

  Future<void> _delete(Mou mou) async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Delete this MOU?',
      message: 'The MOU with ${mou.partnerName} will be removed. No undo.',
    );
    if (!sure || !mounted) return;
    final result = await ref.read(deleteMouProvider)(mou.id);
    if (mounted && context.report(result, success: 'MOU deleted')) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(mouProvider(widget.mouId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('MOU'),
        actions: [
          if (value.value case final mou?)
            IconButton(
              tooltip: 'Delete MOU',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(mou),
            ),
        ],
      ),
      body: AsyncView<Mou>(
        value: value,
        onRetry: () => ref.invalidate(mousProvider),
        data: (mou) => PageBody(
          children: [
            SectionCard(
              title: mou.partnerName,
              action: MouStatusChip(status: mou.status),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (mou.eventTitle.isNotEmpty) Text(mou.eventTitle),
                  MutedText(
                    '${Dates.day(mou.startDate)} to ${Dates.day(mou.endDate)}',
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Preview PDF',
                    icon: Icons.picture_as_pdf_outlined,
                    onPressed: () => context.push('/mous/${mou.id}/preview'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton.secondary(
                          label: 'Share',
                          icon: Icons.share_outlined,
                          onPressed: _busy
                              ? null
                              : () => _withPdf(
                                  mou,
                                  (bytes) => Result.guard(
                                    () => ref.read(sharePdfProvider)(
                                      mouFileName(mou),
                                      bytes,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton.secondary(
                          label: 'Save copy',
                          icon: Icons.cloud_upload_outlined,
                          loading: _busy,
                          onPressed: () => _withPdf(
                            mou,
                            (bytes) => ref.read(uploadDocumentProvider)(
                              ownerType: DocumentOwner.mou,
                              ownerId: mou.id,
                              name: mouFileName(mou),
                              bytes: bytes,
                            ),
                            success: 'PDF saved to documents',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (mou.status != MouStatus.signed) ...[
                    const SizedBox(height: 8),
                    if (mou.status == MouStatus.draft)
                      AppButton.text(
                        key: const Key('mark_sent'),
                        label: 'Mark as sent',
                        onPressed: _busy
                            ? null
                            : () => _setStatus(mou, MouStatus.sent),
                      ),
                    AppButton.text(
                      key: const Key('mark_signed'),
                      label: 'Mark as signed',
                      onPressed: _busy
                          ? null
                          : () => _setStatus(mou, MouStatus.signed),
                    ),
                  ],
                ],
              ),
            ),
            for (final (title, items) in [
              ('Deliverables', mou.deliverables),
              ('Our obligations', mou.ourObligations),
              ('Partner obligations', mou.partnerObligations),
              ('Terms', mou.terms),
            ])
              if (items.isNotEmpty)
                SectionCard(
                  title: title,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('•  '),
                              Expanded(child: Text(item)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            DocumentsSection(ownerType: DocumentOwner.mou, ownerId: mou.id),
          ],
        ),
      ),
    );
  }
}

class MouPreviewScreen extends ConsumerWidget {
  const MouPreviewScreen({super.key, required this.mouId});
  final String mouId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Preview')),
    body: AsyncView<Mou>(
      value: ref.watch(mouProvider(mouId)),
      onRetry: () => ref.invalidate(mousProvider),
      data: (mou) => PdfPreview(
        build: (_) async =>
            (await ref.read(buildMouPdfProvider)(mou)).getOrThrow(),
        pdfFileName: mouFileName(mou),
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        useActions: false,
        onError: (_, error) => ErrorView(error: error),
      ),
    ),
  );
}

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/file_picking.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/partner_card.dart';
import '../../plans/presentation/upgrade_dialog.dart';
import '../domain/csv_import.dart';
import 'partner_providers.dart';

class CsvImportScreen extends ConsumerStatefulWidget {
  const CsvImportScreen({super.key});

  @override
  ConsumerState<CsvImportScreen> createState() => _CsvImportScreenState();
}

class _CsvImportScreenState extends ConsumerState<CsvImportScreen> {
  CsvPreview? _preview;
  bool _busy = false;

  Future<void> _choose() async {
    final picked = await Result.guard(ref.read(filePickingProvider).csv);
    if (!mounted || !context.report(picked)) return;
    final file = picked.valueOrNull;
    if (file == null) return;
    final parsed = ref.read(parsePartnersCsvProvider)(
      utf8.decode(file.bytes, allowMalformed: true),
    );
    if (context.report(parsed)) setState(() => _preview = parsed.valueOrNull);
  }

  Future<void> _import() async {
    setState(() => _busy = true);
    final result = await ref.read(importPartnersProvider)(_preview!.partners);
    if (!mounted) return;
    setState(() => _busy = false);
    if (result.errorOrNull case final PlanLimitException e) {
      await showUpgradeDialog(context, e.message);
      return;
    }
    if (context.report(
      result,
      success: '${result.valueOrNull} partners imported',
    )) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppBar(title: const Text('Import partners')),
      body: PageBody(
        children: [
          SectionCard(
            title: 'CSV format',
            child: MutedText(
              'The first row holds the column names. Only "name" is required. '
              'Columns: ${ParsePartnersCsv.columns.join(', ')}. '
              'Separate tags with a semicolon.',
            ),
          ),
          AppButton.secondary(
            label: preview == null ? 'Choose CSV file' : 'Choose another file',
            icon: Icons.upload_file_outlined,
            onPressed: _busy ? null : _choose,
          ),
          if (preview != null) ...[
            const SizedBox(height: 16),
            if (preview.problems.isNotEmpty)
              SectionCard(
                title: '${preview.problems.length} rows will be skipped',
                child: MutedText(preview.problems.take(5).join('\n')),
              ),
            for (final p in preview.partners.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PartnerCard(partner: p, now: now),
              ),
            if (preview.partners.length > 5)
              MutedText('and ${preview.partners.length - 5} more'),
            const SizedBox(height: 16),
            AppButton(
              label: 'Import ${preview.partners.length} partners',
              loading: _busy,
              onPressed: preview.partners.isEmpty ? null : _import,
            ),
          ],
        ],
      ),
    );
  }
}

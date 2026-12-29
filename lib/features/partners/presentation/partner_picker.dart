import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/partner_card.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/partner.dart';
import '../domain/partner_filter.dart';
import 'partner_providers.dart';

/// Field that opens a searchable partner list (works with thousands).
class PartnerPicker extends ConsumerStatefulWidget {
  const PartnerPicker({super.key, required this.onChanged, this.initialId});

  final ValueChanged<Partner?> onChanged;
  final String? initialId;

  @override
  ConsumerState<PartnerPicker> createState() => _PartnerPickerState();
}

class _PartnerPickerState extends ConsumerState<PartnerPicker> {
  late String? _id = widget.initialId;

  Future<void> _open() async {
    final picked = await showAppSheet<Partner>(
      context,
      (_) => const _PartnerSearchSheet(),
    );
    if (picked != null) setState(() => _id = picked.id);
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(partnersProvider).value ?? const <Partner>[];
    final partner = all.where((p) => p.id == _id).firstOrNull;
    widget.onChanged(partner);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: InkWell(
        key: const Key('partner_picker'),
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        onTap: _open,
        child: InputDecorator(
          isEmpty: partner == null,
          decoration: const InputDecoration(
            labelText: 'Partner',
            suffixIcon: Icon(Icons.search, size: 20),
          ),
          child: partner == null
              ? null
              : Text(
                  partner.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
      ),
    );
  }
}

class _PartnerSearchSheet extends ConsumerStatefulWidget {
  const _PartnerSearchSheet();

  @override
  ConsumerState<_PartnerSearchSheet> createState() =>
      _PartnerSearchSheetState();
}

class _PartnerSearchSheetState extends ConsumerState<_PartnerSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matches = PartnerFilter(query: _query)
        .apply(ref.watch(partnersProvider).value ?? const []);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search partners',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: matches.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off,
                    title: 'No partners found',
                  )
                : ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (_, i) => ListTile(
                      key: Key('pick_${matches[i].id}'),
                      leading: Icon(partnerTypeIcon(matches[i].type)),
                      title: Text(
                        matches[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(matches[i].type.label),
                      onTap: () => Navigator.pop(context, matches[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

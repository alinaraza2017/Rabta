import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/clock.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/partner_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../pipeline/domain/pipeline_stage.dart';
import '../../pipeline/domain/stage_id.dart';
import '../domain/partner.dart';
import '../domain/partner_filter.dart';
import 'partner_detail_view.dart';
import 'partner_providers.dart';

/// Searchable list; on tablets the selected partner opens next to it.
class PartnerListPane extends ConsumerStatefulWidget {
  const PartnerListPane({super.key});

  @override
  ConsumerState<PartnerListPane> createState() => _PartnerListPaneState();
}

class _PartnerListPaneState extends ConsumerState<PartnerListPane> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < AppSpacing.tabletBreakpoint - 80) {
        return PartnerList(
          onSelected: (p) => context.push('/partners/${p.id}'),
        );
      }
      final selected = _selectedId;
      return Row(
        children: [
          SizedBox(
            width: (constraints.maxWidth * 0.42).clamp(300, 420),
            child: PartnerList(
              selectedId: selected,
              onSelected: (p) => setState(() => _selectedId = p.id),
            ),
          ),
          const VerticalDivider(),
          Expanded(
            child: selected == null
                ? const EmptyState(
                    icon: Icons.touch_app_outlined,
                    title: 'Select a partner',
                    message: 'Details and history appear here.',
                  )
                : PartnerDetailView(
                    key: ValueKey(selected),
                    partnerId: selected,
                    onDeleted: () => setState(() => _selectedId = null),
                  ),
          ),
        ],
      );
    },
  );
}

class PartnerList extends ConsumerStatefulWidget {
  const PartnerList({super.key, required this.onSelected, this.selectedId});

  final ValueChanged<Partner> onSelected;
  final String? selectedId;

  @override
  ConsumerState<PartnerList> createState() => _PartnerListState();
}

class _PartnerListState extends ConsumerState<PartnerList> {
  static const _pageSize = 30;

  late final _search = TextEditingController(
    text: ref.read(partnerFilterProvider).query,
  );
  int _visible = _pageSize;
  bool _growing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _change(PartnerFilter Function(PartnerFilter f) change) {
    ref.read(partnerFilterProvider.notifier).update(change);
    setState(() => _visible = _pageSize);
  }

  bool _onScroll(ScrollNotification n, int total) {
    if (n.metrics.axis == Axis.vertical &&
        n.metrics.extentAfter < 400 &&
        !_growing &&
        _visible < total) {
      // One page per frame: metrics stay stale until the list is laid out.
      _growing = true;
      setState(() => _visible += _pageSize);
      WidgetsBinding.instance.addPostFrameCallback((_) => _growing = false);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(partnerFilterProvider);
    final now = ref.watch(clockProvider)();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            key: const Key('partner_search'),
            controller: _search,
            decoration: InputDecoration(
              hintText: 'Search name, contact, city or tag',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filter.isActive
                  ? IconButton(
                      tooltip: 'Clear filters',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        _change((_) => const PartnerFilter());
                      },
                    )
                  : null,
            ),
            onChanged: (v) => _change((f) => f.copyWith(query: v)),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _FilterChip<PartnerType>(
                  label: 'Type',
                  value: filter.type,
                  options: PartnerType.values,
                  labelOf: (t) => t.label,
                  onChanged: (v) => _change((f) => f.copyWith(type: () => v)),
                ),
                const SizedBox(width: 8),
                _FilterChip<StageId>(
                  label: 'Stage',
                  value: filter.stage,
                  options: StageId.values,
                  labelOf: (s) => PipelineStage.of(s).label,
                  onChanged: (v) => _change((f) => f.copyWith(stage: () => v)),
                ),
                const SizedBox(width: 8),
                _FilterChip<String>(
                  label: 'City',
                  value: filter.city,
                  options: ref.watch(partnerCitiesProvider),
                  labelOf: (c) => c,
                  onChanged: (v) => _change((f) => f.copyWith(city: () => v)),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: AsyncView<List<Partner>>(
            value: ref.watch(filteredPartnersProvider),
            onRetry: () => ref.invalidate(partnersProvider),
            data: (partners) {
              if (partners.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off,
                  title: 'No matches',
                  message: 'Try another search or clear the filters.',
                  actionLabel: 'Clear filters',
                  onAction: () {
                    _search.clear();
                    _change((_) => const PartnerFilter());
                  },
                );
              }
              return NotificationListener<ScrollNotification>(
                onNotification: (n) => _onScroll(n, partners.length),
                child: ListView.builder(
                  key: const Key('partner_list'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: _visible.clamp(0, partners.length),
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: PartnerCard(
                      partner: partners[i],
                      now: now,
                      selected: partners[i].id == widget.selectedId,
                      onTap: () => widget.onSelected(partners[i]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FilterChip<T extends Object> extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<T> options;
  final String Function(T value) labelOf;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(
        onPressed: () => onChanged(null),
        child: Text('Any ${label.toLowerCase()}'),
      ),
      for (final o in options)
        MenuItemButton(onPressed: () => onChanged(o), child: Text(labelOf(o))),
    ],
    builder: (_, controller, _) => FilterChip(
      label: Text(value == null ? label : labelOf(value!)),
      selected: value != null,
      showCheckmark: false,
      avatar: const Icon(Icons.arrow_drop_down, size: 18),
      onSelected: (_) =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
  );
}

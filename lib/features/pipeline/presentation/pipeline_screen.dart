import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/state_views.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/partner_list.dart';
import '../../partners/presentation/partner_providers.dart';
import 'pipeline_board.dart';

class PipelineScreen extends ConsumerStatefulWidget {
  const PipelineScreen({super.key});

  @override
  ConsumerState<PipelineScreen> createState() => _PipelineScreenState();
}

class _PipelineScreenState extends ConsumerState<PipelineScreen> {
  bool _board = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Pipeline'),
      actions: [
        IconButton(
          key: const Key('toggle_view'),
          tooltip: _board ? 'Show as list' : 'Show as board',
          icon: Icon(
            _board ? Icons.view_list_outlined : Icons.view_kanban_outlined,
          ),
          onPressed: () => setState(() => _board = !_board),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      key: const Key('add_partner'),
      heroTag: 'add_partner',
      icon: const Icon(Icons.add),
      label: const Text('Partner'),
      onPressed: () => context.push('/partners/new'),
    ),
    body: AsyncView<List<Partner>>(
      value: ref.watch(partnersProvider),
      onRetry: () => ref.invalidate(partnersProvider),
      data: (partners) {
        if (partners.isEmpty) {
          return EmptyState(
            icon: Icons.handshake_outlined,
            title: 'No partners yet',
            message:
                'Add the universities, brands and companies you want to '
                'work with.',
            actionLabel: 'Add your first partner',
            onAction: () => context.push('/partners/new'),
          );
        }
        return _board
            ? PipelineBoard(partners: partners)
            : const PartnerListPane();
      },
    ),
  );
}

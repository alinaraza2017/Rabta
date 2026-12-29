import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/ai/ai_service.dart';
import '../../../core/widgets/ai_draft_sheet.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../partners/domain/interaction.dart';
import '../../partners/domain/partner.dart';
import 'ai_providers.dart';

/// Review sheet for a message to [partner]. Approving opens WhatsApp or email
/// with the text prefilled and logs the interaction.
Future<void> showMessageDraft(
  BuildContext context,
  WidgetRef ref, {
  required Partner partner,
  required AiOutput<String> draft,
  required RegenerateDraft onRegenerate,
  String subject = '',
}) async {
  final channel = ValueNotifier(
    partner.phone.isEmpty && partner.email.isNotEmpty
        ? Channel.email
        : Channel.whatsapp,
  );
  final send = ref.read(sendApprovedMessageProvider);
  final sent = await showAppSheet<bool>(
    context,
    (_) => AiDraftSheet(
      title: 'Message to ${partner.name}',
      draft: draft.value,
      fromCache: draft.fromCache,
      onRegenerate: onRegenerate,
      approveLabel: 'Approve and open',
      options: _ChannelChoice(channel),
      onApprove: (text) => send(
        partner: partner,
        channel: channel.value,
        message: text,
        subject: subject,
      ),
    ),
  );
  if ((sent ?? false) && context.mounted) {
    context.showSuccess('Opened ${channel.value.label} and logged it');
  }
}

class _ChannelChoice extends StatelessWidget {
  const _ChannelChoice(this.channel);
  final ValueNotifier<Channel> channel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: ValueListenableBuilder(
      valueListenable: channel,
      builder: (_, selected, _) => Wrap(
        spacing: 8,
        children: [
          for (final c in const [Channel.whatsapp, Channel.email])
            ChoiceChip(
              label: Text(c.label),
              selected: selected == c,
              onSelected: (_) => channel.value = c,
            ),
        ],
      ),
    ),
  );
}

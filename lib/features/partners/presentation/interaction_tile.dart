import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../domain/interaction.dart';

IconData channelIcon(Channel channel) => switch (channel) {
  Channel.whatsapp => Icons.chat_outlined,
  Channel.email => Icons.mail_outline,
  Channel.instagram => Icons.camera_alt_outlined,
  Channel.call => Icons.call_outlined,
  Channel.meeting => Icons.groups_outlined,
};

class InteractionTile extends StatelessWidget {
  const InteractionTile({
    super.key,
    required this.interaction,
    this.showPartner = false,
    this.onTap,
  });

  final Interaction interaction;
  final bool showPartner;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inbound = interaction.direction == Direction.inbound;
    final verb = inbound ? 'Reply' : 'Outreach';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: (inbound ? c.ai : c.primary).withValues(alpha: 0.12),
        child: Icon(
          channelIcon(interaction.channel),
          size: 18,
          color: inbound ? c.ai : c.primary,
        ),
      ),
      title: Text(
        showPartner
            ? interaction.partnerName
            : '$verb · ${interaction.channel.label}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      subtitle: Text(
        [
          if (showPartner) '$verb · ${interaction.channel.label}',
          if (interaction.note.isNotEmpty) interaction.note,
        ].join('\n'),
        maxLines: showPartner ? 2 : 4,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        Dates.short(interaction.date),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/services/clock.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/partner_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/partner_providers.dart';
import '../domain/event.dart';
import 'event_providers.dart';

/// Calendar of events (emerald dots) and follow-up dates (gold dots).
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  late DateTime _day = Dates.dateOnly(ref.read(clockProvider)());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Events')),
    floatingActionButton: FloatingActionButton.extended(
      key: const Key('add_event'),
      heroTag: 'add_event',
      icon: const Icon(Icons.add),
      label: const Text('Event'),
      onPressed: () => context.push('/events/new'),
    ),
    body: AsyncView<List<Event>>(
      value: ref.watch(eventsProvider),
      onRetry: () => ref.invalidate(eventsProvider),
      data: (events) {
        final byDay = <DateTime, List<Object>>{};
        for (final e in events) {
          (byDay[Dates.dateOnly(e.date)] ??= []).add(e);
        }
        for (final p
            in ref.watch(partnersProvider).value ?? const <Partner>[]) {
          if (p.nextFollowUpAt case final next?) {
            (byDay[Dates.dateOnly(next)] ??= []).add(p);
          }
        }
        final now = ref.watch(clockProvider)();
        final calendar = _Calendar(
          day: _day,
          now: now,
          itemsOf: (d) => byDay[Dates.dateOnly(d)] ?? const [],
          onSelected: (d) => setState(() => _day = Dates.dateOnly(d)),
        );
        final agenda = _agenda(byDay[_day] ?? const [], events, now);
        return LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth < AppSpacing.tabletBreakpoint - 80
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [calendar, const SizedBox(height: 16), ...agenda],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: calendar,
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(0, 16, 16, 96),
                        children: agenda,
                      ),
                    ),
                  ],
                ),
        );
      },
    ),
  );

  List<Widget> _agenda(List<Object> items, List<Event> events, DateTime now) {
    final title = Theme.of(context).textTheme.titleMedium;
    final upcoming = events
        .where((e) => Dates.daysBetween(now, e.date) >= 0)
        .take(5);
    Widget pad(Widget child) =>
        Padding(padding: const EdgeInsets.only(bottom: 8), child: child);
    return [
      pad(Text(Dates.day(_day), style: title)),
      if (items.isEmpty)
        pad(
          Text(
            'Nothing planned on this day.',
            style: TextStyle(color: context.colors.textSecondary),
          ),
        ),
      for (final item in items)
        pad(switch (item) {
          final Event e => EventCard(event: e, now: now),
          final Partner p => PartnerCard(
            partner: p,
            now: now,
            onTap: () => context.push('/partners/${p.id}'),
          ),
          _ => const SizedBox.shrink(),
        }),
      const SizedBox(height: 8),
      pad(Text('Upcoming events', style: title)),
      if (upcoming.isEmpty)
        EmptyState(
          icon: Icons.event_outlined,
          title: 'No upcoming events',
          actionLabel: 'Create an event',
          onAction: () => context.push('/events/new'),
        ),
      for (final e in upcoming) pad(EventCard(event: e, now: now)),
    ];
  }
}

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.now});
  final Event event;
  final DateTime now;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(Icons.event, color: context.colors.primary),
      title: Text(
        event.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      subtitle: Text(
        [
          Dates.day(event.date),
          if (event.venue.isNotEmpty) event.venue,
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        Dates.relative(event.date, now),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      onTap: () => context.push('/events/${event.id}'),
    ),
  );
}

class _Calendar extends StatefulWidget {
  const _Calendar({
    required this.day,
    required this.now,
    required this.itemsOf,
    required this.onSelected,
  });

  final DateTime day;
  final DateTime now;
  final List<Object> Function(DateTime day) itemsOf;
  final ValueChanged<DateTime> onSelected;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  late DateTime _focused = widget.day;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    TextStyle style(Color color) => AppTextStyles.body.copyWith(color: color);
    BoxDecoration circle(Color color) =>
        BoxDecoration(color: color, shape: BoxShape.circle);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        // table_calendar's own header uses Flutter's legacy Material widgets,
        // which cannot find a material_ui ancestor, so we draw the header.
        child: Column(
          children: [
            _header(),
            TableCalendar<Object>(
              firstDay: DateTime(widget.now.year - 2),
              lastDay: DateTime(widget.now.year + 2, 12, 31),
              currentDay: widget.now,
              focusedDay: _focused,
              selectedDayPredicate: (d) => isSameDay(d, widget.day),
              eventLoader: widget.itemsOf,
              onDaySelected: (selected, focused) {
                setState(() => _focused = focused);
                widget.onSelected(selected);
              },
              onPageChanged: (d) => setState(() => _focused = d),
              rowHeight: 44,
              daysOfWeekHeight: 24,
              startingDayOfWeek: StartingDayOfWeek.monday,
              availableGestures: AvailableGestures.horizontalSwipe,
              headerVisible: false,
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: AppTextStyles.caption.copyWith(
                  color: c.textSecondary,
                ),
                weekendStyle: AppTextStyles.caption.copyWith(
                  color: c.textSecondary,
                ),
              ),
              calendarStyle: CalendarStyle(
                defaultTextStyle: style(c.textPrimary),
                weekendTextStyle: style(c.textPrimary),
                outsideTextStyle: style(c.border),
                todayDecoration: circle(c.primaryContainer),
                todayTextStyle: style(c.textPrimary),
                selectedDecoration: circle(c.primary),
                selectedTextStyle: style(c.onPrimary),
              ),
              calendarBuilders: CalendarBuilders(
                markerBuilder: (_, _, items) => items.isEmpty
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (items.any((i) => i is Event)) _dot(c.success),
                          if (items.any((i) => i is Partner)) _dot(c.accent),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _turn(int months) => setState(() {
    final target = DateTime(_focused.year, _focused.month + months);
    if (!target.isBefore(DateTime(widget.now.year - 2)) &&
        !target.isAfter(DateTime(widget.now.year + 2, 12, 31))) {
      _focused = target;
    }
  });

  Widget _header() => Row(
    children: [
      IconButton(
        tooltip: 'Previous month',
        icon: const Icon(Icons.chevron_left),
        onPressed: () => _turn(-1),
      ),
      Expanded(
        child: Text(
          Dates.month(_focused),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      IconButton(
        tooltip: 'Next month',
        icon: const Icon(Icons.chevron_right),
        onPressed: () => _turn(1),
      ),
    ],
  );

  Widget _dot(Color color) => Container(
    width: 6,
    height: 6,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

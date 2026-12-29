import 'dart:math';

import '../../features/events/domain/event.dart';
import '../../features/mou/domain/mou.dart';
import '../../features/partners/domain/interaction.dart';
import '../../features/partners/domain/partner.dart';
import '../../features/pipeline/domain/stage_id.dart';
import '../../features/tasks/domain/task_item.dart';

/// Every seeded document id starts with this, so clearing is safe.
const demoPrefix = 'demo_';

/// Realistic but invented Pakistani data. The same [seed] always gives the
/// same data. Pure Dart: also used by `tool/seed/seed.dart`.
class DemoData {
  DemoData(
    this.now, {
    int partnerCount = 150,
    int interactionCount = 600,
    int eventCount = 12,
    int mouCount = 20,
    int taskCount = 40,
    int seed = 7,
  }) : _random = Random(seed) {
    final drafts = [for (var i = 0; i < partnerCount; i++) _partner(i)];
    _addInteractions(drafts, interactionCount);
    events = [for (var i = 0; i < eventCount; i++) _event(i, eventCount)];
    mous = [for (var i = 0; i < mouCount; i++) _mou(i)];
    tasks = [for (var i = 0; i < taskCount; i++) _task(i)];
  }

  final DateTime now;
  final Random _random;
  late final List<Partner> partners;
  late final List<Interaction> interactions;
  late final List<Event> events;
  late final List<Mou> mous;
  late final List<TaskItem> tasks;

  static const cities = [
    'Lahore',
    'Karachi',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Multan',
    'Peshawar',
  ];
  static const _names = {
    PartnerType.university: [
      'Institute of Technology',
      'University of Applied Sciences',
      'School of Business',
      'College of Computing',
      'Engineering University',
    ],
    PartnerType.foodBrand: [
      'Biryani Co.',
      'Chai House',
      'Burger Lab',
      'Tikka Junction',
      'Sweets & Bakers',
    ],
    PartnerType.techCompany: [
      'Softworks',
      'Cloud Labs',
      'Data Systems',
      'Pixel Studio',
      'Robotics',
    ],
    PartnerType.society: [
      'Developers Circle',
      'Literary Society',
      'Entrepreneurs Club',
      'Photography Society',
      'Debating Union',
    ],
    PartnerType.other: ['Print House', 'Event Rentals', 'Media Group'],
  };
  static const _people = [
    'Ahmed Raza',
    'Fatima Noor',
    'Bilal Khan',
    'Ayesha Malik',
    'Usman Tariq',
    'Hira Siddiqui',
    'Hamza Sheikh',
    'Zainab Iqbal',
    'Saad Qureshi',
    'Maryam Javed',
  ];
  static const _outbound = [
    'Introduced our community and shared the event calendar.',
    'Sent the sponsorship deck and asked for a short call.',
    'Followed up on the stall layout and timings.',
    'Asked for confirmation of the venue dates.',
    'Shared last year\'s attendance numbers.',
  ];
  static const _inbound = [
    'Interested, asked for more details about the audience.',
    'Wants to discuss budget with their team first.',
    'Asked us to send the proposal by email.',
    'Happy with the plan, wants to talk about branding.',
  ];
  static const _events = [
    'Tech Career Fair',
    'Food Street Festival',
    'Startup Weekend',
    'AI Study Jam',
    'Women in Tech Meetup',
    'Hackathon',
  ];

  T _pick<T>(List<T> items) => items[_random.nextInt(items.length)];

  static DateTime _shift(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days, 11);

  final _nameCounts = <String, int>{};

  Partner _partner(int i) {
    final type = _pick(PartnerType.values);
    final city = _pick(cities);
    final base = '$city ${_pick(_names[type]!)}';
    // A repeated name gets a branch number.
    final n = _nameCounts.update(base, (n) => n + 1, ifAbsent: () => 1);
    final name = n == 1 ? base : '$base $n';
    final handle = name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '');
    return Partner(
      id: '${demoPrefix}p$i',
      name: name,
      type: type,
      createdAt: _shift(now, -200 + i % 100),
      contactPerson: _pick(_people),
      // 0399 is not an assigned mobile prefix, so nobody real gets messaged.
      phone: '0399${(1000000 + i * 37).toString().padLeft(7, '0')}',
      email: 'contact@$handle.example',
      instagramUrl: 'https://instagram.com/$handle',
      city: city,
      tags: [
        if (_random.nextInt(4) == 0) 'priority',
        if (_random.nextInt(3) == 0) 'sponsor',
      ],
      notes: _random.nextInt(3) == 0 ? 'Met at a community meetup.' : '',
      stage: _pick(StageId.values),
    );
  }

  /// Creates interactions first, then derives the partner dates from them so
  /// that seeded partners look exactly like ones used through the app.
  void _addInteractions(List<Partner> drafts, int count) {
    final contacted = [
      for (final p in drafts)
        if (p.stage != StageId.toContact) p,
    ];
    final last = <String, DateTime>{};
    final lastReply = <String, DateTime>{};
    interactions = [
      if (contacted.isNotEmpty)
        for (var i = 0; i < count; i++)
          () {
            final p = contacted[i % contacted.length];
            final canReply = p.stage != StageId.contacted;
            final inbound = canReply && i >= contacted.length && i.isOdd;
            final date = _shift(now, -_random.nextInt(i.isEven ? 6 : 90));
            void keepLatest(Map<String, DateTime> map) {
              final old = map[p.id];
              if (old == null || date.isAfter(old)) map[p.id] = date;
            }

            keepLatest(last);
            if (inbound) keepLatest(lastReply);
            return Interaction(
              id: '${demoPrefix}i$i',
              partnerId: p.id,
              partnerName: p.name,
              channel: _pick(Channel.values),
              direction: inbound ? Direction.inbound : Direction.outbound,
              date: date,
              note: _pick(inbound ? _inbound : _outbound),
            );
          }(),
    ];
    partners = [
      for (final p in drafts)
        p.copyWith(
          lastContactAt: last[p.id],
          lastReplyAt: lastReply[p.id],
          nextFollowUpAt: _followUp(p.stage, last[p.id]),
        ),
    ];
  }

  static DateTime? _followUp(StageId stage, DateTime? last) {
    final days = switch (stage) {
      StageId.contacted => 3,
      StageId.replied => 2,
      StageId.negotiating => 1,
      _ => null,
    };
    return days == null || last == null ? null : _shift(last, days);
  }

  Event _event(int i, int count) {
    // Spread evenly over the last and next six months.
    final offset = -180 + (360 * i / max(1, count - 1)).round();
    final city = _pick(cities);
    return Event(
      id: '${demoPrefix}e$i',
      title: '$city ${_events[i % _events.length]}',
      date: _shift(now, offset),
      venue: '$city Expo Hall ${1 + _random.nextInt(4)}',
      budget: (50 + _random.nextInt(450)) * 1000,
      description:
          'A one-day community event with talks, stalls and '
          'networking for students and young professionals.',
      partnerIds: {
        for (var n = 0; n < 6 && partners.isNotEmpty; n++) _pick(partners).id,
      }.toList(),
    );
  }

  Mou _mou(int i) {
    final signed = [
      for (final p in partners)
        if (p.stage == StageId.mouSigned || p.stage == StageId.delivered) p,
    ];
    final status = i < 12 && signed.isNotEmpty
        ? MouStatus.signed
        : (i.isEven ? MouStatus.draft : MouStatus.sent);
    final p = status == MouStatus.signed
        ? signed[i % signed.length]
        : _pick(partners);
    final event = events.isEmpty ? null : _pick(events);
    final start = _shift(now, -60 + i * 4);
    return Mou(
      id: '${demoPrefix}m$i',
      partnerId: p.id,
      partnerName: p.name,
      partnerType: p.type,
      organisation: 'Rabta Demo Community',
      startDate: start,
      endDate: _shift(start, 90),
      createdAt: _shift(start, -7),
      eventId: event?.id,
      eventTitle: event?.title ?? '',
      deliverables: const ['Brand visibility', 'One stall', 'Two volunteers'],
      ourObligations: const [
        'Provide a stall and brand visibility at the event.',
        'Share the event plan two weeks in advance.',
      ],
      partnerObligations: const [
        'Set up the stall before the event opens.',
        'Name one contact person for coordination.',
      ],
      terms: const [
        'Changes must be agreed in writing by both parties.',
        'Either party may withdraw with 14 days of written notice.',
      ],
      status: status,
      signedAt: status == MouStatus.signed ? start : null,
    );
  }

  TaskItem _task(int i) => TaskItem(
    id: '${demoPrefix}t$i',
    title: _pick(const [
      'Send the proposal',
      'Confirm the stall size',
      'Share branding files',
      'Book the hall',
      'Arrange a call',
    ]),
    createdAt: _shift(now, -10),
    dueDate: _shift(now, -5 + _random.nextInt(25)),
    partnerId: partners.isEmpty ? null : _pick(partners).id,
    done: i % 4 == 0,
  );
}

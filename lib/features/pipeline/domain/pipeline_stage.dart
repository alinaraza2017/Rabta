import 'dart:ui';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../followups/domain/follow_up_strategy.dart';
import 'stage_id.dart';

/// State pattern: each pipeline stage is a class that knows its label, colour,
/// which stages may follow it, and how its follow-ups are timed.
///
/// Adding a stage means adding one class, not editing several switches.
abstract class PipelineStage {
  const PipelineStage();

  StageId get id;
  String get label;
  Color get color;
  Set<StageId> get allowedNext;

  /// Null for stages that need no follow-up.
  FollowUpStrategy? get followUpStrategy => null;

  bool canMoveTo(StageId next) => allowedNext.contains(next);

  /// Returns the next state or throws [InvalidStageTransitionException].
  PipelineStage transitionTo(StageId next) {
    final target = PipelineStage.of(next);
    if (!canMoveTo(next)) {
      throw InvalidStageTransitionException(label, target.label);
    }
    return target;
  }

  /// All stages in board order.
  static const List<PipelineStage> all = [
    ToContactStage(),
    ContactedStage(),
    RepliedStage(),
    NegotiatingStage(),
    MouSignedStage(),
    DeliveredStage(),
    LostStage(),
  ];

  static PipelineStage of(StageId id) => all[id.index];
}

class ToContactStage extends PipelineStage {
  const ToContactStage();

  @override
  StageId get id => StageId.toContact;
  @override
  String get label => 'To contact';
  @override
  Color get color => AppColors.stageToContact;
  @override
  Set<StageId> get allowedNext => const {
    StageId.contacted,
    StageId.replied,
    StageId.lost,
  };
}

class ContactedStage extends PipelineStage {
  const ContactedStage();

  @override
  StageId get id => StageId.contacted;
  @override
  String get label => 'Contacted';
  @override
  Color get color => AppColors.stageContacted;
  @override
  Set<StageId> get allowedNext => const {
    StageId.replied,
    StageId.negotiating,
    StageId.lost,
  };
  @override
  FollowUpStrategy get followUpStrategy => const ColdLeadStrategy();
}

class RepliedStage extends PipelineStage {
  const RepliedStage();

  @override
  StageId get id => StageId.replied;
  @override
  String get label => 'Replied';
  @override
  Color get color => AppColors.stageReplied;
  @override
  Set<StageId> get allowedNext => const {
    StageId.negotiating,
    StageId.mouSigned,
    StageId.lost,
  };
  @override
  FollowUpStrategy get followUpStrategy => const WarmLeadStrategy();
}

class NegotiatingStage extends PipelineStage {
  const NegotiatingStage();

  @override
  StageId get id => StageId.negotiating;
  @override
  String get label => 'Negotiating';
  @override
  Color get color => AppColors.stageNegotiating;
  @override
  Set<StageId> get allowedNext => const {
    StageId.replied,
    StageId.mouSigned,
    StageId.lost,
  };
  @override
  FollowUpStrategy get followUpStrategy => const NegotiationStrategy();
}

class MouSignedStage extends PipelineStage {
  const MouSignedStage();

  @override
  StageId get id => StageId.mouSigned;
  @override
  String get label => 'MOU signed';
  @override
  Color get color => AppColors.stageMouSigned;
  @override
  Set<StageId> get allowedNext => const {StageId.delivered, StageId.lost};
}

/// A delivered partner can be negotiated with again for the next event.
class DeliveredStage extends PipelineStage {
  const DeliveredStage();

  @override
  StageId get id => StageId.delivered;
  @override
  String get label => 'Delivered';
  @override
  Color get color => AppColors.stageDelivered;
  @override
  Set<StageId> get allowedNext => const {StageId.negotiating};
}

/// Lost partners can be reopened.
class LostStage extends PipelineStage {
  const LostStage();

  @override
  StageId get id => StageId.lost;
  @override
  String get label => 'Lost';
  @override
  Color get color => AppColors.stageLost;
  @override
  Set<StageId> get allowedNext => const {StageId.toContact, StageId.contacted};
}

import 'dart:ui';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../followups/domain/follow_up_strategy.dart';
import 'stage_id.dart';

/// All stage behaviour, keyed by [StageId].
abstract final class StageRules {
  static String label(StageId id) {
    switch (id) {
      case StageId.toContact:
        return 'To contact';
      case StageId.contacted:
        return 'Contacted';
      case StageId.replied:
        return 'Replied';
      case StageId.negotiating:
        return 'Negotiating';
      case StageId.mouSigned:
        return 'MOU signed';
      case StageId.delivered:
        return 'Delivered';
      case StageId.lost:
        return 'Lost';
    }
  }

  static Color color(StageId id) {
    switch (id) {
      case StageId.toContact:
        return AppColors.stageToContact;
      case StageId.contacted:
        return AppColors.stageContacted;
      case StageId.replied:
        return AppColors.stageReplied;
      case StageId.negotiating:
        return AppColors.stageNegotiating;
      case StageId.mouSigned:
        return AppColors.stageMouSigned;
      case StageId.delivered:
        return AppColors.stageDelivered;
      case StageId.lost:
        return AppColors.stageLost;
    }
  }

  static Set<StageId> allowedNext(StageId id) {
    switch (id) {
      case StageId.toContact:
        return {StageId.contacted, StageId.replied, StageId.lost};
      case StageId.contacted:
        return {StageId.replied, StageId.negotiating, StageId.lost};
      case StageId.replied:
        return {StageId.negotiating, StageId.mouSigned, StageId.lost};
      case StageId.negotiating:
        return {StageId.replied, StageId.mouSigned, StageId.lost};
      case StageId.mouSigned:
        return {StageId.delivered, StageId.lost};
      case StageId.delivered:
        return {StageId.negotiating};
      case StageId.lost:
        return {StageId.toContact, StageId.contacted};
    }
  }

  static FollowUpStrategy? followUpStrategy(StageId id) {
    switch (id) {
      case StageId.toContact:
      case StageId.contacted:
        return const ColdLeadStrategy();
      case StageId.replied:
        return const WarmLeadStrategy();
      case StageId.negotiating:
        return const NegotiationStrategy();
      case StageId.mouSigned:
      case StageId.delivered:
      case StageId.lost:
        return null;
    }
  }

  static StageId move(StageId from, StageId to) {
    if (!allowedNext(from).contains(to)) {
      throw InvalidStageTransitionException(label(from), label(to));
    }
    return to;
  }
}

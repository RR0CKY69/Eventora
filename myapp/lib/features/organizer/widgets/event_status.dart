import '../../../core/widgets/status_badge.dart';
import '../../events/models/event.dart';

StatusBadge eventStatusBadge(Event event) {
  if (event.status == 'draft') {
    return const StatusBadge(label: 'Draft', tone: BadgeTone.grey);
  }
  if (event.status == 'cancelled') {
    return const StatusBadge(label: 'Cancelled', tone: BadgeTone.red);
  }
  if (event.isFull) {
    return const StatusBadge(label: 'Full', tone: BadgeTone.red);
  }
  if (event.startsAt.isBefore(DateTime.now())) {
    return const StatusBadge(label: 'Past', tone: BadgeTone.grey);
  }
  return const StatusBadge(label: 'Upcoming', tone: BadgeTone.mint);
}

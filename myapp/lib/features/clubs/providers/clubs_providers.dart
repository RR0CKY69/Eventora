import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/clubs_repository.dart';
import '../models/club.dart';

final clubsRepositoryProvider = Provider<ClubsRepository>(
  (ref) => ClubsRepository(ref.watch(apiClientProvider)),
);

final clubsProvider = FutureProvider<List<Club>>(
  (ref) => ref.watch(clubsRepositoryProvider).list(),
);

final followedClubsProvider = FutureProvider<List<Club>>((ref) {
  // Rebuild whenever the session changes so follows never leak between accounts.
  ref.watch(authControllerProvider.select((state) => state.token));
  return ref.watch(clubsRepositoryProvider).followed();
});

final followedClubIdsProvider = Provider<Set<String>>(
  (ref) =>
      ref
          .watch(followedClubsProvider)
          .value
          ?.map((club) => club.id)
          .toSet() ??
      const <String>{},
);

Future<void> toggleClubFollow(WidgetRef ref, String clubId) async {
  final following = ref.read(followedClubIdsProvider).contains(clubId);
  await ref
      .read(clubsRepositoryProvider)
      .setFollowing(clubId, following: !following);
  ref.invalidate(followedClubsProvider);
  ref.invalidate(clubsProvider);
}

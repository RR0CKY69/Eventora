import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Seam for push/local notifications.
///
/// Push notifications (Firebase Cloud Messaging) are not configured yet - no
/// external service has been set up for Eventora. The app depends on this
/// interface so a real implementation can be plugged in later without touching
/// feature code. The current implementation is intentionally a no-op.
abstract class NotificationService {
  Future<void> initialize();

  Future<bool> requestPermission();

  Future<void> showLocal({required String title, required String body});
}

class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> showLocal({required String title, required String body}) async {}
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => const NoopNotificationService(),
);

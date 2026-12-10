import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _emailDigestKey = 'notif_email_digest';
const _pushNotificationsKey = 'notif_push_enabled';

class NotificationPreferences extends Equatable {
  final bool emailDigest;
  final bool pushNotifications;

  const NotificationPreferences({this.emailDigest = true, this.pushNotifications = true});

  NotificationPreferences copyWith({bool? emailDigest, bool? pushNotifications}) {
    return NotificationPreferences(
      emailDigest: emailDigest ?? this.emailDigest,
      pushNotifications: pushNotifications ?? this.pushNotifications,
    );
  }

  @override
  List<Object?> get props => [emailDigest, pushNotifications];
}

final notificationPreferencesProvider =
    NotifierProvider<NotificationPreferencesNotifier, NotificationPreferences>(
  NotificationPreferencesNotifier.new,
);

class NotificationPreferencesNotifier extends Notifier<NotificationPreferences> {
  @override
  NotificationPreferences build() {
    Future.microtask(_load);
    return const NotificationPreferences();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = NotificationPreferences(
      emailDigest: prefs.getBool(_emailDigestKey) ?? true,
      pushNotifications: prefs.getBool(_pushNotificationsKey) ?? true,
    );
  }

  Future<void> setEmailDigest(bool enabled) async {
    state = state.copyWith(emailDigest: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_emailDigestKey, enabled);
  }

  Future<void> setPushNotifications(bool enabled) async {
    state = state.copyWith(pushNotifications: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pushNotificationsKey, enabled);
  }
}

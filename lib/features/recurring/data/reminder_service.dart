import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../l10n/app_localizations.dart';
import '../domain/recurring.dart';

const _reminderHour = 9;

/// Local reminders on due dates. Delivery is inexact: the OS decides when.
class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _ready = _initialize();
  Future<void> _last = Future.value();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _initialize() async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  /// Returns false when the user has denied notifications, and on the web,
  /// where scheduled notifications are not supported.
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await _ready;
    return await _android?.requestNotificationsPermission() ??
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true) ??
        false;
  }

  /// Replaces all pending reminders with the next one of each rule.
  Future<void> sync(List<RecurringRule> rules, AppLocalizations l10n) =>
      _last = _last.then((_) async {
        try {
          await _sync(rules, l10n);
        } on Object catch (e) {
          // Reminders are a convenience and must never break the app.
          debugPrint('Reminders not scheduled: $e');
        }
      });

  Future<void> _sync(List<RecurringRule> rules, AppLocalizations l10n) async {
    if (kIsWeb) return;
    await _ready;
    // Looked up every time because the device may have changed zones.
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object catch (e) {
      // The UTC fallback still represents the correct instant.
      debugPrint('Unknown time zone: $e');
    }
    await _plugin.cancelAllPendingNotifications();
    final now = DateTime.now();
    for (final rule in rules.where((r) => r.active && r.remind)) {
      DateTime at(int n) {
        final d = rule.occurrence(n);
        return DateTime(d.year, d.month, d.day, _reminderHour);
      }

      var n = rule.nextIndex;
      while (!at(n).isAfter(now)) {
        n++;
      }
      await _plugin.zonedSchedule(
        id: rule.id,
        scheduledDate: tz.TZDateTime.from(at(n), tz.local),
        title: l10n.reminderTitle(rule.name),
        body: l10n.reminderBody,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'recurring',
            l10n.reminderChannel,
            // Amounts stay out of the notification, and the name off the lock
            // screen.
            visibility: NotificationVisibility.private,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}

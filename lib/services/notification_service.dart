import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
      },
    );
  }

  Future<void> showNotification({
    int id = 0,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'bus_booking_channel',
      'Bus Booking Notifications',
      channelDescription: 'Notifications for bus ticket bookings and updates',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: payload,
    );
  }

  Future<void> showBookingSuccessNotification(String busNumber, String route) async {
    await showNotification(
      title: 'Booking Confirmed! 🚌',
      body: 'Your ticket for $busNumber on route $route is confirmed. Have a safe journey!',
    );
  }

  Future<void> scheduleTripReminder(String busNumber, DateTime departureTime) async {
    // In a real app, we'd use timezone aware scheduling
    // For now, we'll simulate a reminder after 10 seconds for demo purposes
    await Future.delayed(const Duration(seconds: 10));
    await showNotification(
      id: 1,
      title: 'Trip Reminder 🕒',
      body: 'Your bus $busNumber is departing soon. Please be at the boarding point 15 mins early.',
    );
  }
}

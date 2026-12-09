import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/notifications/data/notification_service.dart';
import '../../features/widget/data/widget_service.dart';

final notificationServiceProvider = Provider((ref) => NotificationService());
final widgetServiceProvider = Provider((ref) => WidgetService());
final integrationErrorProvider = NotifierProvider<IntegrationError, String?>(
  IntegrationError.new,
);

class IntegrationError extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? value) {
    state = value;
  }
}

enum NotificationPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  limited,
  provisional;

  bool get isAllowed =>
      this == granted || this == limited || this == provisional;
}

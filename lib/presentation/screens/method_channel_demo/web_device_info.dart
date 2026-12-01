import 'package:web/web.dart' as web;

String getWebDeviceInfo() {
  return 'Browser API: ${web.window.navigator.userAgent}';
}

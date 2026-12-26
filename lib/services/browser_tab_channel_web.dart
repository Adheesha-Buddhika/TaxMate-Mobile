
import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;

class BrowserTabChannel {
  static const String _storageKey =
      'taxmate_password_reset_handoff';

  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  late final StreamSubscription<html.StorageEvent> _subscription;

  BrowserTabChannel() {
    _subscription = html.window.onStorage.listen((event) {
      print('TAXMATE: Storage event received');
      print('TAXMATE: Key = ${event.key}');
      print('TAXMATE: New value = ${event.newValue}');

      if (event.key != _storageKey || event.newValue == null) {
        return;
      }

      try {
        final data = jsonDecode(event.newValue!);
        final token = data['token'];

        if (token is String && token.isNotEmpty) {
          print('TAXMATE: Reset token received successfully');
          _controller.add(token);
        }
      } catch (e) {
        print('TAXMATE: Error reading token: $e');
      }
    });
  }

  Stream<String> get tokens => _controller.stream;

  void send(String token) {
    print('TAXMATE: Sending reset token');

    final message = jsonEncode({
      'token': token,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });

    try {
      html.window.localStorage[_storageKey] = message;

      print('TAXMATE: Token written to localStorage');
    } catch (e) {
      print('TAXMATE: Error sending token: $e');
    }
  }

  void dispose() {
    _subscription.cancel();
    _controller.close();
  }
}

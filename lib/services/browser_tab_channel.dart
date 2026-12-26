
import 'browser_tab_channel_stub.dart'
    if (dart.library.html) 'browser_tab_channel_web.dart' as platform;

class BrowserTabChannel {
  final platform.BrowserTabChannel _channel =
      platform.BrowserTabChannel();

  Stream<String> get tokens => _channel.tokens;

  void send(String token) {
    _channel.send(token);
  }

  void dispose() {
    _channel.dispose();
  }
}

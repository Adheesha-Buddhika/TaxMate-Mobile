
class BrowserTabChannel {
  Stream<String> get tokens => const Stream<String>.empty();

  void send(String token) {}

  void dispose() {}
}

/// A form could not be sent, with the sentence to show the customer (the
/// server's own, or why the phone could not send it).
class CustomerSendRefused implements Exception {
  const CustomerSendRefused(this.message);

  final String message;

  @override
  String toString() => message;
}

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

class CancellablePdfLoader {
  HttpClientRequest? _request;
  bool _cancelled = false;

  Future<Uint8List> load(String url) async {
    _cancelled = false;
    final client = HttpClient();

    try {
      _request = await client.getUrl(Uri.parse(url));
      final response = await _request!.close();

      final bytes = <int>[];
      await for (final chunk in response) {
        if (_cancelled) throw Exception("PDF load cancelled");
        bytes.addAll(chunk);
      }

      return Uint8List.fromList(bytes);
    } finally {
      client.close(force: true);
    }
  }

  void cancel() {
    _cancelled = true;
    _request?.abort();
  }
}

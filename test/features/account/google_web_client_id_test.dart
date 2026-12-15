import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/features/account/account_dependencies.dart';

void main() {
  test('the Android web client id matches google-services.json', () {
    final services =
        jsonDecode(File('android/app/google-services.json').readAsStringSync())
            as Map<String, dynamic>;
    final webClientIds = [
      for (final client in services['client'] as List<dynamic>)
        for (final oauth
            in (client as Map<String, dynamic>)['oauth_client']
                as List<dynamic>)
          if ((oauth as Map<String, dynamic>)['client_type'] == 3)
            oauth['client_id'],
    ];

    expect(webClientIds, contains(googleWebClientId));
  });
}

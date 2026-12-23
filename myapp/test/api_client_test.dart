import 'package:campus_connect/core/api/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('production API URL is HTTPS', () {
    expect(ApiClient.productionUrl, startsWith('https://'));
    expect(ApiClient.productionUrl, isNot(contains('localhost')));
    expect(ApiClient.productionUrl, isNot(contains('10.0.2.2')));
  });

  test('debug/test builds never default to the production API', () {
    // kReleaseMode is false under flutter test, so the local defaults apply.
    expect(ApiClient.defaultBaseUrl, isNot(ApiClient.productionUrl));
  });
}

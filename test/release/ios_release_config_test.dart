import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Returns every distinct first-group match of [pattern] in [source].
///
/// Returns an empty set when nothing matches. Runs in O(n) over [source].
///
/// Example: `matches('id = a; id = b;', RegExp(r'id = (\w);'))` is `{'a', 'b'}`.
Set<String> matches(String source, RegExp pattern) => {
  for (final match in pattern.allMatches(source)) match.group(1)!,
};

/// Checks the iOS release settings that otherwise only fail on the cloud Mac,
/// or after the upload to Apple. They are plain text checks, so they run on
/// Windows too.
void main() {
  final codemagic = File('codemagic.yaml').readAsStringSync();
  final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();
  final project = File('ios/Runner.xcodeproj/project.pbxproj')
      .readAsStringSync();
  final pubspec = File('pubspec.yaml').readAsStringSync();

  test('cloud build signs the same bundle ID that Xcode builds', () {
    final signed = matches(codemagic, RegExp(r'BUNDLE_ID: (\S+)'));
    final built = matches(
      project,
      RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);'),
    ).where((id) => !id.endsWith('.RunnerTests')).toSet();

    expect(signed, hasLength(1));
    expect(built, signed);
  });

  test('pubspec.yaml is the only place the version is set', () {
    expect(
      pubspec,
      contains(RegExp(r'^version: \d+\.\d+\.\d+\+\d+\s*$', multiLine: true)),
    );
    expect(infoPlist, contains(r'<string>$(FLUTTER_BUILD_NAME)</string>'));
    expect(infoPlist, contains(r'<string>$(FLUTTER_BUILD_NUMBER)</string>'));
  });

  test('uploads answer the export-compliance question', () {
    expect(
      infoPlist,
      contains(RegExp(r'<key>ITSAppUsesNonExemptEncryption</key>\s*<false/>')),
    );
  });

  test('a build can never submit itself to App Review', () {
    expect(codemagic, contains('submit_to_app_store: false'));
    expect(codemagic, isNot(contains('submit_to_app_store: true')));
    expect(codemagic, isNot(contains('triggering:')));
  });
}

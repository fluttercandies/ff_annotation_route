# example_go_router

A Flutter example for the generated route metadata and GoRouter integration.

## SDK and design library compatibility

This unpublished example uses GoRouter 18 and the standalone Material and
Cupertino packages. Its minimum SDK is Flutter 3.44 / Dart 3.12.
GoRouter 17.5 introduced route metadata, which the example's lifecycle
service uses; older SDKs can resolve earlier GoRouter versions that cannot
compile that code. GoRouter 18 also uses the standalone design libraries,
so the sample uses the same widget types rather than mixing old and new
design systems. These requirements apply to this example only; they do
not change the command-line generator or published route libraries.

Run the example with `flutter run`, or validate its routing smoke test with
`flutter test test/route_smoke_test.dart`.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

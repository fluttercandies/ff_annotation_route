import 'package:example_go_router/main.dart';
import 'package:example_go_router/example_go_router_route.dart';
import 'package:example_go_router/src/router/interceptors/interface.dart';
import 'package:example_go_router/src/router/interceptors/login_interceptor.dart';
import 'package:example_go_router/src/router/interceptors/permission_interceptor.dart';
import 'package:example_go_router/src/router/page_route.dart';
import 'package:example_go_router/src/router/router.dart';
import 'package:example_go_router/src/user.dart';
import 'package:ff_annotation_route_library/ff_annotation_route_library.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPage, CupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';

class Probe extends StatelessWidget {
  const Probe(this.kind, {super.key});
  final PageRouteType kind;
  @override
  Widget build(BuildContext context) {
    final modal = ModalRoute.of(context)!;
    final type = modal.settings;
    final ok = switch (kind) {
      PageRouteType.material => type is MaterialPage,
      PageRouteType.cupertino => type is CupertinoPage,
      PageRouteType.transparent => type is TransparentPage && !modal.opaque,
    };
    if (!ok) throw StateError('Wrong route for $kind: ${type.runtimeType}');
    final expected = ColorScheme.fromSeed(seedColor: Colors.deepPurple).primary;
    if (Theme.of(context).colorScheme.primary != expected) {
      throw StateError('Lost custom app theme');
    }
    if (MaterialLocalizations.of(context).okButtonLabel.isEmpty ||
        CupertinoLocalizations.of(context).alertDialogLabel.isEmpty) {
      throw StateError('Lost localization');
    }
    return Scaffold(body: Center(child: Text('probe-${kind.name}')));
  }
}

void main() {
  testWidgets(
    'real go_router sample: shell, login, permission and each page factory',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      // Register the app's global and instance interceptors without replacing the test binding.
      registerInterceptors();
      RouteInterceptorManager().addGlobalInterceptors([
        const GlobalLoginInterceptor(),
        const GlobalPermissionInterceptor(),
      ]);
      RouteInterceptorManager().addAllRouteInterceptors(routeInterceptors);
      for (final kind in PageRouteType.values) {
        goRouterRouteSettings.add(
          FFGoRouterRouteSettings(
            name: '/probe-${kind.name}',
            routeName: 'probe-${kind.name}',
            pageRouteType: kind,
            builder: (_) => Probe(kind),
          ),
        );
      }
      initRouteLifecycleService();
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(find.text('Home Tab'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final home = tester.element(find.text('Home Tab'));
      expect(
        Theme.of(home).colorScheme.primary,
        ColorScheme.fromSeed(seedColor: Colors.deepPurple).primary,
      );
      expect(MaterialLocalizations.of(home).okButtonLabel, isNotEmpty);
      await tester.tap(find.text('Increment'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings Tab'), findsOneWidget);
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      User().logout();
      await tester.tap(find.text('Go to Page A (Detail Page)'));
      await tester.pumpAndSettle();
      expect(find.text('Username'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'user');
      await tester.enterText(find.byType(TextField).at(1), '1234');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();
      expect(User().hasLogin, isTrue);
      expect(find.text('Home Tab'), findsOneWidget);
      await tester.tap(find.text('Go to Page B (Detail Page)'));
      await tester.pumpAndSettle();
      expect(find.text('Permission Denied'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Home Tab'), findsOneWidget);
      for (final kind in PageRouteType.values) {
        final result = appGoRouter.push<String>('/probe-${kind.name}');
        await tester.pumpAndSettle();
        expect(find.text('probe-${kind.name}'), findsOneWidget);
        expect(tester.takeException(), isNull);
        appGoRouter.pop('ok');
        await tester.pumpAndSettle();
        expect(await result, 'ok');
        expect(find.text('Home Tab'), findsOneWidget);
      }
      await tester.tap(find.text('Go to Page A (Detail Page)'));
      await tester.pumpAndSettle();
      expect(find.text('Page A (Detail)'), findsOneWidget);
      appGoRouter.pop();
      await tester.pumpAndSettle();
      expect(find.text('Home Tab'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

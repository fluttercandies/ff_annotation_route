// ignore_for_file: avoid_print

@FFAutoImport()
import 'package:example_go_router/src/router/interceptors/interface.dart';
@FFAutoImport()
import 'package:example_go_router/src/router/interceptors/login_interceptor.dart';
@FFAutoImport()
import 'package:example_go_router/src/router/interceptors/permission_interceptor.dart';
import 'package:example_go_router/src/router/go_router_route_lifecycle.dart';
import 'package:ff_annotation_route_library/ff_annotation_route_library.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

@FFRoute(
  name: '/PageB',
  routeName: 'PageB',
  description: 'PageB',
  interceptors: <RouteInterceptor>[LoginInterceptor(), PermissionInterceptor()],
  interceptorTypes: [ILoginInterceptor, IPermissionInterceptor],
)
class PageB extends StatefulWidget {
  const PageB({super.key});

  @override
  State<PageB> createState() => _PageBState();
}

class _PageBState extends State<PageB> with GoRouterRouteLifecycleMixin<PageB> {
  final List<String> _lifecycleEvents = [];
  int _visitCount = 0;

  void _addEvent(String event) {
    setState(() {
      _lifecycleEvents.insert(
        0,
        '${DateTime.now().toString().substring(11, 19)} - $event',
      );
      if (_lifecycleEvents.length > 15) {
        _lifecycleEvents.removeLast();
      }
    });
  }

  @override
  void onPageShow(GoRouterState state) {
    debugPrint('📱 [PageB] onPageShow - ${state.uri}');
    setState(() {
      _visitCount++;
    });
    _addEvent('📱 onPageShow (Visit #$_visitCount)');
  }

  @override
  void onPageHide(GoRouterState state) {
    debugPrint('📴 [PageB] onPageHide - ${state.uri}');
    _addEvent('📴 onPageHide');
  }

  @override
  void onForeground(GoRouterState state) {
    debugPrint('🌞 [PageB] onForeground - ${state.uri}');
    _addEvent('🌞 onForeground (App resumed)');
  }

  @override
  void onBackground(GoRouterState state) {
    debugPrint('🌙 [PageB] onBackground - ${state.uri}');
    _addEvent('🌙 onBackground (App paused)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page B (Detail)'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.teal.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(Icons.security, size: 48, color: Colors.teal),
                    const SizedBox(height: 8),
                    const Text(
                      'Page B - Protected View',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This page requires login and admin permissions.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Visit Count: $_visitCount',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Lifecycle Events (Last 15):',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _lifecycleEvents.isEmpty
                    ? const Center(child: Text('No events yet.'))
                    : ListView.builder(
                        itemCount: _lifecycleEvents.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            dense: true,
                            title: Text(
                              _lifecycleEvents[index],
                              style: const TextStyle(
                                fontSize: 12,
                                fontFamily: 'monospace',
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

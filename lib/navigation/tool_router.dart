import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Flutter's default hash URL strategy works on static hosts without rewrites.
class ToolRouteParser extends RouteInformationParser<bool> {
  const ToolRouteParser();

  @override
  Future<bool> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(
          routeInformation.uri.path.replaceFirst(RegExp(r'/$'), '') ==
              '/panoramic-horizon');

  @override
  RouteInformation restoreRouteInformation(bool configuration) =>
      RouteInformation(
          uri: Uri.parse(configuration ? '/panoramic-horizon/' : '/'));
}

/// One stable page keeps the calculator alive across tool and history changes.
class ToolRouter extends RouterDelegate<bool>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<bool> {
  ToolRouter({required this.builder});
  final Widget Function(bool panoramic, ValueChanged<bool> select) builder;
  bool _panoramic = false;

  @override
  final navigatorKey = GlobalKey<NavigatorState>();

  @override
  bool get currentConfiguration => _panoramic;

  void select(bool panoramic) {
    if (_panoramic == panoramic) return;
    _panoramic = panoramic;
    notifyListeners();
  }

  @override
  Future<void> setNewRoutePath(bool configuration) async {
    _panoramic = configuration;
  }

  @override
  Widget build(BuildContext context) => Navigator(
        key: navigatorKey,
        pages: [
          MaterialPage<void>(
            key: const ValueKey('tool-shell'),
            child: builder(_panoramic, select),
          ),
        ],
        onDidRemovePage: (_) {},
      );
}

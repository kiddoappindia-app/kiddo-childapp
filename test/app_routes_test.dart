import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/app/app_routes.dart';

void main() {
  test('the child app keeps the chess route registered', () {
    expect(AppRoutes.chess, '/chess');
    expect(AppRoutes.routes.containsKey(AppRoutes.chess), isTrue);
    expect(AppRoutes.routes[AppRoutes.chess], isNotNull);
  });

  test('the app shell keeps its live child destinations', () {
    final routes = AppRoutes.routes;
    for (final route in [
      AppRoutes.childDashboard,
      AppRoutes.school,
      AppRoutes.games,
      AppRoutes.shop,
      AppRoutes.settings,
      AppRoutes.gamesHub,
      AppRoutes.rewardStore,
      AppRoutes.notifications,
      AppRoutes.chess,
    ]) {
      expect(routes.containsKey(route), isTrue, reason: 'missing $route');
    }
  });
}

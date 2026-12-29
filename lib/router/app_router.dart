import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart' show Key;

import '../pages/editor_page.dart';
import '../pages/main_page.dart';
import '../models/note.dart';
import '../pages/onboarding_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  AppRouter({required this.showOnboarding});

  final bool showOnboarding;

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: OnboardingRoute.page, initial: showOnboarding),
    AutoRoute(page: MainRoute.page, initial: !showOnboarding),
    AutoRoute(page: EditorRoute.page),
  ];
}

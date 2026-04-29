import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../mobile/screens/home_screen.dart';
import '../mobile/screens/login_screen.dart';
import '../mobile/screens/register_screen.dart';
import '../mobile/screens/recipe_detail_screen.dart';
import '../admin/screens/admin_dashboard.dart';
import '../admin/screens/recipe_form_screen.dart';
import '../admin/screens/access_denied_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // ---- Auth Routes ----
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ---- Mobile (Kullanıcı) Routes ----
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/recipe/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return RecipeDetailScreen(recipeId: id);
        },
      ),

      // ---- Admin Routes ----
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboard(),
      ),
      GoRoute(
        path: '/admin/recipe/new',
        builder: (context, state) => const RecipeFormScreen(),
      ),
      GoRoute(
        path: '/admin/recipe/edit/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return RecipeFormScreen(recipeId: id);
        },
      ),

      // ---- Erişim Engellendi (Web - Admin değilse) ----
      GoRoute(
        path: '/access-denied',
        builder: (context, state) => const AccessDeniedScreen(),
      ),
    ],
  );
});

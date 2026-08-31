import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_route_constants.dart';
import '../../application/auth_provider.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    authState.when(
      data: (user) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (user != null) {
            context.go(RoutePaths.dashboard);
          } else {
            context.go(RoutePaths.login);
          }
        });
      },
      loading: () {},
      error: (error, __) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.go(RoutePaths.login);
        });
      },
    );

    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Preparing PlantPulse...'),
          ],
        ),
      ),
    );
  }
}

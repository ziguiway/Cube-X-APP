import 'package:flutter/material.dart';

import 'design/app_theme.dart';
import 'router.dart';

class CubeXApp extends StatelessWidget {
  const CubeXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Cube-X',
      theme: AppTheme.light,
      routerConfig: AppRouter.router,
    );
  }
}

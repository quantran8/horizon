import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';

/// Root of Horizon: a Riverpod scope + a router-driven MaterialApp.
class HorizonApp extends StatelessWidget {
  const HorizonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp.router(
        title: 'Horizon',
        debugShowCheckedModeBanner: false,
        theme: buildHorizonTheme(),
        routerConfig: router,
      ),
    );
  }
}

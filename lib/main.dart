import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'presentation/index.dart';
import 'presentation/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set the app to display in edge-to-edge mode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
  ));

  runApp(
    MyApp(
      appRouter: AppRouter(),
    ),
  );
}

class MyApp extends StatelessWidget {
  final AppRouter appRouter;
  const MyApp({super.key, required this.appRouter});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Random app Just for Fun',
      theme: buildAppTheme(),
      onGenerateRoute: appRouter.generateRoute,
    );
  }
}

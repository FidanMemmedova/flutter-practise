import 'package:material_ui/material_ui.dart';

import 'screens/products_screen.dart';
import 'services/api_service.dart';

void main() => runApp(ShopApp(api: ApiService()));

class ShopApp extends StatelessWidget {
  const ShopApp({super.key, required this.api});

  final ApiService api;

  ThemeData _theme(Brightness brightness) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B4BDB),
          brightness: brightness,
        ),
        snackBarTheme:
            const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Məhsullar',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: ProductsScreen(api: api),
    );
  }
}

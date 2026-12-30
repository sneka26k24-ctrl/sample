import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'state/app_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MealConnectApp(store: AppStore()));
}

class MealConnectApp extends StatelessWidget {
  final AppStore store;

  const MealConnectApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MealConnect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: HomeScreen(store: store),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'l10n/app_strings.dart';
import 'screens/hoist_home_screen.dart';
import 'services/preset_storage.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HoistCalcApp());
}

class HoistCalcApp extends StatefulWidget {
  const HoistCalcApp({super.key});

  @override
  State<HoistCalcApp> createState() => _HoistCalcAppState();
}

class _HoistCalcAppState extends State<HoistCalcApp> {
  final PresetStorage _storage = PresetStorage();
  AppLanguage _language = AppLanguage.en;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final code = await _storage.loadLanguageCode();
    if (!mounted) return;
    setState(() {
      _language = code == 'ar' ? AppLanguage.ar : AppLanguage.en;
    });
  }

  Future<void> _toggleLanguage() async {
    final next =
        _language == AppLanguage.en ? AppLanguage.ar : AppLanguage.en;
    setState(() => _language = next);
    await _storage.saveLanguageCode(next == AppLanguage.ar ? 'ar' : 'en');
  }

  @override
  Widget build(BuildContext context) {
    final locale = _language == AppLanguage.ar
        ? const Locale('ar')
        : const Locale('en');

    return MaterialApp(
      title: 'HoistCalc Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildIndustrialDarkTheme(),
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HoistHomeScreen(
        language: _language,
        onToggleLanguage: _toggleLanguage,
      ),
    );
  }
}

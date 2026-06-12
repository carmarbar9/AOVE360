import 'package:aove360/config/app_config.dart';
import 'package:aove360/providers/theme_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppBootstrapProvider extends ChangeNotifier {
  AppBootstrapProvider({required ThemeProvider themeProvider})
    : _themeProvider = themeProvider;

  static const Duration _firstFrameSettleDelay = Duration(milliseconds: 120);

  final ThemeProvider _themeProvider;

  Future<void>? _initialization;
  bool _isReady = false;
  String? _error;

  bool get isReady => _isReady;
  String? get error => _error;

  Future<void> initialize() {
    return _initialization ??= _initialize();
  }

  Future<void> _initialize() async {
    try {
      await SchedulerBinding.instance.endOfFrame;
      await Future<void>.delayed(_firstFrameSettleDelay);
      await dotenv.load(fileName: '.env');

      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        anonKey: AppConfig.supabaseAnonKey,
        debug: kDebugMode,
      );

      await _themeProvider.loadTheme();

      _isReady = true;
      _error = null;
    } catch (_) {
      _isReady = false;
      _error = 'No se pudo iniciar la aplicación';
    } finally {
      notifyListeners();
    }
  }
}

class AppConfig {
  static const bmkgHost = 'www.bmkg.go.id';
  static const bmkgPath = '/publik/cuaca';
  static const requestTimeout = Duration(seconds: 12);
  static const staleAfter = Duration(hours: 24);
  static const minRefreshInterval = Duration(seconds: 10);

  static const openRouterUrl = 'https://openrouter.ai/api/v1/chat/completions';
  static const openRouterKey = String.fromEnvironment('OPENROUTER_API_KEY');
  static const openRouterModel = String.fromEnvironment(
    'OPENROUTER_MODEL',
    defaultValue: 'deepseek/deepseek-v4.1-flash',
  );

  static final regionCodePattern = RegExp(r'^\d{2}\.\d{2}\.\d{2}\.\d{4}$');
  static const maxChecklistTitle = 80;
}

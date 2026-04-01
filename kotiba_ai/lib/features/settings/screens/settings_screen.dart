import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';

// Provider for theme mode
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConstants.themeMode) ?? AppConstants.themeLight;
    state = saved == AppConstants.themeDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle() async {
    final newMode =
        state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    state = newMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.themeMode,
      newMode == ThemeMode.dark
          ? AppConstants.themeDark
          : AppConstants.themeLight,
    );
  }
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _claudeKeyCtrl = TextEditingController();
  final _openaiKeyCtrl = TextEditingController();
  final _uzbekvoiceKeyCtrl = TextEditingController();
  final _yandexTokenCtrl = TextEditingController();
  final _yandexFolderCtrl = TextEditingController();
  String _aiProvider = AppConstants.providerClaude;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _aiProvider = prefs.getString(AppConstants.aiProvider) ??
          AppConstants.providerClaude;
      _claudeKeyCtrl.text =
          prefs.getString(AppConstants.claudeApiKey) ?? '';
      _openaiKeyCtrl.text =
          prefs.getString(AppConstants.openaiApiKey) ?? '';
      _uzbekvoiceKeyCtrl.text =
          prefs.getString(AppConstants.uzbekvoiceApiKey) ?? '';
      _yandexTokenCtrl.text =
          prefs.getString(AppConstants.yandexIamToken) ?? '';
      _yandexFolderCtrl.text =
          prefs.getString(AppConstants.yandexFolderId) ?? '';
      _loaded = true;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.aiProvider, _aiProvider);
    await prefs.setString(AppConstants.claudeApiKey, _claudeKeyCtrl.text.trim());
    await prefs.setString(AppConstants.openaiApiKey, _openaiKeyCtrl.text.trim());
    await prefs.setString(AppConstants.uzbekvoiceApiKey, _uzbekvoiceKeyCtrl.text.trim());
    await prefs.setString(AppConstants.yandexIamToken, _yandexTokenCtrl.text.trim());
    await prefs.setString(AppConstants.yandexFolderId, _yandexFolderCtrl.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sozlamalar saqlandi')),
    );
  }

  @override
  void dispose() {
    _claudeKeyCtrl.dispose();
    _openaiKeyCtrl.dispose();
    _uzbekvoiceKeyCtrl.dispose();
    _yandexTokenCtrl.dispose();
    _yandexFolderCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Sozlamalar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme toggle
          _SectionTitle('Ko\'rinish'),
          _SettingCard(
            child: Row(
              children: [
                const Icon(Icons.dark_mode_rounded, color: AppColors.warmPrimary),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Qorong\'u rejim',
                    style: TextStyle(
                        color: AppColors.warmText, fontWeight: FontWeight.w500),
                  ),
                ),
                Switch(
                  value: themeMode == ThemeMode.dark,
                  activeColor: AppColors.warmPrimary,
                  onChanged: (_) =>
                      ref.read(themeModeProvider.notifier).toggle(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // AI Provider
          _SectionTitle('AI Provayder'),
          _SettingCard(
            child: Column(
              children: [
                RadioListTile<String>(
                  value: AppConstants.providerClaude,
                  groupValue: _aiProvider,
                  activeColor: AppColors.warmPrimary,
                  title: const Text('Claude (Anthropic)',
                      style: TextStyle(color: AppColors.warmText)),
                  onChanged: (v) => setState(() => _aiProvider = v!),
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(height: 1, color: AppColors.warmBorder),
                RadioListTile<String>(
                  value: AppConstants.providerOpenAI,
                  groupValue: _aiProvider,
                  activeColor: AppColors.warmPrimary,
                  title: const Text('GPT-4o-mini (OpenAI)',
                      style: TextStyle(color: AppColors.warmText)),
                  onChanged: (v) => setState(() => _aiProvider = v!),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // API Keys
          _SectionTitle('API Kalitlar'),
          _SettingCard(
            child: Column(
              children: [
                _ApiKeyField(
                  controller: _claudeKeyCtrl,
                  label: 'Claude API Key',
                  icon: Icons.psychology_rounded,
                ),
                const SizedBox(height: 12),
                _ApiKeyField(
                  controller: _openaiKeyCtrl,
                  label: 'OpenAI API Key',
                  icon: Icons.smart_toy_rounded,
                ),
                const SizedBox(height: 12),
                _ApiKeyField(
                  controller: _uzbekvoiceKeyCtrl,
                  label: 'UzbeVoice API Key (STT)',
                  icon: Icons.mic_rounded,
                ),
                const SizedBox(height: 12),
                _ApiKeyField(
                  controller: _yandexTokenCtrl,
                  label: 'Yandex IAM Token (TTS)',
                  icon: Icons.record_voice_over_rounded,
                ),
                const SizedBox(height: 12),
                _ApiKeyField(
                  controller: _yandexFolderCtrl,
                  label: 'Yandex Folder ID',
                  icon: Icons.folder_rounded,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Saqlash'),
            ),
          ),

          const SizedBox(height: 32),

          // App info
          const Center(
            child: Text(
              'Kotiba AI v1.0.0\nAndroid uchun ovozli eslatmalar',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.warmMuted, fontSize: 12, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.warmMuted,
          fontWeight: FontWeight.w600,
          fontSize: 13,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final Widget child;

  const _SettingCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: child,
    );
  }
}

class _ApiKeyField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;

  const _ApiKeyField({
    required this.controller,
    required this.label,
    required this.icon,
  });

  @override
  State<_ApiKeyField> createState() => _ApiKeyFieldState();
}

class _ApiKeyFieldState extends State<_ApiKeyField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      style: const TextStyle(color: AppColors.warmText, fontSize: 13),
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: Icon(widget.icon, size: 18, color: AppColors.warmMuted),
        suffixIcon: IconButton(
          icon: Icon(
            _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            size: 18,
            color: AppColors.warmMuted,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
        isDense: true,
      ),
    );
  }
}

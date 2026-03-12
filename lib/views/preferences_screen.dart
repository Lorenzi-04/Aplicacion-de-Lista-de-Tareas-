import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/preferences_controller.dart';

class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext ctx) {
    final prefs = ctx.watch<PreferencesController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Preferencias / Preferences')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Tema ──────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(children: [
                    Icon(Icons.dark_mode),
                    SizedBox(width: 12),
                    Text('Tema oscuro / Dark mode',
                        style: TextStyle(fontSize: 16)),
                  ]),
                  Switch(
                    value: prefs.isDark,
                    onChanged: (v) =>
                        ctx.read<PreferencesController>().setTheme(v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Idioma ────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.language),
                    SizedBox(width: 12),
                    Text('Idioma / Language',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 8),
                  _LangRadio(value: 'es', label: '🇪🇸  Español'),
                  _LangRadio(value: 'en', label: '🇬🇧  English'),
                  _LangRadio(value: 'fr', label: '🇫🇷  Français'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Guardar ───────────────────────────────────
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Guardar preferencias / Save preferences'),
              onPressed: () async {
                await ctx.read<PreferencesController>().savePreferences();
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Preferencias guardadas'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LangRadio extends StatelessWidget {
  final String value, label;
  const _LangRadio({required this.value, required this.label});

  @override
  Widget build(BuildContext ctx) {
    final prefs = ctx.watch<PreferencesController>();
    return RadioListTile<String>(
      value: value,
      groupValue: prefs.language,
      title: Text(label),
      dense: true,
      onChanged: (v) => ctx.read<PreferencesController>().setLanguage(v!),
    );
  }
}
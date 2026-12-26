import 'package:flutter/material.dart';
import '../../../../domain/models/ai_models.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/section_header.dart';
import '../../studio/view_models/studio_view_model.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late AiProvider _provider;
  late TextEditingController _keyController;
  late TextEditingController _modelController;
  late TextEditingController _urlController;
  bool _obscureKey = true;
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    final ai = widget.viewModel.aiSettings;
    _provider = ai.provider;
    _keyController = TextEditingController(text: ai.apiKey);
    _modelController = TextEditingController(text: ai.model);
    _urlController = TextEditingController(text: ai.baseUrl);
  }

  @override
  void dispose() {
    _keyController.dispose();
    _modelController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveAi() async {
    final settings = AiSettings(
      provider: _provider,
      apiKey: _keyController.text.trim(),
      model: _modelController.text.trim().isEmpty ? _provider.defaultModel : _modelController.text.trim(),
      baseUrl: _urlController.text.trim().isEmpty ? _provider.defaultBaseUrl : _urlController.text.trim(),
    );
    await widget.viewModel.updateAiSettings(settings);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI settings saved locally on this device.')),
      );
    }
  }

  Future<void> _testAi() async {
    await _saveAi();
    setState(() => _testing = true);
    try {
      final reply = await widget.viewModel.aiService.testConnection(widget.viewModel.aiSettings);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection successful! Reply: $reply')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = widget.viewModel;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StudioSectionHeader(
                  title: 'Settings',
                  subtitle: 'Theme, local AI API key, backups & ATS guidance',
                ),
                const SizedBox(height: 14),

                // Appearance
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Appearance', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto, size: 16), label: Text('System')),
                          ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined, size: 16), label: Text('Light')),
                          ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined, size: 16), label: Text('Dark')),
                        ],
                        selected: {vm.themeMode},
                        onSelectionChanged: (s) => vm.setThemeMode(s.first),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // AI Writer Settings
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome, color: theme.colorScheme.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'AI Writer (Bring Your Own Key)',
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your key is stored locally on this device only. Requests go directly from your app to your chosen provider.',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<AiProvider>(
                        value: _provider,
                        decoration: const InputDecoration(labelText: 'AI Provider'),
                        items: [
                          for (final p in AiProvider.values)
                            DropdownMenuItem(value: p, child: Text(p.label)),
                        ],
                        onChanged: (p) {
                          if (p == null) return;
                          setState(() {
                            _provider = p;
                            _modelController.text = p.defaultModel;
                            _urlController.text = p.defaultBaseUrl;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _keyController,
                        obscureText: _obscureKey,
                        decoration: InputDecoration(
                          labelText: 'API Key',
                          hintText: _provider == AiProvider.gemini ? 'AIza...' : 'sk-...',
                          suffixIcon: IconButton(
                            icon: Icon(_obscureKey ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscureKey = !_obscureKey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _modelController,
                        decoration: const InputDecoration(labelText: 'Model Name'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _urlController,
                        decoration: const InputDecoration(labelText: 'Base URL (supports OpenRouter, Groq, Ollama, etc.)'),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: _saveAi,
                            icon: const Icon(Icons.save_outlined, size: 16),
                            label: const Text('Save Key'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _testing ? null : _testAi,
                            icon: _testing
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.bolt, size: 16),
                            label: const Text('Test Connection'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Data & Privacy
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Data & Backups', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.backup_outlined),
                        title: const Text('Export Full Workspace (.json)'),
                        subtitle: const Text('Save all resumes and cover letters offline'),
                        onTap: () => vm.shareWorkspaceBackup(),
                      ),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.restore_outlined, color: theme.colorScheme.error),
                        title: Text('Reset App Data', style: TextStyle(color: theme.colorScheme.error)),
                        subtitle: const Text('Delete saved resumes, letters & API key and restore sample resume'),
                        onTap: () async {
                          final ok = await showConfirmDialog(
                            context,
                            title: 'Reset everything?',
                            message: 'This removes all locally saved resumes, cover letters, and your API key.',
                            confirmLabel: 'Reset',
                            destructive: true,
                          );
                          if (ok) {
                            await vm.resetAllData();
                            if (context.mounted) {
                              _keyController.clear();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Workspace reset to default sample resume.')),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ATS Tips
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick ATS Best Practices', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      const Text('• Always export as text-selectable PDF or DOCX (never a scanned image).'),
                      const SizedBox(height: 4),
                      const Text('• Use standard headings: Summary, Work Experience, Education, Skills, Projects.'),
                      const SizedBox(height: 4),
                      const Text('• Start bullets with action verbs and quantify results (%, \$, latency, scale).'),
                      const SizedBox(height: 4),
                      const Text('• Tailor keywords naturally using the ATS & JD Matcher tab for each application.'),
                      const SizedBox(height: 4),
                      const Text('• Single-column templates (Classic, Harvard, Tech/SWE) score highest on legacy ATS.'),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

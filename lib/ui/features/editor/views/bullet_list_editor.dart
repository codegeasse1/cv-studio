import 'package:flutter/material.dart';
import '../../studio/view_models/studio_view_model.dart';

class BulletListEditor extends StatefulWidget {
  const BulletListEditor({
    super.key,
    required this.bullets,
    required this.onChanged,
    required this.viewModel,
    this.roleContext = '',
    this.label = 'Achievement Bullets',
  });

  final List<String> bullets;
  final ValueChanged<List<String>> onChanged;
  final StudioViewModel viewModel;
  final String roleContext;
  final String label;

  @override
  State<BulletListEditor> createState() => _BulletListEditorState();
}

class _BulletListEditorState extends State<BulletListEditor> {
  final Map<int, bool> _aiLoading = {};

  Future<void> _rewriteBullet(int index) async {
    final text = widget.bullets[index].trim();
    if (text.isEmpty) return;

    if (!widget.viewModel.aiSettings.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add your Gemini or OpenAI-compatible API key in Settings → AI Writer first.'),
        ),
      );
      return;
    }

    setState(() => _aiLoading[index] = true);
    try {
      final improved = await widget.viewModel.aiService.rewriteBullet(
        widget.viewModel.aiSettings,
        text,
        roleContext: widget.roleContext,
      );
      if (!mounted) return;
      final next = [...widget.bullets];
      next[index] = improved.replaceFirst(RegExp(r'^[•\-\*]\s*'), '');
      widget.onChanged(next);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bullet improved with AI.')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('AI error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _aiLoading.remove(index));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.label,
              style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => widget.onChanged([...widget.bullets, '']),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add bullet'),
            ),
          ],
        ),
        for (int i = 0; i < widget.bullets.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, right: 6),
                  child: Icon(Icons.circle, size: 6, color: theme.colorScheme.primary),
                ),
                Expanded(
                  child: TextFormField(
                    key: ValueKey('bullet_${widget.roleContext}_$i'),
                    initialValue: widget.bullets[i],
                    maxLines: null,
                    minLines: 1,
                    decoration: InputDecoration(
                      hintText: 'Action verb + what you built + measurable result (e.g. cut latency 35%)',
                    ),
                    onChanged: (v) {
                      final next = [...widget.bullets];
                      next[i] = v;
                      widget.onChanged(next);
                    },
                  ),
                ),
                const SizedBox(width: 2),
                _aiLoading[i] == true
                    ? const Padding(
                        padding: EdgeInsets.all(10),
                        child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : IconButton(
                        tooltip: 'Rewrite with AI',
                        icon: Icon(Icons.auto_awesome, size: 18, color: theme.colorScheme.primary),
                        onPressed: () => _rewriteBullet(i),
                      ),
                IconButton(
                  tooltip: 'Remove bullet',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    final next = [...widget.bullets]..removeAt(i);
                    widget.onChanged(next);
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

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
    this.isVisible = true,
    this.onToggleVisible,
  });

  final List<String> bullets;
  final ValueChanged<List<String>> onChanged;
  final StudioViewModel viewModel;
  final String roleContext;
  final String label;
  final bool isVisible;
  final VoidCallback? onToggleVisible;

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

  void _move(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= widget.bullets.length) return;
    final next = [...widget.bullets];
    final item = next.removeAt(index);
    next.insert(target, item);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final compactIcon = IconButton.styleFrom(
      padding: const EdgeInsets.all(4),
      minimumSize: const Size(28, 28),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: widget.isVisible ? null : theme.colorScheme.onSurfaceVariant,
                  decoration: widget.isVisible ? null : TextDecoration.lineThrough,
                ),
              ),
            ),
            if (widget.onToggleVisible != null)
              IconButton(
                style: compactIcon,
                tooltip: widget.isVisible ? 'Hide bullets in PDF/DOCX' : 'Show bullets in PDF/DOCX',
                icon: Icon(
                  widget.isVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 17,
                  color: widget.isVisible ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                ),
                onPressed: widget.onToggleVisible,
              ),
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => widget.onChanged([...widget.bullets, '']),
              icon: const Icon(Icons.add, size: 15),
              label: const Text('Add bullet', style: TextStyle(fontSize: 12.5)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (!widget.isVisible)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF172033) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Hidden from exported PDF, DOCX & ATS text. Tap the eye icon to show again.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (int i = 0; i < widget.bullets.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(10, 6, 6, 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111A2C) : Colors.white,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: isDark ? const Color(0xFF24314A) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withAlpha(24),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Bullet ${i + 1}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (widget.bullets.length > 1) ...[
                        IconButton(
                          style: compactIcon,
                          tooltip: 'Move up',
                          icon: const Icon(Icons.arrow_upward, size: 15),
                          onPressed: i == 0 ? null : () => _move(i, -1),
                        ),
                        IconButton(
                          style: compactIcon,
                          tooltip: 'Move down',
                          icon: const Icon(Icons.arrow_downward, size: 15),
                          onPressed: i == widget.bullets.length - 1 ? null : () => _move(i, 1),
                        ),
                      ],
                      _aiLoading[i] == true
                          ? const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2)),
                            )
                          : IconButton(
                              style: compactIcon,
                              tooltip: 'Rewrite with AI',
                              icon: Icon(Icons.auto_awesome, size: 16, color: theme.colorScheme.primary),
                              onPressed: () => _rewriteBullet(i),
                            ),
                      IconButton(
                        style: compactIcon,
                        tooltip: 'Remove bullet',
                        icon: Icon(Icons.delete_outline, size: 16, color: theme.colorScheme.error),
                        onPressed: () {
                          final next = [...widget.bullets]..removeAt(i);
                          widget.onChanged(next);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Full-width comfortable input!
                  TextFormField(
                    key: ValueKey('bullet_${widget.roleContext}_$i'),
                    initialValue: widget.bullets[i],
                    maxLines: null,
                    minLines: 2,
                    style: const TextStyle(fontSize: 13.5, height: 1.4),
                    decoration: const InputDecoration(
                      hintText: 'Action verb + what you built + measurable result (e.g. cut latency 35%)',
                    ),
                    onChanged: (v) {
                      final next = [...widget.bullets];
                      next[i] = v;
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

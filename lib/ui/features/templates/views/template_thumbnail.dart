import 'package:flutter/material.dart';

class TemplateThumbnail extends StatelessWidget {
  const TemplateThumbnail({
    super.key,
    required this.templateId,
    required this.accentColor,
  });

  final String templateId;
  final Color accentColor;

  Widget _line({double w = 1.0, double h = 4, Color? color, double radius = 2}) {
    return FractionallySizedBox(
      widthFactor: w,
      child: Container(
        height: h,
        decoration: BoxDecoration(
          color: color ?? const Color(0xFFCBD5E1),
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  Widget _block(Color accent, {int lines = 3}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line(w: 0.42, h: 3.5, color: accent),
        const SizedBox(height: 3),
        for (int i = 0; i < lines; i++) ...[
          _line(w: i == lines - 1 ? 0.72 : 0.96, h: 2.5),
          const SizedBox(height: 2.5),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final paper = AspectRatio(
      aspectRatio: 0.74,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: _buildLayout(),
      ),
    );
    return paper;
  }

  Widget _buildLayout() {
    if (templateId == 'executive') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(2)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(w: 0.6, h: 5, color: Colors.white),
                const SizedBox(height: 2),
                _line(w: 0.4, h: 2.5, color: Colors.white70),
              ],
            ),
          ),
          const SizedBox(height: 7),
          _block(accentColor, lines: 2),
          const SizedBox(height: 5),
          _block(accentColor, lines: 3),
          const SizedBox(height: 5),
          _block(accentColor, lines: 2),
        ],
      );
    }

    if (templateId == 'harvard' || templateId == 'consultant') {
      return Column(
        children: [
          _line(w: 0.56, h: 5, color: const Color(0xFF0F172A)),
          const SizedBox(height: 2),
          _line(w: 0.42, h: 2.5, color: accentColor),
          const SizedBox(height: 2),
          _line(w: 0.75, h: 2, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 4),
          Container(height: 1.2, color: accentColor),
          const SizedBox(height: 6),
          Align(alignment: Alignment.centerLeft, child: _block(accentColor, lines: 2)),
          const SizedBox(height: 5),
          Align(alignment: Alignment.centerLeft, child: _block(accentColor, lines: 3)),
          const SizedBox(height: 5),
          Align(alignment: Alignment.centerLeft, child: _block(accentColor, lines: 2)),
        ],
      );
    }

    if (templateId == 'corporateSplit') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _line(w: 0.9, h: 5, color: const Color(0xFF0F172A)),
                    const SizedBox(height: 2),
                    _line(w: 0.65, h: 2.5, color: accentColor),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _line(w: 0.95, h: 2),
                    const SizedBox(height: 2),
                    _line(w: 0.8, h: 2),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(height: 1.6, color: accentColor),
          const SizedBox(height: 6),
          _block(accentColor, lines: 3),
          const SizedBox(height: 5),
          _block(accentColor, lines: 3),
        ],
      );
    }

    if (templateId == 'twoColRight' || templateId == 'twoColLeft') {
      final isLeft = templateId == 'twoColLeft';
      final side = Expanded(
        flex: 34,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isLeft ? accentColor.withAlpha(24) : Colors.transparent,
            border: isLeft
                ? null
                : Border(left: BorderSide(color: const Color(0xFFE2E8F0))),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _block(accentColor, lines: 2),
              const SizedBox(height: 5),
              _block(accentColor, lines: 2),
              const SizedBox(height: 5),
              _block(accentColor, lines: 1),
            ],
          ),
        ),
      );
      final main = Expanded(
        flex: 66,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _block(accentColor, lines: 3),
            const SizedBox(height: 5),
            _block(accentColor, lines: 3),
          ],
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line(w: 0.55, h: 5, color: accentColor),
          const SizedBox(height: 2),
          _line(w: 0.8, h: 2, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 4),
          Container(height: 1, color: accentColor),
          const SizedBox(height: 5),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: isLeft
                  ? [side, const SizedBox(width: 5), main]
                  : [main, const SizedBox(width: 5), side],
            ),
          ),
        ],
      );
    }

    if (templateId == 'timeline') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line(w: 0.55, h: 5, color: const Color(0xFF0F172A)),
          const SizedBox(height: 4),
          Container(height: 1, color: accentColor),
          const SizedBox(height: 7),
          for (int i = 0; i < 3; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 28, child: _line(w: 0.88, h: 2.5, color: accentColor.withAlpha(180))),
                const SizedBox(width: 6),
                Expanded(
                  flex: 72,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(w: 0.72, h: 3, color: const Color(0xFF334155)),
                      const SizedBox(height: 2.5),
                      _line(w: 0.96, h: 2.2),
                      const SizedBox(height: 2),
                      _line(w: 0.84, h: 2.2),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
        ],
      );
    }

    if (templateId == 'editorial') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(left: 5),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: accentColor, width: 2.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(w: 0.58, h: 5, color: const Color(0xFF0F172A)),
                const SizedBox(height: 2),
                _line(w: 0.36, h: 2.5, color: accentColor),
              ],
            ),
          ),
          const SizedBox(height: 7),
          _block(accentColor, lines: 2),
          const SizedBox(height: 5),
          _block(accentColor, lines: 3),
          const SizedBox(height: 5),
          _block(accentColor, lines: 2),
        ],
      );
    }

    // Standard single-column templates (classic, modernMinimal, techSwe, compact, nordic, fresher, healthcare)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line(w: 0.58, h: 5, color: templateId == 'classic' ? const Color(0xFF0F172A) : accentColor),
        const SizedBox(height: 2),
        _line(w: 0.42, h: 2.5, color: const Color(0xFF64748B)),
        const SizedBox(height: 2),
        _line(w: 0.86, h: 2, color: const Color(0xFF94A3B8)),
        const SizedBox(height: 4),
        Container(height: templateId == 'compact' ? 0.8 : 1.2, color: accentColor),
        SizedBox(height: templateId == 'compact' ? 4 : 6),
        _block(accentColor, lines: templateId == 'compact' ? 3 : 2),
        SizedBox(height: templateId == 'compact' ? 3 : 5),
        _block(accentColor, lines: 3),
        SizedBox(height: templateId == 'compact' ? 3 : 5),
        _block(accentColor, lines: 2),
      ],
    );
  }
}

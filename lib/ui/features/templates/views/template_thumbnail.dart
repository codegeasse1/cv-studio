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
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line(w: 0.44, h: 3.5, color: accent),
        const SizedBox(height: 3),
        for (int i = 0; i < lines; i++) ...[
          _line(w: i == lines - 1 ? 0.72 : 0.96, h: 2.3),
          if (i < lines - 1) const SizedBox(height: 2.3),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(14),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 112,
          height: 152,
          child: _buildLayout(),
        ),
      ),
    );
  }

  Widget _buildLayout() {
    if (templateId == 'executive') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(3)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(w: 0.65, h: 5.5, color: Colors.white),
                const SizedBox(height: 3),
                _line(w: 0.45, h: 2.5, color: Colors.white70),
              ],
            ),
          ),
          const SizedBox(height: 9),
          _block(accentColor, lines: 3),
          const SizedBox(height: 8),
          _block(accentColor, lines: 3),
          const SizedBox(height: 8),
          _block(accentColor, lines: 2),
        ],
      );
    }

    if (templateId == 'harvard' || templateId == 'consultant') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _line(w: 0.58, h: 5.5, color: const Color(0xFF0F172A)),
          const SizedBox(height: 3),
          _line(w: 0.44, h: 2.8, color: accentColor),
          const SizedBox(height: 3),
          _line(w: 0.78, h: 2.2, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 5),
          Container(height: 1.4, color: accentColor),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerLeft, child: _block(accentColor, lines: 2)),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerLeft, child: _block(accentColor, lines: 3)),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerLeft, child: _block(accentColor, lines: 2)),
        ],
      );
    }

    if (templateId == 'corporateSplit') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _line(w: 0.92, h: 5.5, color: const Color(0xFF0F172A)),
                    const SizedBox(height: 3),
                    _line(w: 0.65, h: 2.8, color: accentColor),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _line(w: 0.95, h: 2.2),
                    const SizedBox(height: 2.5),
                    _line(w: 0.80, h: 2.2),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Container(height: 2.0, color: accentColor),
          const SizedBox(height: 9),
          _block(accentColor, lines: 3),
          const SizedBox(height: 8),
          _block(accentColor, lines: 3),
          const SizedBox(height: 8),
          _block(accentColor, lines: 2),
        ],
      );
    }

    if (templateId == 'twoColRight' || templateId == 'twoColLeft') {
      final isLeft = templateId == 'twoColLeft';
      final side = SizedBox(
        width: 36,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isLeft ? accentColor.withAlpha(26) : Colors.transparent,
            border: isLeft
                ? null
                : const Border(left: BorderSide(color: Color(0xFFE2E8F0))),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _block(accentColor, lines: 2),
              const SizedBox(height: 7),
              _block(accentColor, lines: 2),
              const SizedBox(height: 7),
              _block(accentColor, lines: 2),
            ],
          ),
        ),
      );
      final main = Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _block(accentColor, lines: 3),
            const SizedBox(height: 8),
            _block(accentColor, lines: 3),
            const SizedBox(height: 8),
            _block(accentColor, lines: 2),
          ],
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line(w: 0.60, h: 5.5, color: accentColor),
          const SizedBox(height: 3),
          _line(w: 0.85, h: 2.2, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 5),
          Container(height: 1.3, color: accentColor),
          const SizedBox(height: 7),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: isLeft
                  ? [side, const SizedBox(width: 6), main]
                  : [main, const SizedBox(width: 6), side],
            ),
          ),
        ],
      );
    }

    if (templateId == 'timeline') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line(w: 0.58, h: 5.5, color: const Color(0xFF0F172A)),
          const SizedBox(height: 3),
          _line(w: 0.42, h: 2.5, color: accentColor),
          const SizedBox(height: 5),
          Container(height: 1.3, color: accentColor),
          const SizedBox(height: 9),
          for (int i = 0; i < 4; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(w: 0.95, h: 2.6, color: accentColor),
                      const SizedBox(height: 2.5),
                      _line(w: 0.72, h: 2.0, color: const Color(0xFF94A3B8)),
                    ],
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(w: 0.75, h: 3.2, color: const Color(0xFF1E293B)),
                      const SizedBox(height: 3),
                      _line(w: 0.96, h: 2.2),
                      const SizedBox(height: 2.5),
                      _line(w: 0.80, h: 2.2),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
          ],
        ],
      );
    }

    if (templateId == 'editorial') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(left: 6),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: accentColor, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(w: 0.62, h: 5.5, color: const Color(0xFF0F172A)),
                const SizedBox(height: 3),
                _line(w: 0.40, h: 2.6, color: accentColor),
              ],
            ),
          ),
          const SizedBox(height: 9),
          _block(accentColor, lines: 3),
          const SizedBox(height: 8),
          _block(accentColor, lines: 3),
          const SizedBox(height: 8),
          _block(accentColor, lines: 2),
        ],
      );
    }

    // Standard single-column templates
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line(w: 0.62, h: 5.5, color: templateId == 'classic' ? const Color(0xFF0F172A) : accentColor),
        const SizedBox(height: 3),
        _line(w: 0.46, h: 2.6, color: const Color(0xFF64748B)),
        const SizedBox(height: 3),
        _line(w: 0.86, h: 2.1, color: const Color(0xFF94A3B8)),
        const SizedBox(height: 5),
        Container(height: templateId == 'compact' ? 1.0 : 1.5, color: accentColor),
        SizedBox(height: templateId == 'compact' ? 6 : 9),
        _block(accentColor, lines: templateId == 'compact' ? 3 : 2),
        SizedBox(height: templateId == 'compact' ? 6 : 8),
        _block(accentColor, lines: 3),
        SizedBox(height: templateId == 'compact' ? 6 : 8),
        _block(accentColor, lines: 2),
      ],
    );
  }
}

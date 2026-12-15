import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'shimmer_box.dart';
import 'snowfall.dart';

/// The three illustrations on the home cards, copied from the prototype (180×144 SVGs, no filters).
enum HomeArt {
  helpReport(
    '<svg viewBox="0 0 180 144" fill="none" xmlns="http://www.w3.org/2000/svg"><defs>'
    '<linearGradient id="a" x1="82" y1="14" x2="162" y2="112" gradientUnits="userSpaceOnUse"><stop offset="0%" stop-color="#EFF6FF" stop-opacity="0.92"/><stop offset="55%" stop-color="#93C5FD" stop-opacity="0.78"/><stop offset="100%" stop-color="#3B82F6" stop-opacity="0.74"/></linearGradient>'
    '<linearGradient id="b" x1="28" y1="42" x2="124" y2="124" gradientUnits="userSpaceOnUse"><stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.98"/><stop offset="58%" stop-color="#DBEAFE" stop-opacity="0.94"/><stop offset="100%" stop-color="#93C5FD" stop-opacity="0.88"/></linearGradient></defs>'
    '<circle cx="106" cy="72" r="58" fill="#60A5FA" fill-opacity="0.24"/>'
    '<g transform="rotate(8 124 62)"><rect x="82" y="18" width="74" height="88" rx="16" fill="#1E40AF" fill-opacity="0.18" transform="translate(2 4)"/>'
    '<rect x="80" y="15" width="74" height="88" rx="16" fill="url(#a)" stroke="#FFFFFF" stroke-opacity="0.86" stroke-width="1.5"/>'
    '<rect x="93" y="32" width="34" height="7" rx="3.5" fill="#FFFFFF" fill-opacity="0.65"/><rect x="93" y="46" width="46" height="5" rx="2.5" fill="#1D4ED8" fill-opacity="0.34"/><rect x="93" y="57" width="38" height="5" rx="2.5" fill="#1D4ED8" fill-opacity="0.34"/></g>'
    '<g transform="rotate(-5 84 86)"><path d="M44 48H110C121 48 130 57 130 68V94C130 105 121 114 110 114H70L52 128L57 114H44C33 114 24 105 24 94V68C24 57 33 48 44 48Z" fill="#1D4ED8" fill-opacity="0.2" transform="translate(2 5)"/>'
    '<path d="M44 48H110C121 48 130 57 130 68V94C130 105 121 114 110 114H70L52 128L57 114H44C33 114 24 105 24 94V68C24 57 33 48 44 48Z" fill="url(#b)" stroke="#FFFFFF" stroke-opacity="0.96" stroke-width="1.6"/>'
    '<path d="M44 54H106" stroke="#FFFFFF" stroke-opacity="0.9" stroke-width="2.4" stroke-linecap="round"/>'
    '<circle cx="58" cy="81" r="5" fill="#2563EB" fill-opacity="0.82"/><circle cx="77" cy="81" r="5" fill="#2563EB" fill-opacity="0.82"/><circle cx="96" cy="81" r="5" fill="#2563EB" fill-opacity="0.82"/></g></svg>',
    <Color>[Color(0xE0F8FAFF), Color(0xCCDAEBFF), Color(0xEBC6E0FF)],
    Color(0x172563EB),
  ),
  writeIssue(
    '<svg viewBox="0 0 180 144" fill="none" xmlns="http://www.w3.org/2000/svg"><defs>'
    '<linearGradient id="a" x1="34" y1="20" x2="132" y2="130" gradientUnits="userSpaceOnUse"><stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.98"/><stop offset="60%" stop-color="#EDE9FE" stop-opacity="0.95"/><stop offset="100%" stop-color="#C4B5FD" stop-opacity="0.88"/></linearGradient>'
    '<linearGradient id="b" x1="112" y1="26" x2="162" y2="108" gradientUnits="userSpaceOnUse"><stop offset="0%" stop-color="#A5B4FC"/><stop offset="48%" stop-color="#6366F1"/><stop offset="100%" stop-color="#4338CA"/></linearGradient></defs>'
    '<circle cx="104" cy="72" r="58" fill="#A78BFA" fill-opacity="0.24"/>'
    '<g transform="rotate(-7 82 74)"><rect x="40" y="24" width="86" height="104" rx="16" fill="#4338CA" fill-opacity="0.2" transform="translate(3 5)"/>'
    '<rect x="38" y="21" width="86" height="104" rx="16" fill="url(#a)" stroke="#FFFFFF" stroke-opacity="0.95" stroke-width="1.6"/>'
    '<path d="M50 27H112" stroke="#FFFFFF" stroke-opacity="0.88" stroke-width="2.4" stroke-linecap="round"/>'
    '<rect x="51" y="40" width="34" height="9" rx="4.5" fill="#6366F1" fill-opacity="0.65"/><rect x="51" y="59" width="58" height="5.5" rx="2.75" fill="#4F46E5" fill-opacity="0.42"/>'
    '<rect x="51" y="72" width="52" height="5.5" rx="2.75" fill="#4F46E5" fill-opacity="0.42"/><rect x="51" y="85" width="56" height="5.5" rx="2.75" fill="#4F46E5" fill-opacity="0.42"/>'
    '<rect x="51" y="98" width="38" height="5.5" rx="2.75" fill="#4F46E5" fill-opacity="0.34"/></g>'
    '<g transform="rotate(28 130 68)"><rect x="122" y="22" width="18" height="74" rx="7" fill="#312E81" fill-opacity="0.22" transform="translate(3 4)"/>'
    '<rect x="120" y="19" width="18" height="74" rx="7" fill="url(#b)" stroke="#FFFFFF" stroke-opacity="0.72" stroke-width="1.4"/>'
    '<rect x="120" y="19" width="18" height="14" rx="6" fill="#DDD6FE" fill-opacity="0.95"/>'
    '<path d="M125 37V86" stroke="#FFFFFF" stroke-opacity="0.55" stroke-width="2.4" stroke-linecap="round"/>'
    '<path d="M120 91L129 111L138 91H120Z" fill="#FFFFFF" fill-opacity="0.96"/><path d="M125.5 103L129 111L132.5 103H125.5Z" fill="#312E81" fill-opacity="0.9"/></g></svg>',
    <Color>[Color(0xE0F8FAFF), Color(0xCCE8DFFF), Color(0xEBDACDFF)],
    Color(0x174F46E5),
  ),
  moodCheck(
    '<svg viewBox="0 0 180 144" fill="none" xmlns="http://www.w3.org/2000/svg"><defs>'
    '<linearGradient id="a" x1="36" y1="24" x2="108" y2="104" gradientUnits="userSpaceOnUse"><stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.96"/><stop offset="100%" stop-color="#BAE6FD" stop-opacity="0.84"/></linearGradient>'
    '<linearGradient id="b" x1="88" y1="44" x2="156" y2="116" gradientUnits="userSpaceOnUse"><stop offset="0%" stop-color="#F5F3FF" stop-opacity="0.94"/><stop offset="100%" stop-color="#C4B5FD" stop-opacity="0.82"/></linearGradient></defs>'
    '<circle cx="104" cy="72" r="56" fill="#7DD3FC" fill-opacity="0.24"/>'
    '<path d="M124 22L127 30L135 33L127 36L124 44L121 36L113 33L121 30L124 22Z" fill="#FDE68A" fill-opacity="0.95"/>'
    '<path d="M72 28C94 28 110 43 110 64C110 85 94 100 72 100C65 100 58 98 52 95L40 103L44 89C38 82 34 74 34 64C34 43 50 28 72 28Z" fill="url(#a)" stroke="#FFFFFF" stroke-opacity="0.82" stroke-width="1.4"/>'
    '<circle cx="62" cy="59" r="3.8" fill="#1E3A8A" fill-opacity="0.85"/><circle cx="82" cy="59" r="3.8" fill="#1E3A8A" fill-opacity="0.85"/>'
    '<path d="M64 71C68 76 76 76 80 71" stroke="#1E3A8A" stroke-opacity="0.85" stroke-width="3.2" stroke-linecap="round"/>'
    '<path d="M120 52C140 52 155 66 155 85C155 95 151 103 145 109L149 121L136 115C131 117 126 118 120 118C100 118 85 104 85 85C85 66 100 52 120 52Z" fill="url(#b)" stroke="#FFFFFF" stroke-opacity="0.8" stroke-width="1.4"/>'
    '<path d="M106 81C108.5 78 112.5 78 115 81" stroke="#312E81" stroke-opacity="0.85" stroke-width="2.8" stroke-linecap="round"/>'
    '<path d="M125 81C127.5 78 131.5 78 134 81" stroke="#312E81" stroke-opacity="0.85" stroke-width="2.8" stroke-linecap="round"/>'
    '<path d="M114 91C117 95 123 95 126 91" stroke="#312E81" stroke-opacity="0.85" stroke-width="2.8" stroke-linecap="round"/></svg>',
    <Color>[Color(0xE6F8FCFF), Color(0xD1D8F2FF), Color(0xEBC4E8FF)],
    Color(0x170EA5E9),
  );

  const HomeArt(this.svg, this.gradient, this.shadow);

  final String svg;

  /// Card background, top-left to bottom-right (the prototype's 135° gradient).
  final List<Color> gradient;
  final Color shadow;
}

const Color homeTitleColor = Color(0xFF101B40);
const Color homeBodyColor = Color(0xFF4D5E82);

/// A large home card: title, two lines of text, an illustration fading in from the right, and a cap
/// of snow on top. Shrinks slightly while pressed. Read by screen readers as one button.
class HomeCard extends StatefulWidget {
  const HomeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.art,
    required this.onTap,
    this.icon,
  });

  final String title;
  final String subtitle;
  final HomeArt art;

  /// Drawn instead of the illustration (the Боломж cards); the card keeps [art]'s colours.
  final IconData? icon;
  final VoidCallback onTap;

  @override
  State<HomeCard> createState() => _HomeCardState();
}

class _HomeCardState extends State<HomeCard> {
  bool _pressed = false;

  void _press(bool down) {
    if (_pressed != down) setState(() => _pressed = down);
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(28);
    final Color accent = widget.art.shadow.withValues(alpha: 1);
    return Semantics(
      button: true,
      label: '${widget.title}. ${widget.subtitle}',
      onTap: widget.onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.985 : 1,
          duration: const Duration(milliseconds: 150),
          child: Container(
            // At least 138 tall; grows when large text needs more lines.
            constraints: const BoxConstraints(minHeight: 138),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.art.gradient,
                stops: const <double>[0, 0.56, 1],
              ),
              boxShadow: <BoxShadow>[BoxShadow(color: widget.art.shadow, blurRadius: 34, offset: const Offset(0, 14))],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                children: <Widget>[
                  const Positioned(top: 0, left: 0, right: 0, child: SnowEdge()),
                  if (widget.icon != null)
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 22,
                      child: Center(
                        child: Container(
                          width: 104,
                          height: 104,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: accent.withValues(alpha: 0.16)),
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.85),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Icon(widget.icon, color: accent, size: 38),
                          ),
                        ),
                      ),
                    )
                  else
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      child: LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints _) {
                          final double width = (MediaQuery.sizeOf(context).width * 0.42).clamp(0, 164).toDouble();
                          return ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (Rect r) => const LinearGradient(
                              colors: <Color>[
                                Color(0x00000000),
                                Color(0x6B000000),
                                Color(0xFF000000),
                                Color(0xFF000000),
                              ],
                              stops: <double>[0, 0.2, 0.44, 1],
                            ).createShader(r),
                            child: SvgPicture.string(
                              widget.art.svg,
                              width: width,
                              fit: BoxFit.cover,
                              alignment: Alignment.centerRight,
                              excludeFromSemantics: true,
                            ),
                          );
                        },
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 140, 20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 98),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            widget.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: homeTitleColor,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: homeBodyColor,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The card's loading shape: a title bar, two text lines and an image square, all shimmering.
class HomeCardSkeleton extends StatelessWidget {
  const HomeCardSkeleton({super.key, this.titleWidth = 160, this.lineWidth = 192});

  final double titleWidth;
  final double lineWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 138,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
        boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x0F2563EB), blurRadius: 34, offset: Offset(0, 14))],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ShimmerBox(width: titleWidth, height: 24),
                const SizedBox(height: 10),
                ShimmerBox(width: lineWidth, height: 14, radius: 8, soft: true),
                const SizedBox(height: 6),
                ShimmerBox(width: lineWidth * 0.66, height: 14, radius: 8, soft: true),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const ShimmerBox(width: 84, height: 84, radius: 24, soft: true),
        ],
      ),
    );
  }
}

/// The soft blue-lilac page background of the home screens.
class HomeBackdrop extends StatelessWidget {
  const HomeBackdrop({super.key, required this.child});

  final Widget child;

  static Widget _blob(Alignment centre, Color colour, double stop) => Positioned.fill(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: centre,
          radius: 1.1,
          colors: <Color>[colour, colour.withValues(alpha: 0)],
          stops: <double>[0, stop],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFDFEBFF),
      child: Stack(
        children: <Widget>[
          _blob(const Alignment(-0.76, -0.84), const Color(0xFADAEBFF), 0.68),
          _blob(const Alignment(0.84, -0.64), const Color(0xEBE8DFFF), 0.7),
          _blob(const Alignment(-0.68, 0.56), const Color(0xE0DAEBFF), 0.7),
          _blob(const Alignment(0.8, 0.9), const Color(0xD9E8DFFF), 0.7),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

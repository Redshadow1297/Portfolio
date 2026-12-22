import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data.dart';

// -----------------------------------------------------------------------------
// Design tokens
// -----------------------------------------------------------------------------

const _c1 = Color(0xFF22D3EE);
const _c2 = Color(0xFF3B82F6);
const _c3 = Color(0xFF8B5CF6);

const _grad = LinearGradient(
  colors: [_c1, _c2, _c3],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

class _Pal {
  final bool dark;
  final Color bg, surface, border, text, muted;

  const _Pal({
    required this.dark,
    required this.bg,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
  });

  static const darkPal = _Pal(
    dark: true,
    bg: Color(0xFF070B14),
    surface: Color(0xFF0E1525),
    border: Color(0xFF1C2842),
    text: Color(0xFFEAF0FA),
    muted: Color(0xFF93A0BA),
  );

  static const lightPal = _Pal(
    dark: false,
    bg: Color(0xFFF5F7FB),
    surface: Colors.white,
    border: Color(0xFFE0E6F1),
    text: Color(0xFF0B1220),
    muted: Color(0xFF55637E),
  );

  static _Pal of(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? darkPal : lightPal;
}

const _skillIcons = <IconData>[
  Icons.phone_android,
  Icons.account_tree_outlined,
  Icons.cloud_outlined,
  Icons.build_outlined,
  Icons.code,
];

const _projectIcons = <IconData>[
  Icons.favorite_border,
  Icons.location_on_outlined,
  Icons.event_available_outlined,
  Icons.qr_code_scanner,
  Icons.meeting_room_outlined,
];

// -----------------------------------------------------------------------------
// App
// -----------------------------------------------------------------------------

void main() => runApp(const PortfolioApp());

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key});

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  ThemeMode _mode = ThemeMode.dark;

  void _toggle(bool currentlyDark) => setState(
      () => _mode = currentlyDark ? ThemeMode.light : ThemeMode.dark);

  ThemeData _theme(Brightness b) {
    final p = b == Brightness.dark ? _Pal.darkPal : _Pal.lightPal;
    final base = ThemeData(
      brightness: b,
      useMaterial3: true,
      colorSchemeSeed: _c2,
    );
    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
          .apply(bodyColor: p.text, displayColor: p.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${kProfile.name} | ${kProfile.title}',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: HomePage(onToggleTheme: _toggle),
    );
  }
}

Future<void> _open(String url) async {
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

// -----------------------------------------------------------------------------
// Page
// -----------------------------------------------------------------------------

class HomePage extends StatefulWidget {
  final void Function(bool currentlyDark) onToggleTheme;
  const HomePage({super.key, required this.onToggleTheme});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _sections = [
    'About',
    'Skills',
    'Experience',
    'Projects',
    'Education',
    'Contact',
  ];

  final Map<String, GlobalKey> _keys = {
    for (final s in _sections) s: GlobalKey(),
  };

  void _go(String section) {
    final ctx = _keys[section]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      alignment: 0.05,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 820;

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: IgnorePointer(child: _Backdrop())),
          SingleChildScrollView(
            child: Column(
              children: [
                _Hero(width: width),
                _Section(
                  sectionKey: _keys['About']!,
                  title: 'About me',
                  child: _about(context),
                ),
                _Section(
                  sectionKey: _keys['Skills']!,
                  title: 'Skills',
                  subtitle: 'The tools I use to build and ship apps.',
                  child: _skills(context),
                ),
                _Section(
                  sectionKey: _keys['Experience']!,
                  title: 'Experience',
                  child: Column(
                    children: [
                      for (int i = 0; i < kExperience.length; i++)
                        _timelineItem(
                            context, kExperience[i], i == kExperience.length - 1),
                    ],
                  ),
                ),
                _Section(
                  sectionKey: _keys['Projects']!,
                  title: 'Projects',
                  subtitle: 'Apps I have built and worked on.',
                  child: _projects(context),
                ),
                _Section(
                  sectionKey: _keys['Education']!,
                  title: 'Education',
                  child: _education(context),
                ),
                _Section(
                  sectionKey: _keys['Contact']!,
                  title: 'Contact',
                  child: _contact(context),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: Text(
                    '${DateTime.now().year} ${kProfile.name}. Built with Flutter.',
                    style: TextStyle(color: p.muted, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _navBar(context, wide),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Nav
  // ---------------------------------------------------------------------------

  Widget _navBar(BuildContext context, bool wide) {
    final p = _Pal.of(context);
    final initials = kProfile.name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0])
        .take(2)
        .join();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                decoration: BoxDecoration(
                  color: p.surface.withAlpha(190),
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _grad,
                      ),
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      kProfile.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const Spacer(),
                    if (wide)
                      for (final s in _sections)
                        TextButton(
                          style: TextButton.styleFrom(foregroundColor: p.muted),
                          onPressed: () => _go(s),
                          child: Text(s),
                        )
                    else
                      PopupMenuButton<String>(
                        tooltip: 'Sections',
                        icon: Icon(Icons.menu, color: p.text),
                        onSelected: _go,
                        itemBuilder: (_) => [
                          for (final s in _sections)
                            PopupMenuItem(value: s, child: Text(s)),
                        ],
                      ),
                    IconButton(
                      tooltip: p.dark
                          ? 'Switch to light mode'
                          : 'Switch to dark mode',
                      icon: Icon(
                        p.dark ? Icons.light_mode : Icons.dark_mode,
                        color: p.text,
                      ),
                      onPressed: () => widget.onToggleTheme(p.dark),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // About
  // ---------------------------------------------------------------------------

  Widget _about(BuildContext context) {
    final p = _Pal.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Text(
            kProfile.about,
            style: TextStyle(color: p.muted, fontSize: 17, height: 1.7),
          ),
        ),
        const SizedBox(height: 28),
        _grid(
          minWidth: 240,
          [
            _fact(context, Icons.place_outlined, 'Based in', kProfile.location),
            _fact(context, Icons.layers_outlined, 'Platforms',
                'Android, iOS and Web'),
            _fact(context, Icons.work_outline, 'Open to',
                'Flutter and mobile developer roles'),
          ],
        ),
      ],
    );
  }

  Widget _fact(BuildContext context, IconData icon, String label, String value) {
    final p = _Pal.of(context);
    return _Card(
      child: Row(
        children: [
          _IconTile(icon: icon, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: p.muted, fontSize: 13)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Skills
  // ---------------------------------------------------------------------------

  Widget _skills(BuildContext context) {
    return _grid(
      minWidth: 290,
      [
        for (int i = 0; i < kSkills.length; i++)
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _IconTile(icon: _skillIcons[i % _skillIcons.length], size: 38),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        kSkills[i].title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final s in kSkills[i].items) _Pill(s)],
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Experience
  // ---------------------------------------------------------------------------

  Widget _timelineItem(BuildContext context, Experience e, bool last) {
    final p = _Pal.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 26),
                Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: _grad,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 2, color: p.border),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 20),
              child: _Card(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          e.role,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 21),
                        ),
                        _Pill(e.period),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(e.company,
                        style: TextStyle(color: p.muted, fontSize: 15)),
                    const SizedBox(height: 18),
                    for (final pt in e.points)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 3, right: 10),
                              child: Icon(Icons.check_circle_outline,
                                  size: 17, color: _c1),
                            ),
                            Expanded(
                              child: Text(pt,
                                  style: TextStyle(
                                      color: p.muted, fontSize: 15, height: 1.5)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Projects
  // ---------------------------------------------------------------------------

  Widget _projects(BuildContext context) {
    final p = _Pal.of(context);
    return _grid(
      minWidth: 300,
      [
        for (int i = 0; i < kProjects.length; i++)
          _Hover(
            builder: (hovered) => AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(0, hovered ? -6 : 0, 0),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: hovered ? _c2 : p.border),
                boxShadow: hovered
                    ? [
                        BoxShadow(
                          color: _c2.withAlpha(50),
                          blurRadius: 30,
                          offset: const Offset(0, 14),
                        ),
                      ]
                    : const [],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _IconTile(
                      icon: _projectIcons[i % _projectIcons.length], size: 46),
                  const SizedBox(height: 18),
                  Text(
                    kProjects[i].name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 19),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kProjects[i].description,
                    style: TextStyle(color: p.muted, fontSize: 14.5, height: 1.6),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final s in kProjects[i].stack) _Pill(s)],
                  ),
                  if (kProjects[i].link != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: TextButton.icon(
                        onPressed: () => _open(kProjects[i].link!),
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: const Text('View project'),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Education
  // ---------------------------------------------------------------------------

  Widget _education(BuildContext context) {
    final p = _Pal.of(context);
    return _grid(
      minWidth: 320,
      [
        for (final e in kEducation)
          _Card(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _IconTile(icon: Icons.school_outlined, size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.degree,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      if (e.school.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(e.school,
                            style: TextStyle(color: p.muted, fontSize: 14)),
                      ],
                      const SizedBox(height: 8),
                      _Pill(e.period),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Contact
  // ---------------------------------------------------------------------------

  Widget _contact(BuildContext context) {
    final p = _Pal.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.border),
        gradient: LinearGradient(
          colors: [_c2.withAlpha(p.dark ? 46 : 28), _c3.withAlpha(p.dark ? 46 : 28)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hiring a Flutter developer?',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 28),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              'I am open to Flutter and mobile developer roles. '
              'Email is the quickest way to reach me.',
              style: TextStyle(color: p.muted, fontSize: 16, height: 1.6),
            ),
          ),
          const SizedBox(height: 24),
          const _ContactButtons(),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Layout helpers
// -----------------------------------------------------------------------------

/// Equal-height responsive grid. Column count follows the available width.
Widget _grid(List<Widget> items, {required double minWidth, double gap = 16}) {
  if (items.isEmpty) return const SizedBox();
  return LayoutBuilder(
    builder: (context, c) {
      var cols = ((c.maxWidth + gap) / (minWidth + gap)).floor();
      if (cols < 1) cols = 1;
      if (cols > items.length) cols = items.length;

      final rows = <Widget>[];
      for (int i = 0; i < items.length; i += cols) {
        final end = math.min(i + cols, items.length);
        final slice = items.sublist(i, end);
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int j = 0; j < cols; j++) ...[
                  if (j > 0) SizedBox(width: gap),
                  Expanded(child: j < slice.length ? slice[j] : const SizedBox()),
                ],
              ],
            ),
          ),
        );
        if (end < items.length) rows.add(SizedBox(height: gap));
      }
      return Column(children: rows);
    },
  );
}

class _Section extends StatelessWidget {
  final GlobalKey sectionKey;
  final String title;
  final String? subtitle;
  final Widget child;

  const _Section({
    required this.sectionKey,
    required this.title,
    required this.child,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final hPad = width < 600 ? 20.0 : 40.0;
    return Container(
      key: sectionKey,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: width < 600 ? 30 : 38,
                  letterSpacing: -1,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(subtitle!,
                    style: TextStyle(color: p.muted, fontSize: 16)),
              ],
              const SizedBox(height: 28),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const _Card({required this.child, this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: child,
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  const _Pill(this.text);

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: p.border),
        color: p.dark ? const Color(0xFF131C30) : const Color(0xFFF0F4FA),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: p.muted,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  final IconData icon;
  final double size;
  const _IconTile({required this.icon, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: _grad,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );
  }
}

class _GradText extends StatelessWidget {
  final String text;
  final TextStyle style;
  const _GradText(this.text, this.style);

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) => _grad.createShader(rect),
      child: Text(text, style: style.copyWith(color: Colors.white)),
    );
  }
}

class _Hover extends StatefulWidget {
  final Widget Function(bool hovered) builder;
  const _Hover({required this.builder});

  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: widget.builder(_hovered),
    );
  }
}

/// Soft colour glows behind the page.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  Widget _glow(Color color, double size, int alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withAlpha(alpha), color.withAlpha(0)],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final dark = _Pal.of(context).dark;
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(top: -240, left: -200, child: _glow(_c2, 680, dark ? 70 : 40)),
        Positioned(top: -140, right: -240, child: _glow(_c3, 600, dark ? 60 : 34)),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Hero
// -----------------------------------------------------------------------------

class _Hero extends StatelessWidget {
  final double width;
  const _Hero({required this.width});

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    final narrow = width < 600;
    final showPhone = width >= 960;
    final hPad = narrow ? 20.0 : 40.0;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: p.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF22C55E),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Open to Flutter developer roles',
                style: TextStyle(
                    color: p.muted, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          kProfile.name,
          style: TextStyle(
            fontSize: narrow ? 46 : 78,
            fontWeight: FontWeight.w800,
            height: 1.0,
            letterSpacing: narrow ? -1.5 : -3,
          ),
        ),
        const SizedBox(height: 12),
        _GradText(
          kProfile.title,
          TextStyle(
            fontSize: narrow ? 30 : 46,
            fontWeight: FontWeight.w800,
            height: 1.1,
            letterSpacing: narrow ? -0.5 : -1.5,
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            kProfile.intro,
            style: TextStyle(
              color: p.muted,
              fontSize: narrow ? 16 : 18,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 32),
        const _ContactButtons(),
        const SizedBox(height: 40),
        Wrap(
          spacing: 40,
          runSpacing: 16,
          children: [
            const _Stat('1+', 'year of Flutter'),
            _Stat('${kProjects.length}', 'apps/modules built'),
            const _Stat('3', 'platforms'),
          ],
        ),
      ],
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 28 * (1 - v)), child: child),
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(hPad, narrow ? 120 : 150, hPad, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: showPhone
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: text),
                      const SizedBox(width: 48),
                      const _PhoneMock(),
                    ],
                  )
                : text,
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _GradText(
          value,
          const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, height: 1.1),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: p.muted, fontSize: 14)),
      ],
    );
  }
}

/// A small app screen drawn with Flutter widgets.
class _PhoneMock extends StatelessWidget {
  const _PhoneMock();

  Widget _row(BuildContext context, IconData icon, String title, String sub) {
    final p = _Pal.of(context);
    return Container(
      height: 56,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: p.dark ? const Color(0xFF131C30) : const Color(0xFFF0F4FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: _c1, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                Text(sub, style: TextStyle(color: p.muted, fontSize: 11.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    return SizedBox(
      width: 270,
      height: 540,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: p.border, width: 3),
          boxShadow: [
            BoxShadow(
              color: _c2.withAlpha(60),
              blurRadius: 70,
              offset: const Offset(0, 30),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 60,
                height: 5,
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text('Good morning',
                style: TextStyle(color: p.muted, fontSize: 12.5)),
            const Text('Today',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22)),
            const SizedBox(height: 16),
            Container(
              height: 128,
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: _grad,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Punched in',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  SizedBox(height: 4),
                  Text('09:12 AM',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 28)),
                  Spacer(),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.white, size: 15),
                      SizedBox(width: 4),
                      Text('Route tracked, 4.2 km',
                          style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('Activity',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 10),
            _row(context, Icons.event_available, 'Leave approved', 'Casual leave, 2 days'),
            _row(context, Icons.qr_code_scanner, 'Patrol route', '5 of 5 checkpoints'),
            _row(context, Icons.meeting_room_outlined, 'Meeting room', 'Booked for 3:00 PM'),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Buttons
// -----------------------------------------------------------------------------

class _ContactButtons extends StatelessWidget {
  const _ContactButtons();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _GradButton(
          icon: Icons.mail_outline,
          label: 'Email me',
          onTap: () => _open('mailto:${kProfile.email}'),
        ),
        if (kIsWeb && kHasResumePdf)
          _GhostButton(
            icon: Icons.description_outlined,
            label: 'Resume',
            onTap: () => _open(Uri.base.resolve('resume.pdf').toString()),
          ),
        _GhostButton(
          icon: Icons.code,
          label: 'GitHub',
          onTap: () => _open(kProfile.github),
        ),
        _GhostButton(
          icon: Icons.work_outline,
          label: 'LinkedIn',
          onTap: () => _open(kProfile.linkedin),
        ),
        if (kProfile.phone.isNotEmpty)
          _GhostButton(
            icon: Icons.phone_outlined,
            label: 'Call',
            onTap: () => _open('tel:${kProfile.phone}'),
          ),
      ],
    );
  }
}

class _GradButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _GradButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            gradient: _grad,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: _c2.withAlpha(70),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 19),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _GhostButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: p.text, size: 19),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  color: p.text,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
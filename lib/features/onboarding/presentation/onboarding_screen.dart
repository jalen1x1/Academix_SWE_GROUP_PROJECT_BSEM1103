import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  final _pages = const [
    (
      title: 'Empowered\nCommunities',
      description: 'Share knowledge, support others,\nand grow together.',
      accent: Color(0xFF4F46E5),
      icon: Icons.forum_rounded,
      secondIcon: Icons.groups_rounded,
    ),
    (
      title: 'Learn Anytime,\nAnywhere',
      description:
          'Access academic records and learning\nresources wherever you are.',
      accent: Color(0xFF4F46E5),
      icon: Icons.auto_stories_rounded,
      secondIcon: Icons.play_circle_rounded,
    ),
    (
      title: 'Academix',
      description:
          'Learn, grow, and stay on track.\nYour academic journey simplified.',
      accent: Color(0xFF4F46E5),
      icon: Icons.school_rounded,
      secondIcon: Icons.schedule_rounded,
    ),
    (
      title: 'Build Skills,\nBuild Your Future',
      description:
          'Track progress and achieve your\nacademic goals with confidence.',
      accent: Color(0xFF4F46E5),
      icon: Icons.menu_book_rounded,
      secondIcon: Icons.workspace_premium_rounded,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('onboarding_complete', true);
    if (!mounted) return;
    context.go('/login');
  }

  void _next() {
    if (_page == _pages.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFE),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return _OnboardingPage(
                    title: page.title,
                    description: page.description,
                    accent: page.accent,
                    icon: page.icon,
                    secondIcon: page.secondIcon,
                    highlighted: index == 2,
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPadding + 18),
              child: Row(
                children: [
                  SizedBox(
                    width: 112,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: _finish,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF4F46E5),
                        side: const BorderSide(color: Color(0xFF4F46E5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Skip'),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(_pages.length, (index) {
                      final active = index == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: active ? 10 : 8,
                        height: active ? 10 : 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF4F46E5)
                              : const Color(0xFFDDE1E8),
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 112,
                    height: 52,
                    child: FilledButton(
                      onPressed: _next,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        _page == _pages.length - 1 ? 'Get Started' : 'Next',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.title,
    required this.description,
    required this.accent,
    required this.icon,
    required this.secondIcon,
    required this.highlighted,
  });

  final String title;
  final String description;
  final Color accent;
  final IconData icon;
  final IconData secondIcon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 54),
          if (highlighted) const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF4F46E5),
              fontSize: 29,
              height: 1.18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF343A46),
              fontSize: 16,
              height: 1.45,
              letterSpacing: 0,
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                height: 350,
                width: 350,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      bottom: 24,
                      child: Container(
                        width: 320,
                        height: 210,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(160),
                            topRight: Radius.circular(160),
                            bottomLeft: Radius.circular(72),
                            bottomRight: Radius.circular(72),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 24,
                      bottom: 96,
                      child: _Bubble(
                        icon: Icons.person_rounded,
                        size: 82,
                        color: accent,
                      ),
                    ),
                    Positioned(
                      right: 24,
                      bottom: 82,
                      child: _Bubble(
                        icon: secondIcon,
                        size: 92,
                        color: const Color(0xFF8B5CF6),
                      ),
                    ),
                    Positioned(
                      bottom: 42,
                      child: Container(
                        width: 210,
                        height: 250,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F3458),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: const Color(0xFF111827),
                            width: 8,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (highlighted)
                              const Text(
                                'Academix',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            const SizedBox(height: 12),
                            Container(
                              width: 82,
                              height: 82,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(icon, color: Colors.white, size: 44),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              width: 150,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 112,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 38,
                      top: 44,
                      child: Icon(
                        Icons.school_rounded,
                        color: accent.withValues(alpha: 0.25),
                        size: 42,
                      ),
                    ),
                    Positioned(
                      right: 42,
                      top: 88,
                      child: Icon(
                        Icons.auto_stories_rounded,
                        color: accent.withValues(alpha: 0.25),
                        size: 42,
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
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.icon, required this.size, required this.color});

  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: size * 0.48),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'login_screen.dart';

class _Slide {
  final String title;
  final String body;
  final IconData icon;
  const _Slide(this.title, this.body, this.icon);
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    _Slide('Find real experience',
        'Bridge connects ALU students with student-led startups that need real help.', Icons.explore_outlined),
    _Slide('Work that counts',
        'Design, engineering, marketing, research and more. Build a track record, not a resume gap.', Icons.workspace_premium_outlined),
    _Slide('Apply in a tap',
        'Send interest, then watch your status update live from applied to accepted.', Icons.bolt_outlined),
  ];

  // Push (not pushReplacement) so the root auth-watcher stays mounted underneath
  // and can take over the moment the user signs in.
  void _goToAuth() =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _goToAuth,
                child: const Text('Skip', style: TextStyle(color: AppColors.muted)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _slides.length,
                itemBuilder: (_, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                              color: AppColors.accent, borderRadius: BorderRadius.circular(28)),
                          child: Icon(s.icon, size: 64, color: AppColors.ink),
                        ),
                        const SizedBox(height: 40),
                        Text(s.title,
                            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1.1)),
                        const SizedBox(height: 14),
                        Text(s.body, style: const TextStyle(fontSize: 16, color: AppColors.muted, height: 1.4)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(
                      _slides.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 6),
                        width: i == _page ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page ? AppColors.ink : AppColors.line,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  // Circular accent "next" button, matches the reference.
                  GestureDetector(
                    onTap: () {
                      if (isLast) {
                        _goToAuth();
                      } else {
                        _controller.nextPage(
                            duration: const Duration(milliseconds: 250), curve: Curves.ease);
                      }
                    },
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
                      child: Icon(isLast ? Icons.check : Icons.arrow_forward, color: Colors.white),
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

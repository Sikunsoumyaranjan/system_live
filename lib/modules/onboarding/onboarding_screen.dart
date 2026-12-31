import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/app/widgets/entry_design.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    (
      title: 'Go Live &\n',
      accent: 'Show Your Talent',
      description: 'Interact, entertain and grow your fanbase on System Live.',
      artwork: 'assets/images/onboarding/reference_live.png',
      artworkHeight: .75,
    ),
    (
      title: 'Meet ',
      accent: 'New People',
      description: 'Chat, follow and connect with amazing creators.',
      artwork: 'assets/images/onboarding/reference_people.png',
      artworkHeight: .85,
    ),
    (
      title: 'Earn ',
      accent: 'Rewards',
      description: 'Receive gifts, grow your popularity and earn real income.',
      artwork: 'assets/images/onboarding/reference_rewards.png',
      artworkHeight: .85,
    ),
  ];

  final _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openLogin() => Get.offNamed(AppRoutes.login);

  void _next(int index) {
    if (index == _pages.length - 1) {
      _openLogin();
      return;
    }
    _controller.animateToPage(
      index + 1,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final scale = (width / 390).clamp(.85, 1.15);
              return Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: TextButton(
                        onPressed: _openLogin,
                        child: const Text(
                          'Skip',
                          style: TextStyle(color: entryAccent, fontSize: 17),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _pages.length,
                      itemBuilder: (context, index) {
                        final page = _pages[index];
                        return SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            22 * scale,
                            0,
                            22 * scale,
                            26 * scale,
                          ),
                          child: Column(
                            children: [
                              Image.asset(
                                page.artwork,
                                width: double.infinity,
                                height: width * page.artworkHeight,
                                fit: BoxFit.contain,
                                excludeFromSemantics: true,
                              ),
                              SizedBox(height: 8 * scale),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight:
                                      width *
                                          (.112 + .85 - page.artworkHeight) +
                                      54 * scale,
                                ),
                                child: Column(
                                  children: [
                                    Text.rich(
                                      TextSpan(
                                        text: page.title,
                                        children: [
                                          TextSpan(
                                            text: page.accent,
                                            style: const TextStyle(
                                              color: entryAccent,
                                            ),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: entryInk,
                                        fontSize:
                                            (index == 0 ? 34 : 37) * scale,
                                        fontWeight: FontWeight.w900,
                                        height: 1.08,
                                      ),
                                    ),
                                    SizedBox(height: 10 * scale),
                                    SizedBox(
                                      width: (index == 2 ? 300 : 274) * scale,
                                      child: Text(
                                        page.description,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: const Color(0xFF3C3B5A),
                                          fontSize: 18 * scale,
                                          height: 1.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 17 * scale),
                              _indicators(index),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16 * scale,
                                  31 * scale,
                                  16 * scale,
                                  0,
                                ),
                                child: EntryButton(
                                  label: index == _pages.length - 1
                                      ? 'Get Started'
                                      : 'Next',
                                  onPressed: () => _next(index),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _indicators(int page) {
    return Semantics(
      label: 'Page ${page + 1} of ${_pages.length}',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var index = 0; index < _pages.length; index++)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: index == page ? entryAccent : const Color(0xFFE7C7FA),
              ),
            ),
        ],
      ),
    );
  }
}

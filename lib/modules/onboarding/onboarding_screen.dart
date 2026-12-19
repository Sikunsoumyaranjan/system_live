import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int currentPage = 0;

  static const Color bg = Color(0xFF080510);
  static const Color pink = Color(0xFFFF00D4);
  static const Color purple = Color(0xFF9900FF);
  static const Color blue = Color(0xFF00C8FF);

  final List<OnboardingData> pages = [
    OnboardingData(
      image:
      'https://cdn.pixabay.com/photo/2024/11/30/08/39/ai-generated-9234383_1280.png',
      description:
      'A live streaming platform to watch, create, interact and support your favorite creators.',
      features: [
        FeatureData(
          Icons.play_arrow_rounded,
          'Watch Live\nStreams',
          purple,
        ),
        FeatureData(
          Icons.videocam_rounded,
          'Go Live &\nShowcase',
          blue,
        ),
        FeatureData(
          Icons.groups_rounded,
          'Chat, Send Gifts\n& Support',
          pink,
        ),
      ],
    ),
    OnboardingData(
      image:
      'https://cdn.pixabay.com/photo/2023/05/30/11/35/ai-generated-8028376_1280.jpg',
      description:
      'Explore live streams, trending creators and content you will love.',
      features: [
        FeatureData(
          Icons.explore_rounded,
          'Explore\nTop Creators',
          purple,
        ),
        FeatureData(
          Icons.local_fire_department_rounded,
          'Watch\nTrending Lives',
          const Color(0xFFFF8A24),
        ),
        FeatureData(
          Icons.grid_view_rounded,
          'Browse\nCategories',
          pink,
        ),
      ],
    ),
    OnboardingData(
      image:
      'https://cdn.pixabay.com/photo/2024/11/21/10/43/ai-generated-9213472_1280.png',
      description:
      'Go live, receive virtual gifts, earn rewards and withdraw your earnings anytime.',
      features: [
        FeatureData(
          Icons.card_giftcard_rounded,
          'Receive\nVirtual Gifts',
          pink,
        ),
        FeatureData(
          Icons.bar_chart_rounded,
          'Track\nYour Earnings',
          purple,
        ),
        FeatureData(
          Icons.account_balance_wallet_rounded,
          'Withdraw\nAnytime',
          blue,
        ),
      ],
    ),
  ];

  void nextPage() {
    if (currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      goToLogin();
    }
  }

  void goToLogin() {
    Get.offAllNamed('/login');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          // Background glow effects
          Positioned(
            top: -110,
            left: -100,
            child: _glowCircle(
              320,
              purple.withOpacity(0.25),
            ),
          ),
          Positioned(
            bottom: -130,
            right: -100,
            child: _glowCircle(
              350,
              blue.withOpacity(0.12),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _header(),

                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    onPageChanged: (index) {
                      setState(() {
                        currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return _buildPage(
                        pages[index],
                        index,
                      );
                    },
                  ),
                ),

                _pageIndicators(),

                const SizedBox(height: 24),

                _bottomButton(),

                const SizedBox(height: 22),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glowCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  // BRAND HEADER: TEXT ONLY
  Widget _header() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 18,
      ),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                colors: [
                  Colors.white,
                  Color(0xFFE5C7FF),
                  Color(0xFFB85CFF),
                ],
              ).createShader(bounds);
            },
            child: const Text(
              'SYSTEM LIVE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.2,
                height: 1.1,
              ),
            ),
          ),

          const Spacer(),

          TextButton(
            onPressed: goToLogin,
            child: const Text(
              'Skip',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ONBOARDING PAGE
  Widget _buildPage(
      OnboardingData data,
      int index,
      ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const SizedBox(height: 8),

                  // Creator photo video frame
                  _creatorVideoFrame(data.image),

                  const SizedBox(height: 28),

                  // Heading
                  _heading(index),

                  const SizedBox(height: 18),

                  // Description
                  Text(
                    data.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFC8C5D5),
                      fontSize: 17,
                      height: 1.55,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Feature cards
                  Row(
                    children: data.features.map((feature) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                          ),
                          child: _featureCard(feature),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // PREMIUM VIDEO CALL IMAGE FRAME
  Widget _creatorVideoFrame(String imageUrl) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFF00D4),
            Color(0xFF7928FF),
            Color(0xFF00C8FF),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.3),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 1.35,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (
                    context,
                    child,
                    progress,
                    ) {
                  if (progress == null) return child;

                  return Container(
                    color: const Color(0xFF171020),
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(
                      color: pink,
                    ),
                  );
                },
                errorBuilder: (
                    context,
                    error,
                    stackTrace,
                    ) {
                  return Container(
                    color: const Color(0xFF171020),
                    child: const Center(
                      child: Icon(
                        Icons.person,
                        size: 85,
                        color: Colors.white54,
                      ),
                    ),
                  );
                },
              ),

              // Cinematic overlay
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black45,
                      Colors.transparent,
                      Colors.black54,
                    ],
                  ),
                ),
              ),

              // LIVE indicator
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.circle,
                        color: Colors.white,
                        size: 8,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // More options
              const Positioned(
                top: 14,
                right: 14,
                child: Icon(
                  Icons.more_horiz,
                  color: Colors.white,
                  size: 28,
                ),
              ),

              // Decorative video call controls
              Positioned(
                bottom: 14,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _callButton(Icons.mic_off_rounded),
                    const SizedBox(width: 15),
                    _callButton(Icons.videocam_rounded),
                    const SizedBox(width: 15),
                    _callButton(Icons.volume_up_rounded),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _callButton(IconData icon) {
    return Container(
      height: 39,
      width: 39,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white30,
        ),
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: 20,
      ),
    );
  }

  // PAGE HEADINGS
  Widget _heading(int index) {
    if (index == 0) {
      return RichText(
        textAlign: TextAlign.center,
        text: const TextSpan(
          style: TextStyle(
            fontSize: 34,
            height: 1.25,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
          children: [
            TextSpan(text: 'Go Live, '),
            TextSpan(
              text: 'Connect',
              style: TextStyle(color: pink),
            ),
            TextSpan(text: ' & '),
            TextSpan(
              text: 'Build',
              style: TextStyle(color: blue),
            ),
            TextSpan(text: '\nYour Community'),
          ],
        ),
      );
    }

    if (index == 1) {
      return RichText(
        textAlign: TextAlign.center,
        text: const TextSpan(
          style: TextStyle(
            fontSize: 34,
            height: 1.25,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
          children: [
            TextSpan(text: 'Discover Amazing\n'),
            TextSpan(text: 'Creators & '),
            TextSpan(
              text: 'Live Content',
              style: TextStyle(color: pink),
            ),
          ],
        ),
      );
    }

    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontSize: 34,
          height: 1.25,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
        children: [
          TextSpan(text: 'Earn, Grow &\n'),
          TextSpan(
            text: 'Get Rewarded',
            style: TextStyle(color: blue),
          ),
        ],
      ),
    );
  }

  // FEATURE CARDS
  Widget _featureCard(FeatureData feature) {
    return Container(
      height: 180,
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF171020).withOpacity(0.9),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: feature.color.withOpacity(0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: feature.color.withOpacity(0.08),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(
            height: 70,
            width: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                colors: [
                  feature.color,
                  feature.color.withOpacity(0.65),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: feature.color.withOpacity(0.3),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Icon(
              feature.icon,
              color: Colors.white,
              size: 36,
            ),
          ),

          Text(
            feature.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // PAGE INDICATORS
  Widget _pageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        pages.length,
            (index) {
          final isActive = currentPage == index;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            height: 11,
            width: isActive ? 43 : 11,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: isActive ? pink : Colors.white38,
              boxShadow: isActive
                  ? [
                BoxShadow(
                  color: pink.withOpacity(0.5),
                  blurRadius: 12,
                ),
              ]
                  : [],
            ),
          );
        },
      ),
    );
  }

  // BOTTOM BUTTON
  Widget _bottomButton() {
    final isLastPage = currentPage == pages.length - 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: GestureDetector(
        onTap: nextPage,
        child: Container(
          height: 76,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            gradient: const LinearGradient(
              colors: [pink, purple, blue],
            ),
            boxShadow: [
              BoxShadow(
                color: purple.withOpacity(0.35),
                blurRadius: 22,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isLastPage ? 'Get Started' : 'Next',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 15),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 34,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ONBOARDING DATA MODEL
class OnboardingData {
  final String image;
  final String description;
  final List<FeatureData> features;

  OnboardingData({
    required this.image,
    required this.description,
    required this.features,
  });
}

// FEATURE DATA MODEL
class FeatureData {
  final IconData icon;
  final String title;
  final Color color;

  FeatureData(
      this.icon,
      this.title,
      this.color,
      );
}
import 'package:flutter/material.dart';

class GoLiveScreen extends StatefulWidget {
  const GoLiveScreen({super.key});

  @override
  State<GoLiveScreen> createState() => _GoLiveScreenState();
}

class _GoLiveScreenState extends State<GoLiveScreen> {
  static const Color bg = Color(0xFF070619);
  static const Color surface = Color(0xFF17132F);
  static const Color pink = Color(0xFFFF27C8);
  static const Color purple = Color(0xFF9B25FF);
  static const Color blue = Color(0xFF00CFFF);
  static const Color muted = Color(0xFFAAA6C5);

  final TextEditingController titleController =
  TextEditingController(text: 'Welcome to my live stream!');

  String selectedCategory = 'Chat';
  bool beautyFilter = true;
  bool commentsEnabled = true;
  bool isLive = false;

  final List<String> categories = [
    'Chat',
    'Music',
    'Dance',
    'Gaming',
    'Talent',
    'Lifestyle',
  ];

  void showDemoMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$message - Demo only'),
        backgroundColor: purple,
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: const Text(
          'Go Live',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => showDemoMessage('Live settings'),
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Camera preview placeholder
              Container(
                height: 310,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF120D28),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: purple.withOpacity(0.6),
                    width: 1.3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: purple.withOpacity(0.15),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.videocam_outlined,
                            size: 65,
                            color: Color(0xFFAAA6C5),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Camera Preview',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Camera integration coming soon',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 15,
                      left: 15,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.circle, color: pink, size: 9),
                            SizedBox(width: 7),
                            Text(
                              'NOT LIVE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Row(
                        children: [
                          _PreviewButton(
                            icon: Icons.flip_camera_android,
                            onTap: () => showDemoMessage('Switch camera'),
                          ),
                          const SizedBox(width: 9),
                          _PreviewButton(
                            icon: Icons.flash_on_outlined,
                            onTap: () => showDemoMessage('Flash'),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 15,
                      right: 15,
                      child: _PreviewButton(
                        icon: Icons.mic_none_rounded,
                        onTap: () => showDemoMessage('Microphone'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Stream Title',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Enter your live stream title',
                  hintStyle: const TextStyle(color: muted),
                  filled: true,
                  fillColor: surface,
                  prefixIcon:
                  const Icon(Icons.edit_outlined, color: pink),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Choose Category',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 13),

              Wrap(
                spacing: 9,
                runSpacing: 10,
                children: categories.map((category) {
                  final selected = selectedCategory == category;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedCategory = category);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? const LinearGradient(
                          colors: [purple, pink],
                        )
                            : null,
                        color: selected ? null : surface,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: selected
                              ? Colors.transparent
                              : purple.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),

              const Text(
                'Live Settings',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              _SettingTile(
                icon: Icons.face_retouching_natural,
                title: 'Beauty Filter',
                subtitle: 'Enhance your appearance',
                value: beautyFilter,
                onChanged: (value) {
                  setState(() => beautyFilter = value);
                },
              ),
              _SettingTile(
                icon: Icons.chat_bubble_outline,
                title: 'Live Comments',
                subtitle: 'Allow viewers to comment',
                value: commentsEnabled,
                onChanged: (value) {
                  setState(() => commentsEnabled = value);
                },
              ),

              const SizedBox(height: 25),

              GestureDetector(
                onTap: () {
                  if (titleController.text.trim().isEmpty) {
                    showDemoMessage('Please enter a stream title');
                    return;
                  }

                  setState(() => isLive = !isLive);
                  showDemoMessage(
                    isLive ? 'Demo live started' : 'Demo live ended',
                  );
                },
                child: Container(
                  height: 58,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [pink, purple, blue],
                    ),
                    borderRadius: BorderRadius.circular(17),
                    boxShadow: [
                      BoxShadow(
                        color: purple.withOpacity(0.35),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isLive ? Icons.stop_circle : Icons.wifi_tethering,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isLive ? 'END DEMO LIVE' : 'START LIVE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 13),
              const Center(
                child: Text(
                  'Demo interface only • No actual broadcast is started',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomNavigation(),
    );
  }

  Widget _bottomNavigation() {
    return Container(
      height: 75,
      decoration: const BoxDecoration(
        color: Color(0xFF100B24),
        border: Border(top: BorderSide(color: Color(0xFF292044))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_rounded, 'Home', '/home'),
          _navItem(Icons.explore_rounded, 'Explore', '/explore'),
          GestureDetector(
            onTap: () {},
            child: Container(
              height: 53,
              width: 53,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [pink, purple, blue]),
                boxShadow: [BoxShadow(color: purple, blurRadius: 15)],
              ),
              child: const Icon(
                Icons.videocam_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          _navItem(Icons.wallet_rounded, 'Wallet', '/wallet'),
          _navItem(Icons.person_rounded, 'Profile', '/profile'),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushReplacementNamed(context, route),
      child: SizedBox(
        width: 65,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: muted, size: 23),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _PreviewButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 39,
        width: 39,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.55),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF17132F),
        borderRadius: BorderRadius.circular(15),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFFFF27C8),
        secondary: Icon(icon, color: const Color(0xFF9B25FF)),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFFAAA6C5),
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
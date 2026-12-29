import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:system_live/services/livekit_service.dart';

class GoLiveScreen extends StatefulWidget {
  const GoLiveScreen({super.key});

  @override
  State<GoLiveScreen> createState() => _GoLiveScreenState();
}

class _GoLiveScreenState extends State<GoLiveScreen> {
  static const Color pink = Color(0xFFFF16B8);
  static const Color purple = Color(0xFF9B16FF);
  static const Color blue = Color(0xFF00CFFF);

  final LiveKitService liveKit = LiveKitService();
  final TextEditingController titleController =
  TextEditingController(text: 'Live with Pooja ❤️');

  String selectedCategory = 'Video Live';

  bool isLive = false;
  bool isConnecting = false;
  bool microphoneEnabled = true;
  bool beautyEnabled = true;
  bool filterEnabled = false;
  bool effectsEnabled = false;

  final List<String> categories = [
    'Video Live',
    'Audio Live',
    'Chat',
    'Music',
    'Gaming',
    'Dance',
  ];

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: purple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> startLive() async {
    if (titleController.text.trim().isEmpty) {
      showMessage('Please enter a live title');
      return;
    }

    if (isConnecting || isLive) return;

    setState(() => isConnecting = true);

    final roomName =
        'system-live-${DateTime.now().millisecondsSinceEpoch}';

    try {
      await liveKit.connect(
        roomName: roomName,
        participantName: 'SYSTEM LIVE Host',
        isHost: true,
      );

      if (!mounted) return;

      setState(() {
        isLive = true;
        isConnecting = false;
        microphoneEnabled = true;
      });

      showMessage('You are now LIVE!');
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLive = false;
        isConnecting = false;
      });

      showMessage(error.toString());
    }
  }

  Future<void> endLive() async {
    try {
      await liveKit.disconnect();

      if (!mounted) return;

      setState(() {
        isLive = false;
        isConnecting = false;
      });

      showMessage('Live stream ended');
    } catch (error) {
      showMessage('Could not end live: $error');
    }
  }

  Future<void> toggleMicrophone() async {
    if (!isLive) {
      setState(() => microphoneEnabled = !microphoneEnabled);
      showMessage(
        microphoneEnabled
            ? 'Microphone enabled for your broadcast'
            : 'Microphone muted',
      );
      return;
    }

    final nextValue = !microphoneEnabled;

    try {
      await liveKit.setMicrophoneEnabled(nextValue);

      if (mounted) {
        setState(() => microphoneEnabled = nextValue);
      }
    } catch (error) {
      showMessage('Microphone error: $error');
    }
  }

  Future<void> toggleCamera() async {
    if (!isLive) {
      showMessage('Start your live stream to switch cameras');
      return;
    }

    try {
      await liveKit.switchCamera();
      if (mounted) setState(() {});
    } catch (error) {
      showMessage(error.toString());
    }
  }

  Future<void> toggleBeauty() async {
    setState(() => beautyEnabled = !beautyEnabled);
    showMessage(
      beautyEnabled
          ? 'Beauty option selected'
          : 'Beauty option disabled',
    );
  }

  Future<void> toggleFilter() async {
    setState(() => filterEnabled = !filterEnabled);
    showMessage('Filter selection updated');
  }

  Future<void> toggleEffects() async {
    setState(() => effectsEnabled = !effectsEnabled);
    showMessage('Effects selection updated');
  }

  Widget _cameraPreview() {
    final track = liveKit.localVideoTrack;

    if (isLive && track != null) {
      return SizedBox.expand(
        child: VideoTrackRenderer(
          track,
          fit: VideoViewFit.cover,
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF19082B),
            Color(0xFF39104D),
            Color(0xFF17091F),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 100,
            left: -70,
            child: _glowCircle(210, purple),
          ),
          Positioned(
            bottom: 180,
            right: -80,
            child: _glowCircle(230, pink),
          ),
          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.videocam_outlined,
                  color: Colors.white70,
                  size: 65,
                ),
                SizedBox(height: 12),
                Text(
                  'Camera Preview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Your camera will appear here',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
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
        color: color.withOpacity(0.18),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 80,
            spreadRadius: 25,
          ),
        ],
      ),
    );
  }

  Widget _brand() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.play_circle_fill_rounded,
          size: 38,
          color: pink,
        ),
        const SizedBox(width: 7),
        const Text(
          'SYSTEM ',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        const Text(
          'LIVE',
          style: TextStyle(
            color: pink,
            fontSize: 25,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
      ],
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 7, 13, 8),
      child: Row(
        children: [
          _roundButton(
            Icons.arrow_back_ios_new_rounded,
                () {
              if (isLive) {
                showMessage('End your live stream before leaving');
              } else {
                Navigator.maybePop(context);
              }
            },
          ),
          const Spacer(),
          _brand(),
          const Spacer(),
          _roundButton(
            Icons.cameraswitch_outlined,
            toggleCamera,
          ),
        ],
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: SizedBox(
        height: 43,
        width: 43,
        child: Icon(
          icon,
          color: Colors.white,
          size: 27,
        ),
      ),
    );
  }

  Widget _liveDetailsPanel() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xCC301A3C),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.2),
            blurRadius: 20,
          ),
        ],
      ),
      child: Row(
        children: [
          _coverEditor(),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Live Title',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  height: 47,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.23),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: titleController,
                          maxLength: 50,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                            hintText: 'Enter live title',
                            hintStyle: TextStyle(
                              color: Colors.white54,
                            ),
                            contentPadding: EdgeInsets.only(bottom: 8),
                          ),
                        ),
                      ),
                      Text(
                        '${titleController.text.length}/50',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Category',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                _categoryDropdown(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _coverEditor() {
    return InkWell(
      onTap: () => showMessage('Cover photo picker will be connected'),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 91,
        height: 145,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: const LinearGradient(
            colors: [purple, pink],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: pink.withOpacity(0.8),
            width: 1.2,
          ),
        ),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            const Center(
              child: Icon(
                Icons.image_outlined,
                color: Colors.white,
                size: 35,
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.45),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(14),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Edit Cover',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                  SizedBox(width: 3),
                  Icon(
                    Icons.edit,
                    color: Colors.white,
                    size: 11,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryDropdown() {
    return Container(
      height: 43,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.23),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCategory,
          isExpanded: true,
          dropdownColor: const Color(0xFF382044),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.white,
          ),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
          items: categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Row(
                children: [
                  const Icon(
                    Icons.videocam_rounded,
                    color: pink,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(category),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedCategory = value);
            }
          },
        ),
      ),
    );
  }

  Widget _toolsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _tool(
            Icons.auto_awesome,
            'Beauty',
            beautyEnabled,
            toggleBeauty,
          ),
          _tool(
            Icons.filter_vintage_rounded,
            'Filter',
            filterEnabled,
            toggleFilter,
          ),
          _tool(
            Icons.auto_awesome_outlined,
            'Effects',
            effectsEnabled,
            toggleEffects,
          ),
          _tool(
            Icons.cameraswitch_outlined,
            'Flip',
            false,
            toggleCamera,
          ),
          _tool(
            microphoneEnabled
                ? Icons.mic_none_rounded
                : Icons.mic_off_rounded,
            'Mute',
            !microphoneEnabled,
            toggleMicrophone,
          ),
          _tool(
            Icons.settings_outlined,
            'Settings',
            false,
                () => showMessage('Live settings'),
          ),
        ],
      ),
    );
  }

  Widget _tool(
      IconData icon,
      String label,
      bool active,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 52,
        child: Column(
          children: [
            Icon(
              icon,
              color: active ? pink : Colors.white,
              size: 29,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _goLiveButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: InkWell(
        onTap: isConnecting
            ? null
            : isLive
            ? endLive
            : startLive,
        borderRadius: BorderRadius.circular(40),
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [pink, purple],
            ),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: Colors.white.withOpacity(0.8),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: pink.withOpacity(0.45),
                blurRadius: 23,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Center(
            child: isConnecting
                ? const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isLive
                      ? Icons.stop_circle_outlined
                      : Icons.sensors_rounded,
                  color: Colors.white,
                  size: 27,
                ),
                const SizedBox(width: 12),
                Text(
                  isLive ? 'End Live' : 'Go Live',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    if (isLive) {
      liveKit.disconnect();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF17091F),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: _cameraPreview(),
              ),

              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.38),
                          Colors.transparent,
                          Colors.black.withOpacity(0.12),
                          const Color(0xFF17091F).withOpacity(0.75),
                        ],
                        stops: const [0, 0.28, 0.62, 1],
                      ),
                    ),
                  ),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    _topBar(),

                    const Spacer(),

                    _liveDetailsPanel(),

                    const SizedBox(height: 28),

                    _toolsRow(),

                    const SizedBox(height: 35),

                    _goLiveButton(),

                    const SizedBox(height: 30),
                  ],
                ),
              ),

              if (isLive)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 65,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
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
            ],
          );
        },
      ),
    );
  }
}
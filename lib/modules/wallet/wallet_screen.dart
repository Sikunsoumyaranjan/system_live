import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/modules/go_live/go_live_screen.dart';
import 'package:system_live/modules/profile/notification_settings_screen.dart';

const _ink = Color(0xFF17122C);
const _muted = Color(0xFF6E607B);
const _purple = Color(0xFF7C0CDB);
const _pink = Color(0xFFDE08AB);
const _tile = Color(0xFFFBE9FB);
const _surface = Color(0xFFFFF9FF);

const _sampleTransactions = [
  (
    title: 'Received Gift from Aman Singh',
    detail: 'Crown ×5',
    amount: '+₹1,250',
    date: 'Today, 09:30 AM',
    credit: true,
  ),
  (
    title: 'Withdraw to Bank',
    detail: 'Bank transfer',
    amount: '−₹5,000',
    date: 'Yesterday, 06:20 PM',
    credit: false,
  ),
];

typedef _Transaction = ({
  String title,
  String detail,
  String amount,
  String date,
  bool credit,
});

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key, this.onGoLive});

  final VoidCallback? onGoLive;
  static const String previewBalance = '12,450';

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _showBalance = true;

  void _openGoLive() {
    final onGoLive = widget.onGoLive;
    if (onGoLive != null) {
      onGoLive();
      return;
    }
    Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const GoLiveScreen()));
  }

  void _openSection(String title, List<Widget> contents) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surface,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              ...contents,
            ],
          ),
        ),
      ),
    );
  }

  void _openTransactions({bool search = false, bool giftsOnly = false}) {
    _openSection(giftsOnly ? 'Gifts Received' : 'Transactions', [
      const Text('Sample activity', style: TextStyle(color: _muted)),
      const SizedBox(height: 10),
      if (search)
        const _TransactionSearch()
      else
        for (final entry in _sampleTransactions)
          if (!giftsOnly || entry.credit) _TransactionRow(entry: entry),
    ]);
  }

  void _openEarnings() {
    _openSection('My Earnings', [
      const Text('Sample earnings', style: TextStyle(color: _muted)),
      const SizedBox(height: 10),
      const _EarningsOverview(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 3, 14, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Wallet',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 27,
                            height: 1.08,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Text(
                        'Preview',
                        style: TextStyle(
                          color: _purple,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _balanceCard(),
                  const SizedBox(height: 14),
                  _shortcuts(),
                  const SizedBox(height: 14),
                  _creatorCard(),
                  const SizedBox(height: 5),
                  _sectionHeading(
                    'Earnings Overview',
                    Icons.bar_chart_rounded,
                    _openEarnings,
                  ),
                  const _EarningsOverview(),
                  const SizedBox(height: 5),
                  _sectionHeading(
                    'Recent Transactions',
                    Icons.history_rounded,
                    _openTransactions,
                  ),
                  for (final entry in _sampleTransactions)
                    _TransactionRow(entry: entry),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    const buttonStyle = ButtonStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.zero),
      minimumSize: WidgetStatePropertyAll(Size(38, 44)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 78),
            child: EntryBrand(compact: true, logoSize: 32, fontSize: 21),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              style: buttonStyle,
              tooltip: 'Settings',
              onPressed: () => Get.toNamed(AppRoutes.settings),
              icon: const Icon(Icons.menu_rounded, color: _ink),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  style: buttonStyle,
                  tooltip: 'Notification settings',
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => const NotificationSettingsScreen(),
                    ),
                  ),
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: _ink,
                  ),
                ),
                IconButton(
                  style: buttonStyle,
                  tooltip: 'Search transactions',
                  onPressed: () => _openTransactions(search: true),
                  icon: const Icon(Icons.search_rounded, color: _ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceCard() {
    return _WalletBanner(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'My Balance',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      children: [
                        const SizedBox.square(
                          dimension: 28,
                          child: CustomPaint(painter: _BlueGem()),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _showBalance
                                  ? WalletScreen.previewBalance
                                  : '••••••',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: _showBalance
                              ? 'Hide balance'
                              : 'Show balance',
                          onPressed: () =>
                              setState(() => _showBalance = !_showBalance),
                          icon: Icon(
                            _showBalance
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Sample balance',
                      style: TextStyle(
                        color: Color(0xFFF8DEFF),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Expanded(
                flex: 4,
                child: AspectRatio(
                  aspectRatio: 1.34,
                  child: CustomPaint(painter: _RewardChest()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _balanceAction(
                  'Recharge',
                  Icons.add_rounded,
                  filled: true,
                  onPressed: () => _openSection('Recharge', const [
                    Text('Coin purchases are unavailable in this preview.'),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _balanceAction(
                  'Withdraw',
                  Icons.account_balance_wallet_outlined,
                  onPressed: () => _openSection('Withdraw', const [
                    Text('Bank withdrawals are unavailable in this preview.'),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _balanceAction(
    String label,
    IconData icon, {
    required VoidCallback onPressed,
    bool filled = false,
  }) {
    final color = filled ? _purple : Colors.white;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: filled ? Colors.white : Colors.transparent,
        foregroundColor: color,
        side: const BorderSide(color: Colors.white, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 19),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shortcuts() {
    final items = [
      (
        title: 'Transactions',
        icon: Icons.schedule_rounded,
        color: _purple,
        open: () => _openTransactions(),
      ),
      (
        title: 'Gifts Received',
        icon: Icons.card_giftcard_rounded,
        color: const Color(0xFFDC4A22),
        open: () => _openTransactions(giftsOnly: true),
      ),
      (
        title: 'My Earnings',
        icon: Icons.workspace_premium_rounded,
        color: const Color(0xFFECA000),
        open: _openEarnings,
      ),
      (
        title: 'Bank Details',
        icon: Icons.account_balance_rounded,
        color: _purple,
        open: () => _openSection('Bank Details', const [
          Text('Adding a bank account is unavailable in this preview.'),
        ]),
      ),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0) const SizedBox(width: 6),
          Expanded(
            child: Material(
              color: _tile,
              borderRadius: BorderRadius.circular(15),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: item.open,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 77),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 8,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item.icon, size: 29, color: item.color),
                        const SizedBox(height: 4),
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            height: 1.12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _creatorCard() {
    return _WalletBanner(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Become a Creator',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Go live and receive gifts',
                  style: TextStyle(
                    color: Color(0xFFFFE5FF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                OutlinedButton(
                  onPressed: _openGoLive,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: _pink,
                    side: const BorderSide(color: Colors.white),
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Go Live Now ▸',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Image.asset(
              'assets/images/onboarding/reference_rewards.png',
              height: 75,
              fit: BoxFit.contain,
              cacheWidth: 320,
              excludeFromSemantics: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title, IconData icon, VoidCallback onOpen) {
    return Row(
      children: [
        Icon(icon, color: _pink, size: 19),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        TextButton(
          onPressed: onOpen,
          child: const Text(
            'See All ›',
            style: TextStyle(
              color: _ink,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _WalletBanner extends StatelessWidget {
  const _WalletBanner({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [Color(0xFF5200A8), Color(0xFF8906DD), Color(0xFFD008DB)],
          ),
        ),
        child: CustomPaint(
          painter: const _BannerHighlights(),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class _EarningsOverview extends StatelessWidget {
  const _EarningsOverview();

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        label: 'Total Earnings',
        amount: '₹28,500',
        icon: Icons.toll,
        color: Color(0xFFF19100),
      ),
      (
        label: 'This Month',
        amount: '₹6,750',
        icon: Icons.trending_up_rounded,
        color: Color(0xFF13A353),
      ),
      (
        label: 'Last Month',
        amount: '₹5,320',
        icon: Icons.calendar_month_rounded,
        color: _pink,
      ),
    ];
    return Row(
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 62),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
              decoration: BoxDecoration(
                color: _tile,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  Icon(item.icon, color: item.color, size: 22),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            item.amount,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.entry});

  final _Transaction entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .8),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFF1DFF5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: _tile,
            child: Icon(
              entry.credit
                  ? Icons.card_giftcard_rounded
                  : Icons.account_balance_rounded,
              size: 18,
              color: entry.credit ? const Color(0xFFDC4A22) : _purple,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  entry.detail,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  entry.amount,
                  style: TextStyle(
                    color: entry.credit
                        ? const Color(0xFF098139)
                        : const Color(0xFFC70775),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  entry.date,
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionSearch extends StatefulWidget {
  const _TransactionSearch();

  @override
  State<_TransactionSearch> createState() => _TransactionSearchState();
}

class _TransactionSearchState extends State<_TransactionSearch> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matches = _sampleTransactions.where(
      (entry) =>
          '${entry.title} ${entry.detail}'.toLowerCase().contains(_query),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search sample transactions',
          ),
          onChanged: (value) =>
              setState(() => _query = value.trim().toLowerCase()),
        ),
        const SizedBox(height: 10),
        if (matches.isEmpty)
          const Text('No matching transactions.')
        else
          for (final entry in matches) _TransactionRow(entry: entry),
      ],
    );
  }
}

class _BannerHighlights extends CustomPainter {
  const _BannerHighlights();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .45, size.height)
      ..quadraticBezierTo(
        size.width * .72,
        size.height * .18,
        size.width * 1.06,
        -size.height * .07,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x0AFFFFFF), Color(0x54F050FF)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_BannerHighlights oldDelegate) => false;
}

class _BlueGem extends CustomPainter {
  const _BlueGem();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 32, size.height / 32);
    _drawGem(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BlueGem oldDelegate) => false;
}

void _drawGem(Canvas canvas) {
  const left = Offset(0, 12);
  const right = Offset(32, 12);
  const tip = Offset(16, 29);
  const topLeft = Offset(7, 4);
  const topRight = Offset(25, 4);
  const middleLeft = Offset(9, 12);
  const middleRight = Offset(23, 12);
  _shape(canvas, [left, topLeft, topRight, right], const Color(0xFF69EEFF));
  _shape(canvas, [left, middleLeft, tip], const Color(0xFF2085F8));
  _shape(canvas, [middleLeft, middleRight, tip], const Color(0xFF4AE1FD));
  _shape(canvas, [middleRight, right, tip], const Color(0xFF098AD9));
  _shape(canvas, [topLeft, Offset(18, 4), middleLeft], const Color(0xFFB9F9FF));
}

void _shape(Canvas canvas, List<Offset> points, Color color) {
  canvas.drawPath(Path()..addPolygon(points, true), Paint()..color = color);
}

class _RewardChest extends CustomPainter {
  const _RewardChest();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 140, size.height / 102);
    const gold = Color(0xFFFFB42B);
    const edge = Color(0xFFFFDA66);
    final paint = Paint();
    canvas.drawOval(
      const Rect.fromLTWH(19, 89, 109, 11),
      paint..color = const Color(0x3D30004D),
    );
    _shape(canvas, const [
      Offset(31, 49),
      Offset(47, 11),
      Offset(105, 13),
      Offset(121, 47),
    ], gold);
    _shape(canvas, const [
      Offset(39, 45),
      Offset(52, 19),
      Offset(101, 21),
      Offset(111, 45),
    ], const Color(0xFF630F83));
    _shape(canvas, const [
      Offset(47, 11),
      Offset(56, 6),
      Offset(112, 10),
      Offset(105, 13),
    ], edge);
    _shape(canvas, const [
      Offset(105, 13),
      Offset(112, 10),
      Offset(128, 43),
      Offset(121, 47),
    ], const Color(0xFFE98126));

    _shape(canvas, const [
      Offset(24, 61),
      Offset(46, 43),
      Offset(116, 43),
      Offset(130, 60),
    ], const Color(0xFF6817A1));
    for (final gem in const [
      (x: 41.0, y: 43.0, scale: .64),
      (x: 55.0, y: 34.0, scale: .85),
      (x: 80.0, y: 38.0, scale: .70),
      (x: 101.0, y: 46.0, scale: .54),
      (x: 65.0, y: 47.0, scale: .72),
    ]) {
      canvas.save();
      canvas.translate(gem.x, gem.y);
      canvas.scale(gem.scale);
      _drawGem(canvas);
      canvas.restore();
    }

    _shape(canvas, const [
      Offset(24, 63),
      Offset(106, 69),
      Offset(105, 97),
      Offset(31, 88),
    ], gold);
    _shape(canvas, const [
      Offset(31, 69),
      Offset(100, 74),
      Offset(99, 91),
      Offset(36, 84),
    ], const Color(0xFFD820B9));
    _shape(canvas, const [
      Offset(106, 69),
      Offset(130, 60),
      Offset(125, 87),
      Offset(105, 97),
    ], const Color(0xFFE98A1E));
    _shape(canvas, const [
      Offset(111, 72),
      Offset(124, 67),
      Offset(120, 83),
      Offset(110, 89),
    ], const Color(0xFF9F119C));
    _shape(canvas, const [
      Offset(24, 61),
      Offset(105, 66),
      Offset(130, 57),
      Offset(130, 61),
      Offset(106, 71),
      Offset(24, 65),
    ], edge);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(62, 67, 14, 13),
        const Radius.circular(3),
      ),
      paint..color = edge,
    );
    canvas.drawCircle(
      const Offset(69, 73),
      2,
      paint..color = const Color(0xFFA82A75),
    );
    for (final point in const [
      Offset(21, 33),
      Offset(130, 27),
      Offset(9, 56),
    ]) {
      _shape(canvas, [
        point.translate(0, -5),
        point.translate(1.4, -1.3),
        point.translate(4, 0),
        point.translate(1.4, 1.3),
        point.translate(0, 5),
        point.translate(-1.4, 1.3),
        point.translate(-4, 0),
        point.translate(-1.4, -1.3),
      ], const Color(0xFFFFD2FB));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RewardChest oldDelegate) => false;
}

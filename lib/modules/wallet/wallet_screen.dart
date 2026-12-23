import 'package:flutter/material.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  static const Color bg = Color(0xFF070619);
  static const Color surface = Color(0xFF17132F);
  static const Color pink = Color(0xFFFF27C8);
  static const Color purple = Color(0xFF9B25FF);
  static const Color blue = Color(0xFF00CFFF);
  static const Color muted = Color(0xFFAAA6C5);

  void _openPage(BuildContext context, String route) {
    if (route == '/wallet') return;
    Navigator.pushReplacementNamed(context, route);
  }

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: purple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Wallet',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Manage your coins and earnings',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 25),

              _balanceCard(),

              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      icon: Icons.add_circle_outline,
                      title: 'Buy Coins',
                      gradient: const [pink, purple],
                      onTap: () => _message(
                        context,
                        'Demo: Coin purchase will be integrated later.',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _actionButton(
                      icon: Icons.account_balance_rounded,
                      title: 'Withdraw',
                      gradient: const [blue, purple],
                      onTap: () => _message(
                        context,
                        'Demo: Withdrawal feature will be integrated later.',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              _sectionTitle('Coin Packages', 'Choose your package'),
              const SizedBox(height: 14),

              _coinPackage(context, '100', '₹99', 'Starter'),
              _coinPackage(context, '500', '₹449', 'Popular'),
              _coinPackage(context, '1,000', '₹899', 'Best Value'),
              _coinPackage(context, '5,000', '₹4,299', 'Premium'),

              const SizedBox(height: 28),

              _sectionTitle('Recent Transactions', 'View all'),
              const SizedBox(height: 14),

              _transaction(
                Icons.card_giftcard_rounded,
                'Welcome Bonus',
                'Demo credit',
                '+500',
                true,
              ),
              _transaction(
                Icons.favorite_rounded,
                'Gift Sent',
                'Sent to Pooja',
                '-100',
                false,
              ),
              _transaction(
                Icons.monetization_on_rounded,
                'Live Reward',
                'Creator reward',
                '+250',
                true,
              ),
              _transaction(
                Icons.card_giftcard_rounded,
                'Gift Received',
                'From Riya',
                '+150',
                true,
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: purple.withOpacity(.25),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: blue,
                      size: 22,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This is a demo wallet. Payments and real coin transactions are not active.',
                        style: TextStyle(
                          color: muted,
                          fontSize: 11,
                          height: 1.5,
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
      bottomNavigationBar: _bottomNavigation(context),
    );
  }

  Widget _balanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8C1DCE), Color(0xFF4013A4), Color(0xFF101A56)],
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(.3),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded,
                  color: Colors.white70, size: 21),
              SizedBox(width: 8),
              Text(
                'Available Balance',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Spacer(),
              Icon(Icons.more_horiz, color: Colors.white),
            ],
          ),
          const SizedBox(height: 17),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.monetization_on_rounded,
                  color: Color(0xFFFFD34E), size: 34),
              SizedBox(width: 10),
              Text(
                '2,450',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(width: 7),
              Text(
                'Coins',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            color: Colors.white.withOpacity(.2),
          ),
          const SizedBox(height: 15),
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Earnings',
                        style: TextStyle(color: Colors.white70, fontSize: 11)),
                    SizedBox(height: 5),
                    Text('₹1,250',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        )),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Spent',
                        style: TextStyle(color: Colors.white70, fontSize: 11)),
                    SizedBox(height: 5),
                    Text('₹650',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        )),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String title,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 19),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(color: muted, fontSize: 10),
        ),
      ],
    );
  }

  Widget _coinPackage(
      BuildContext context,
      String coins,
      String price,
      String label,
      ) {
    final popular = label == 'Popular';

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: popular ? pink.withOpacity(.65) : Colors.white12,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.monetization_on_rounded,
            color: Color(0xFFFFD34E),
            size: 29,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$coins Coins',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _message(
              context,
              'Demo: Payment gateway is not connected.',
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: purple,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Text(
                'Buy',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _transaction(
      IconData icon,
      String title,
      String subtitle,
      String amount,
      bool isCredit,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: purple.withOpacity(.18),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: pink, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          Text(
            '${isCredit ? '+' : ''}$amount',
            style: TextStyle(
              color: isCredit ? const Color(0xFF42E69B) : Colors.redAccent,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BOTTOM NAVIGATION
  // ==========================================

  Widget _bottomNavigation(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFF100B24),
          border: Border(
            top: BorderSide(color: purple.withOpacity(.35)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(context, Icons.home_rounded, 'Home', 0, '/home'),
            _navItem(context, Icons.explore_rounded, 'Explore', 1, '/explore'),

            GestureDetector(
              onTap: () => _openPage(context, '/go-live'),
              child: Transform.translate(
                offset: const Offset(0, -9),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [pink, purple, blue],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: pink.withOpacity(.45),
                            blurRadius: 15,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.videocam_rounded,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Go Live',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            _navItem(
              context,
              Icons.account_balance_wallet_rounded,
              'Wallet',
              3,
              '/wallet',
            ),
            _navItem(context, Icons.person_rounded, 'Profile', 4, '/profile'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
      BuildContext context,
      IconData icon,
      String label,
      int index,
      String route,
      ) {
    final selected = index == 3;

    return GestureDetector(
      onTap: () => _openPage(context, route),
      child: SizedBox(
        width: 62,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 21,
              color: selected ? pink : muted,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: selected ? pink : muted,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
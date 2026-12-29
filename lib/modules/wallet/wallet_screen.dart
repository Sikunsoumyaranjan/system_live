import 'package:flutter/material.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  // Shared with DiscoveryHeader
  static const String previewBalance = '2,450';

  static const Color pink = Color(0xFFFF4FA3);
  static const Color purple = Color(0xFF9B6BFF);
  static const Color navy = Color(0xFF25213B);
  static const Color grey = Color(0xFF888594);
  static const Color border = Color(0xFFF0EDF3);

  static const List<Map<String, String>> packages = [
    {'coins': '100', 'price': '₹99'},
    {'coins': '500', 'price': '₹449'},
    {'coins': '1,000', 'price': '₹899'},
    {'coins': '2,500', 'price': '₹2,199'},
    {'coins': '5,000', 'price': '₹4,299'},
    {'coins': '10,000', 'price': '₹8,499'},
  ];

  static const List<Map<String, dynamic>> transactions = [
    {
      'title': 'Welcome Bonus',
      'date': 'Today',
      'amount': '+500',
      'credit': true,
      'icon': Icons.card_giftcard_rounded,
    },
    {
      'title': 'Gift Sent',
      'date': 'Yesterday',
      'amount': '-100',
      'credit': false,
      'icon': Icons.card_giftcard_rounded,
    },
    {
      'title': 'Live Reward',
      'date': '28 Dec 2026',
      'amount': '+250',
      'credit': true,
      'icon': Icons.stars_rounded,
    },
  ];

  void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Wallet',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: navy,
                ),
              ),

              const SizedBox(height: 25),

              _balanceSection(),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 51,
                child: ElevatedButton(
                  onPressed: () {
                    showMessage(
                      context,
                      'Recharge payment gateway will be connected later.',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pink,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Recharge Now',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Recharge Coins',
                style: TextStyle(
                  color: navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Choose a coin package',
                style: TextStyle(
                  color: grey,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 15),

              _packageGrid(context),

              const SizedBox(height: 30),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Transaction History',
                      style: TextStyle(
                        color: navy,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      showMessage(
                        context,
                        'Showing available demo transactions.',
                      );
                    },
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        color: purple,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              ...transactions.map(
                    (transaction) => _transactionItem(transaction),
              ),

              const SizedBox(height: 15),

              const Center(
                child: Text(
                  'SYSTEM LIVE • Secure Wallet',
                  style: TextStyle(
                    color: grey,
                    fontSize: 11,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _balanceSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 19,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F9),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFFFE2ED),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Available Coins',
            style: TextStyle(
              color: grey,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 13),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: Color(0xFFFFB936),
                size: 37,
              ),
              const SizedBox(width: 10),
              const Text(
                previewBalance,
                style: TextStyle(
                  color: navy,
                  fontSize: 35,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'Your current wallet balance',
            style: TextStyle(
              color: grey,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _packageGrid(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: packages.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.65,
      ),
      itemBuilder: (context, index) {
        final package = packages[index];

        return InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () {
            showMessage(
              context,
              '${package['coins']} coins selected. Payment is not connected yet.',
            );
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFFFB936),
                      size: 22,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        package['coins']!,
                        style: const TextStyle(
                          color: navy,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    package['price']!,
                    style: const TextStyle(
                      color: pink,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _transactionItem(Map<String, dynamic> item) {
    final bool credit = item['credit'] as bool;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: border),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F0FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item['icon'] as IconData,
              color: purple,
              size: 21,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] as String,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item['date'] as String,
                  style: const TextStyle(
                    color: grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Text(
            item['amount'] as String,
            style: TextStyle(
              color: credit
                  ? const Color(0xFF20A66A)
                  : const Color(0xFFE45C76),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  // Mock balance
  final double currentBalance = 1250.00;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.grey[50],
        elevation: 0,
        title: const Text(
          'My Wallet',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions:[
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.black87),
            onPressed: () {
              // TODO: Show help/support
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Future: Fetch latest wallet balance & transactions from Supabase
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children:[
              _buildBalanceCard(),
              const SizedBox(height: 24),
              _buildQuickActions(),
              const SizedBox(height: 32),
              const Text(
                'Top Up Methods',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildTopUpMethods(),
              const SizedBox(height: 32),
              const Text(
                'Recent Transactions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildTransactionHistory(),
              const SizedBox(height: 80), // Padding to prevent hiding behind the FAB
            ],
          ),
        ),
      ),
    );
  }

  // --- 1. Main Balance Card ---
  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors:[Colors.blue.shade800, Colors.blue.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow:[
          BoxShadow(
            color: Colors.blue.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children:[
          const Text(
            'Available Balance',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'ETB ${currentBalance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const[
                Icon(Icons.verified_user, color: Colors.white, size: 16),
                SizedBox(width: 6),
                Text(
                  'Wallet Active & Secure',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Quick Actions Row ---
  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children:[
        _buildActionBtn(Icons.add_card, 'Top Up', Colors.green),
        _buildActionBtn(Icons.send, 'Transfer', Colors.blue),
        _buildActionBtn(Icons.account_balance, 'Bank', Colors.orange),
        _buildActionBtn(Icons.receipt_long, 'Receipts', Colors.purple),
      ],
    );
  }

  Widget _buildActionBtn(IconData icon, String label, Color color) {
    return Column(
      children:[
        InkWell(
          onTap: () {
            // TODO: Add action logic
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  // --- 3. Localized Top-Up Methods ---
  Widget _buildTopUpMethods() {
    return Row(
      children:[
        Expanded(child: _buildPaymentCard('Telebirr', Icons.phone_android, Colors.lightBlue)),
        const SizedBox(width: 12),
        Expanded(child: _buildPaymentCard('CBE Birr', Icons.account_balance_wallet, Colors.purple)),
        const SizedBox(width: 12),
        Expanded(child: _buildPaymentCard('Card', Icons.credit_card, Colors.grey.shade800)),
      ],
    );
  }

  Widget _buildPaymentCard(String title, IconData icon, Color color) {
    return InkWell(
      onTap: () {
        // TODO: Open specific payment gateway
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children:[
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // --- 4. Transaction History ---
  Widget _buildTransactionHistory() {
    // Dummy Data for Wallet Transactions
    final List<Map<String, dynamic>> transactions =[
      {
        'title': 'Adama Toll Gate',
        'subtitle': 'Toll Deduction',
        'amount': 45.00,
        'isDeduction': true,
        'date': 'Today, 10:30 AM',
        'icon': Icons.directions_car,
      },
      {
        'title': 'Top Up via Telebirr',
        'subtitle': 'Wallet Recharge',
        'amount': 500.00,
        'isDeduction': false,
        'date': 'Yesterday, 6:00 PM',
        'icon': Icons.account_balance_wallet,
      },
      {
        'title': 'Bishoftu Toll Gate',
        'subtitle': 'Toll Deduction',
        'amount': 25.00,
        'isDeduction': true,
        'date': 'Mar 18, 4:15 PM',
        'icon': Icons.directions_car,
      },
    ];

    return ListView.separated(
      shrinkWrap: true, // Crucial for embedding inside SingleChildScrollView
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final bool isDeduction = tx['isDeduction'];

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDeduction ? Colors.orange.shade50 : Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                tx['icon'],
                color: isDeduction ? Colors.orange.shade700 : Colors.green.shade600,
              ),
            ),
            title: Text(
              tx['title'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Text(
              '${tx['subtitle']} • ${tx['date']}',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            trailing: Text(
              '${isDeduction ? '-' : '+'} ETB ${tx['amount'].toStringAsFixed(2)}',
              style: TextStyle(
                color: isDeduction ? Colors.redAccent : Colors.green.shade700,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        );
      },
    );
  }
}
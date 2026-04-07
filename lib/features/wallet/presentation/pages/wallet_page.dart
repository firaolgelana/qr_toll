import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:qr_toll/features/wallet/presentation/pages/transfer_page.dart';
import '../../domain/entities/transaction_entity.dart';
import '../bloc/wallet_bloc.dart';
import '../bloc/wallet_event.dart';
import '../bloc/wallet_state.dart';


class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  @override
  void initState() {
    super.initState();
    context.read<WalletBloc>().add(FetchWalletData());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;

    return Scaffold(
      // Background handled by AppTheme
      appBar: AppBar(
        title: const Text('My Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: BlocConsumer<WalletBloc, WalletState>(
        listener: (context, state) {
          // Listeners for TopUp and Error remain the same
          if (state is WalletTopUpSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          if (state is WalletError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is WalletLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is WalletLoaded || state is WalletTopUpSuccess) {
            if (state is! WalletLoaded) return const Center(child: CircularProgressIndicator());

            return RefreshIndicator(
              onRefresh: () async {
                context.read<WalletBloc>().add(FetchWalletData());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:[
                    _buildBalanceCard(state.wallet.balance, isDark),
                    const SizedBox(height: 30),
                    Text(
                      'Quick Actions', // Renamed slightly to fit Transfer + Recharge
                      style: TextStyle(
                        fontSize: 18, 
                        fontWeight: FontWeight.bold,
                        color: onSurface,
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildTopUpMethods(context, theme), // 🔥 Updated Section
                    const SizedBox(height: 35),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children:[
                        Text(
                          'Recent Transactions',
                          style: TextStyle(
                            fontSize: 18, 
                            fontWeight: FontWeight.bold,
                            color: onSurface,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: Text('See All', style: TextStyle(color: theme.colorScheme.primary)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    state.transactions.isEmpty
                        ? _buildEmptyTransactions(onSurface)
                        : _buildTransactionHistory(state.transactions, theme),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  // --- 1. Dynamic Balance Card ---
  Widget _buildBalanceCard(double balance, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: isDark 
              ?[const Color(0xFF1E3A8A), const Color(0xFF3B82F6)] 
              :[const Color(0xFF0D47A1), const Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow:[
          BoxShadow(
            color: Colors.blue.withOpacity(isDark ? 0.1 : 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          Text(
            'Total Balance',
            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
          ),
          const SizedBox(height: 10),
          Text(
            'ETB ${balance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children:[
              const Icon(Icons.security, color: Colors.white54, size: 18),
              const SizedBox(width: 8),
              Text(
                'Secured by SHQS Highway Systems',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 2. UPDATED Functional Top Up Row ---
  Widget _buildTopUpMethods(BuildContext context, ThemeData theme) {
    return Row(
      children:[
        // Telebirr -> Coming Soon Dialog
        Expanded(child: _buildPaymentCard(context, 'Telebirr', Icons.smartphone, Colors.blue, theme, () {
          _showComingSoonDialog(context, 'Telebirr');
        })),
        const SizedBox(width: 12),
        // CBE Birr -> Coming Soon Dialog
        Expanded(child: _buildPaymentCard(context, 'CBE Birr', Icons.account_balance, Colors.purple, theme, () {
          _showComingSoonDialog(context, 'CBE Birr');
        })),
        const SizedBox(width: 12),
        // Transfer -> Navigates to Transfer Page
        Expanded(child: _buildPaymentCard(context, 'Transfer', Icons.send, Colors.orange, theme, () {
          
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TransferPage()),
          ).then((_) {
            // 🔥 FLUTTER BEST PRACTICE: 
            // This code runs the exact millisecond the Transfer Page closes!
            context.read<WalletBloc>().add(FetchWalletData());
          });
          
        })),
      ],
    );
  }

  // Modified to accept an 'onTap' function dynamically
  Widget _buildPaymentCard(BuildContext context, String title, IconData icon, Color color, ThemeData theme, VoidCallback onTap) {
    final isDark = theme.brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(isDark ? 0.15 : 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children:[
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600, 
                fontSize: 13,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 3. Functional Transaction History ---
  Widget _buildTransactionHistory(List<TransactionEntity> transactions, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final bool isDeduction = tx.type == TransactionType.tollPayment;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: isDeduction ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
              child: Icon(
                isDeduction ? Icons.toll : Icons.add_circle_outline,
                color: isDeduction ? Colors.redAccent : Colors.green,
              ),
            ),
            title: Text(
              isDeduction ? 'Highway Toll Payment' : 'Wallet Top Up',
              style: TextStyle(fontWeight: FontWeight.bold, color: onSurface),
            ),
            subtitle: Text(
              DateFormat('MMM dd, yyyy • hh:mm a').format(tx.createdAt),
              style: TextStyle(fontSize: 12, color: onSurface.withOpacity(0.5)),
            ),
            trailing: Text(
              '${isDeduction ? '-' : '+'} ETB ${tx.amount.abs().toStringAsFixed(2)}',
              style: TextStyle(
                color: isDeduction ? Colors.redAccent : Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyTransactions(Color onSurface) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children:[
            Icon(Icons.history, size: 50, color: onSurface.withOpacity(0.2)),
            const SizedBox(height: 10),
            Text('No transactions yet', style: TextStyle(color: onSurface.withOpacity(0.4))),
          ],
        ),
      ),
    );
  }

  // --- 4. NEW Coming Soon Dialog Logic ---
  void _showComingSoonDialog(BuildContext context, String provider) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF2C3440) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children:[
            Icon(Icons.info_outline, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text('Coming Soon', style: TextStyle(color: theme.colorScheme.onSurface)),
          ],
        ),
        content: Text(
          'We will connect $provider external wallet soon. Stay tuned!',
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.8), fontSize: 15),
        ),
        actions:[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
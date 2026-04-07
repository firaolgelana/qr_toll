import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/recipient_entity.dart';
import '../bloc/wallet_bloc.dart';
import '../bloc/wallet_event.dart';
import '../bloc/wallet_state.dart';

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  final PageController _pageController = PageController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  RecipientEntity? _recipient;

  @override
  void dispose() {
    _pageController.dispose();
    _emailController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // Handle custom back button logic to go back to previous steps
  void _handleBack() {
    if (_pageController.page == 1) {
      _pageController.previousPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transfer Money', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBack,
        ),
      ),
      body: BlocConsumer<WalletBloc, WalletState>(
        listener: (context, state) {
          if (state is WalletError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state is WalletRecipientVerified) {
            // STEP 1 -> STEP 2
            setState(() {
              _recipient = state.recipient;
            });
            // Dismiss keyboard
            FocusScope.of(context).unfocus();
            _pageController.animateToPage(
              1,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            );
          } else if (state is WalletTransferSuccess) {
            // STEP 2 -> STEP 3
            FocusScope.of(context).unfocus();
            _pageController.animateToPage(
              2,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is WalletTransferLoading;

          return Stack(
            children:[
              PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(), // Prevent swiping manually
                children:[
                  // PAGE 1: EMAIL INPUT
                  _buildEmailPage(theme, isDark, onSurface, isLoading),

                  // PAGE 2: AMOUNT INPUT
                  _buildAmountPage(theme, isDark, onSurface, isLoading),

                  // PAGE 3: SUCCESS
                  _buildSuccessPage(theme, isDark, onSurface),
                ],
              ),

              // LOADING OVERLAY
              if (isLoading)
                Container(
                  color: Colors.black.withOpacity(0.4),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.blue),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // ==========================================
  // PAGE 1: EMAIL VERIFICATION
  // ==========================================
  Widget _buildEmailPage(ThemeData theme, bool isDark, Color onSurface, bool isLoading) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          Text(
            'Who are you sending money to?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter the recipient\'s email address to securely verify their account before transferring funds.',
            style: TextStyle(fontSize: 14, color: onSurface.withOpacity(0.6)),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(color: onSurface),
            decoration: InputDecoration(
              labelText: 'Recipient Email',
              labelStyle: TextStyle(color: onSurface.withOpacity(0.6)),
              prefixIcon: Icon(Icons.email_outlined, color: theme.colorScheme.primary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () {
                      final email = _emailController.text.trim();
                      if (email.isNotEmpty) {
                        context.read<WalletBloc>().add(VerifyTransferRecipient(email));
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text(
                'Verify Recipient',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ==========================================
  // PAGE 2: AMOUNT INPUT
  // ==========================================
  Widget _buildAmountPage(ThemeData theme, bool isDark, Color onSurface, bool isLoading) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          // Recipient Profile Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.blue.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? Colors.white10 : Colors.blue.withOpacity(0.2)),
            ),
            child: Row(
              children:[
                CircleAvatar(
                  radius: 25,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
                  child: Icon(Icons.person, color: theme.colorScheme.primary, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:[
                      Text(
                        'Transferring to:',
                        style: TextStyle(fontSize: 12, color: onSurface.withOpacity(0.6)),
                      ),
                      Text(
                        _recipient?.fullName ?? 'Unknown User',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: onSurface),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          Text(
            'Enter Amount',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: onSurface),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: onSurface),
            decoration: InputDecoration(
              prefixText: 'ETB ',
              prefixStyle: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: onSurface.withOpacity(0.5)),
              border: InputBorder.none,
              hintText: '0.00',
              hintStyle: TextStyle(color: onSurface.withOpacity(0.2)),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () {
                      final amount = double.tryParse(_amountController.text.trim());
                      if (amount != null && amount > 0 && _recipient != null) {
                        context.read<WalletBloc>().add(
                          SubmitTransfer(recipientId: _recipient!.id, amount: amount),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Please enter a valid amount."),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text(
                'Confirm Transfer',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ==========================================
  // PAGE 3: SUCCESS VIEW
  // ==========================================
  Widget _buildSuccessPage(ThemeData theme, bool isDark, Color onSurface) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children:[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: Colors.green, size: 100),
            ),
            const SizedBox(height: 32),
            Text(
              'Transfer Successful!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: onSurface),
            ),
            const SizedBox(height: 12),
            Text(
              'You have successfully sent ETB ${_amountController.text} to ${_recipient?.fullName ?? 'the recipient'}.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: onSurface.withOpacity(0.7)),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  // Pop back to the Wallet Page
                  context.read<WalletBloc>().add(FetchWalletData());
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? Colors.white10 : Colors.grey.shade200,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  'Back to Wallet',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: onSurface),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
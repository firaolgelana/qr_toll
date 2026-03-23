import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Mock state: Toggle this to true/false to see the UI change!
  // In the future, this will come from your Supabase/Bloc state.
  bool hasActiveTrip = false; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Clean light background
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: () async {
          // Future: Fetch latest wallet balance & trip state from Supabase
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children:[
              _buildWalletCard(),
              const SizedBox(height: 24),
              _buildTripStatus(),
              const SizedBox(height: 24),
              _buildRecentActivityHeader(),
              const SizedBox(height: 12),
              _buildRecentTripsList(),
              const SizedBox(height: 80), // Padding for the bottom FAB
            ],
          ),
        ),
      ),
    );
  }

  // --- 1. App Bar ---
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.grey[50],
      elevation: 0,
      title: Row(
        children:[
          CircleAvatar(
            backgroundColor: Colors.blue.shade100,
            child: const Icon(Icons.person, color: Colors.blue),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children:[
              Text(
                'Good Morning,',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const Text(
                'Firaol Gelana', // Replace with dynamic user name
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
      actions:[
        IconButton(
          icon: const Badge(
            child: Icon(Icons.notifications_outlined, color: Colors.black87),
          ),
          onPressed: () {
            // TODO: Navigate to notifications
          },
        ),
      ],
    );
  }

  // --- 2. Wallet Card ---
  Widget _buildWalletCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors:[Colors.blue.shade700, Colors.blue.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow:[
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          const Text(
            'Wallet Balance',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          const Text(
            'ETB 1,250.00', // Replace with dynamic balance
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children:[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Trigger Top Up Flow
                  },
                  icon: const Icon(Icons.add, color: Colors.blue),
                  label: const Text(
                    'Top Up',
                    style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.history, color: Colors.white),
                  onPressed: () {
                    // TODO: Navigate to Wallet History
                  },
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  // --- 3. Trip Status (Dynamic) ---
  Widget _buildTripStatus() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasActiveTrip ? Colors.orange.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasActiveTrip ? Colors.orange.shade200 : Colors.grey.shade200,
        ),
        boxShadow:[
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children:[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: hasActiveTrip ? Colors.orange.shade100 : Colors.green.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasActiveTrip ? Icons.directions_car : Icons.check_circle_outline,
              color: hasActiveTrip ? Colors.orange.shade700 : Colors.green.shade600,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Text(
                  hasActiveTrip ? 'Active Trip: On Highway' : 'Ready for Journey',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasActiveTrip
                      ? 'Entered at Bishoftu Station\nTap scanner at exit gate.'
                      : 'Ensure sufficient balance before scanning at the entry gate.',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 4. Recent Activity Header ---
  Widget _buildRecentActivityHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children:[
        const Text(
          'Recent Trips',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: () {
            // TODO: Jump to History Tab
          },
          child: const Text('See All'),
        ),
      ],
    );
  }

  // --- 5. Recent Trips List ---
  Widget _buildRecentTripsList() {
    // Dummy Data
    final List<Map<String, dynamic>> recentTrips =[
      {
        'route': 'Addis Ababa ➔ Adama',
        'date': 'Today, 10:30 AM',
        'amount': '- ETB 45.00',
      },
      {
        'route': 'Adama ➔ Bishoftu',
        'date': 'Yesterday, 4:15 PM',
        'amount': '- ETB 25.00',
      },
    ];

    return ListView.separated(
      shrinkWrap: true, // Important since it's inside a SingleChildScrollView
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recentTrips.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final trip = recentTrips[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.receipt_long, color: Colors.blue),
            ),
            title: Text(
              trip['route'],
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              trip['date'],
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            trailing: Text(
              trip['amount'],
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        );
      },
    );
  }
}
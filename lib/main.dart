import 'package:flutter/material.dart';

void main() {
  runApp(const FinanceApp());
}

// -----------------------------------------------------------------------------
// CHAT SERVICE (Global Shared State)
// -----------------------------------------------------------------------------
class ChatMessage {
  final String text;
  final bool isClient;
  final String time;

  ChatMessage({required this.text, required this.isClient, required this.time});
}

class ChatSession {
  final String clientName;
  final List<ChatMessage> messages;
  int unreadByOwner;

  ChatSession({
    required this.clientName,
    required this.messages,
    this.unreadByOwner = 0,
  });
}

class ChatService extends ChangeNotifier {
  static final ChatService instance = ChatService._internal();

  ChatService._internal() {
    _sessions.add(ChatSession(
      clientName: 'Alex Johnson',
      messages: [
        ChatMessage(text: 'Do you have the Wireless Earbuds in black?', isClient: true, time: '10:30'),
        ChatMessage(text: 'Yes, we have 50 units left.', isClient: false, time: '10:35'),
      ],
      unreadByOwner: 0,
    ));
    _sessions.add(ChatSession(
      clientName: 'Sarah Miller',
      messages: [
        ChatMessage(text: 'Can I get an invoice for my last order?', isClient: true, time: '11:15'),
      ],
      unreadByOwner: 1,
    ));
    _sessions.add(ChatSession(
      clientName: 'Current Client',
      messages: [
        ChatMessage(text: 'Hello! Welcome to our store. How can I assist you today?', isClient: false, time: '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}'),
      ],
      unreadByOwner: 0,
    ));
  }

  final List<ChatSession> _sessions = [];

  List<ChatSession> get sessions => _sessions;

  ChatSession getSession(String clientName) {
    return _sessions.firstWhere((s) => s.clientName == clientName);
  }

  int get totalUnreadByOwner {
    return _sessions.fold(0, (sum, s) => sum + s.unreadByOwner);
  }

  void sendMessage(String clientName, String text, bool isClient) {
    final session = getSession(clientName);
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    
    session.messages.add(ChatMessage(text: text, isClient: isClient, time: timeStr));
    
    if (isClient) {
      session.unreadByOwner += 1;
    }
    notifyListeners();
  }

  void markAsReadByOwner(String clientName) {
    final session = getSession(clientName);
    if (session.unreadByOwner > 0) {
      session.unreadByOwner = 0;
      notifyListeners();
    }
  }
}

// -----------------------------------------------------------------------------
// MODELS
// -----------------------------------------------------------------------------
class Product {
  final String id;
  final String name;
  final double price;
  final double cost;
  final double commissionRate;
  final double shippingCost;
  final double advertisingCost;
  final double returnRate;
  final int salesCount;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.cost,
    required this.commissionRate,
    required this.shippingCost,
    required this.advertisingCost,
    required this.returnRate,
    required this.salesCount,
  });

  double get commissionFee => price * (commissionRate / 100);
  double get adCost => price * (advertisingCost / 100);
  double get returnCost => price * (returnRate / 100);

  double get netProfitPerUnit =>
      price - cost - commissionFee - shippingCost - adCost - returnCost;
  double get totalNetProfit => netProfitPerUnit * salesCount;
  double get totalRevenue => price * salesCount;
  double get profitMargin => price > 0 ? (netProfitPerUnit / price) * 100 : 0.0;

  double get totalAdSpend => adCost * salesCount;
  double get roas => totalAdSpend > 0 ? totalRevenue / totalAdSpend : 0.0;

  String get status {
    if (profitMargin >= 30) return 'Excellent';
    if (profitMargin >= 15) return 'Profitable';
    if (profitMargin > 0) return 'Moderate';
    return 'Loss';
  }

  Color getStatusColor(bool isDark) {
    if (profitMargin >= 30)
      return isDark ? Colors.green.shade400 : Colors.green;
    if (profitMargin >= 15) return isDark ? Colors.blue.shade400 : Colors.blue;
    if (profitMargin > 0)
      return isDark ? Colors.orange.shade400 : Colors.orange;
    return isDark ? Colors.red.shade400 : Colors.red;
  }
}

class FinanceApp extends StatefulWidget {
  const FinanceApp({super.key});

  @override
  State<FinanceApp> createState() => _FinanceAppState();
}

class _FinanceAppState extends State<FinanceApp> {
  bool _isDarkMode = false;
  bool _showSplash = true;
  bool _isAuthenticated = false;
  String _userName = '';
  String _userEmail = '';
  bool _isGuest = false;
  String? _selectedRole;

  final List<Product> _products = [
    Product(
      id: '1',
      name: 'Wireless Earbuds Pro',
      price: 89.99,
      cost: 30.0,
      commissionRate: 15.0,
      shippingCost: 5.0,
      advertisingCost: 10.0,
      returnRate: 5.0,
      salesCount: 1432,
    ),
    Product(
      id: '2',
      name: 'Smart Watch Series 5',
      price: 199.00,
      cost: 90.0,
      commissionRate: 12.0,
      shippingCost: 8.0,
      advertisingCost: 15.0,
      returnRate: 4.0,
      salesCount: 892,
    ),
    Product(
      id: '3',
      name: 'Laptop Stand Aluminum',
      price: 34.50,
      cost: 12.0,
      commissionRate: 15.0,
      shippingCost: 6.0,
      advertisingCost: 8.0,
      returnRate: 3.0,
      salesCount: 2104,
    ),
    Product(
      id: '4',
      name: 'USB-C Hub 8-in-1',
      price: 45.00,
      cost: 25.0,
      commissionRate: 15.0,
      shippingCost: 4.0,
      advertisingCost: 12.0,
      returnRate: 8.0,
      salesCount: 540,
    ),
    Product(
      id: '5',
      name: 'Mechanical Keyboard',
      price: 120.00,
      cost: 50.0,
      commissionRate: 15.0,
      shippingCost: 8.0,
      advertisingCost: 10.0,
      returnRate: 2.0,
      salesCount: 320,
    ),
  ];

  void _toggleTheme(bool value) {
    setState(() {
      _isDarkMode = value;
    });
  }

  void _addProduct(Product p) {
    setState(() {
      _products.add(p);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance Analytics',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E293B), // Dark navy
          brightness: Brightness.light,
          primary: const Color(0xFF1E293B),
          secondary: const Color(0xFF8B5CF6), // Purple
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E293B),
          brightness: Brightness.dark,
          primary: const Color(0xFF8B5CF6),
          secondary: const Color(0xFF8B5CF6),
          surface: const Color(0xFF1E293B),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E293B),
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color(0xFF1E293B),
        ),
      ),
      home: _showSplash
          ? SplashScreen(
              onInitializationComplete: () {
                setState(() {
                  _showSplash = false;
                });
              },
            )
          : _isAuthenticated
          ? (_selectedRole == null
                ? RoleSelectionScreen(
                    userName: _userName,
                    isGuest: _isGuest,
                    onRoleSelected: (role) {
                      setState(() {
                        _selectedRole = role;
                      });
                    },
                  )
                : MainDashboard(
                    isDarkMode: _isDarkMode,
                    onThemeChanged: _toggleTheme,
                    products: _products,
                    selectedRole: _selectedRole!,
                    onAddProduct: _addProduct,
                    onLogout: () {
                      setState(() {
                        _isAuthenticated = false;
                        _selectedRole = null;
                      });
                    },
                    userName: _userName,
                    userEmail: _userEmail,
                    isGuest: _isGuest,
                    onProfileUpdated: (name, email) {
                      setState(() {
                        _userName = name;
                        _userEmail = email;
                      });
                    },
                  ))
          : LoginScreen(
              onLoginSuccess: (name, email) {
                setState(() {
                  _isAuthenticated = true;
                  _userName = name;
                  _userEmail = email;
                  _isGuest = false;
                });
              },
              onGuestLogin: () {
                setState(() {
                  _isAuthenticated = true;
                  _userName = 'Guest User';
                  _userEmail = 'guest@finance.app';
                  _isGuest = true;
                });
              },
            ),
    );
  }
}

class MainDashboard extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final List<Product> products;
  final String selectedRole;
  final ValueChanged<Product> onAddProduct;
  final VoidCallback onLogout;
  final String userName;
  final String userEmail;
  final bool isGuest;
  final Function(String, String) onProfileUpdated;

  const MainDashboard({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.products,
    required this.selectedRole,
    required this.onAddProduct,
    required this.onLogout,
    required this.userName,
    required this.userEmail,
    required this.isGuest,
    required this.onProfileUpdated,
  });

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _navigateToSimulation() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ScenarioSimulationScreen()),
    );
  }

  void _navigateToCompletedSale() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CompletedSaleProfitScreen(),
      ),
    );
  }

  void _navigateToTotalProfit() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TotalBusinessProfitScreen(),
      ),
    );
  }

  void _navigateToAiStockAdvisor() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AiStockAdvisorScreen()),
    );
  }

  void _navigateToAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddProductScreen(
          onSave: (product) {
            widget.onAddProduct(product);
          },
        ),
      ),
    );
  }

  Widget _buildRoleDashboard() {
    switch (widget.selectedRole) {
      case 'Admin':
        return const AdminDashboardScreen();
      case 'Client':
        return const ClientDashboardScreen();
      case 'Supplier':
        return const SupplierDashboardScreen();
      case 'Owner':
      default:
        return DashboardScreen(
          onSimulateTap: _navigateToSimulation,
          onCompletedSaleTap: _navigateToCompletedSale,
          onTotalProfitTap: _navigateToTotalProfit,
          onAiStockAdvisorTap: _navigateToAiStockAdvisor,
          products: widget.products,
          onAddProductTap: _navigateToAddProduct,
          onSeeAllTap: () => _onTabTapped(1),
          onAiInsightsTap: () => _onTabTapped(3),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      _buildRoleDashboard(),
      ProductsScreen(
        products: widget.products,
        onAddProductTap: _navigateToAddProduct,
      ),
      const AnalyticsScreen(),
      const AIAssistantScreen(),
      ProfileScreen(
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
        onLogout: widget.onLogout,
        userName: widget.userName,
        userEmail: widget.userEmail,
        isGuest: widget.isGuest,
        selectedRole: widget.selectedRole,
        onProfileUpdated: widget.onProfileUpdated,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_currentIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Products',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// REUSABLE WIDGETS
// -----------------------------------------------------------------------------

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: color.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GradientHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final double? height;
  final bool showBackButton;

  const GradientHeader({
    super.key,
    required this.title,
    this.trailing,
    this.height,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF4C1D95)], // Navy to dark purple
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showBackButton)
                Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 1. DASHBOARD SCREEN
// -----------------------------------------------------------------------------
class DashboardScreen extends StatelessWidget {
  final VoidCallback onSimulateTap;
  final VoidCallback onCompletedSaleTap;
  final VoidCallback onTotalProfitTap;
  final VoidCallback onAiStockAdvisorTap;
  final List<Product> products;
  final VoidCallback onAddProductTap;
  final VoidCallback onSeeAllTap;
  final VoidCallback onAiInsightsTap;

  const DashboardScreen({
    super.key,
    required this.onSimulateTap,
    required this.onCompletedSaleTap,
    required this.onTotalProfitTap,
    required this.onAiStockAdvisorTap,
    required this.products,
    required this.onAddProductTap,
    required this.onSeeAllTap,
    required this.onAiInsightsTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    double totalRevenue = products.fold(0, (sum, p) => sum + p.totalRevenue);
    double totalProfit = products.fold(0, (sum, p) => sum + p.totalNetProfit);
    double overallMargin = totalRevenue > 0
        ? (totalProfit / totalRevenue) * 100
        : 0;
    double totalAdSpend = products.fold(0, (sum, p) => sum + p.totalAdSpend);
    double totalRoas = totalAdSpend > 0 ? totalRevenue / totalAdSpend : 0;

    final topProducts = List<Product>.from(products)
      ..sort((a, b) => b.totalNetProfit.compareTo(a.totalNetProfit));
    final displayTopProducts = topProducts.take(3).toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GradientHeader(
            title: 'Dashboard',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.white,
                  ),
                  onPressed: onAddProductTap,
                ),
                StatefulBuilder(
                  builder: (context, setState) {
                    final unreadCount = globalOwnerNotifications.where((n) => !n['read']).length;
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const OwnerNotificationsScreen()),
                        ).then((_) => setState(() {}));
                      },
                      child: Stack(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.white.withOpacity(0.2),
                            child: const Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                            ),
                          ),
                          if (unreadCount > 0)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  unreadCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stat Cards Grid
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.2,
                  children: [
                    _buildStatCard(
                      context,
                      'Net Profit',
                      '\$${totalProfit.toStringAsFixed(0)}',
                      '+12%',
                      Colors.green,
                    ),
                    _buildStatCard(
                      context,
                      'Profit Margin',
                      '${overallMargin.toStringAsFixed(1)}%',
                      '+2.1%',
                      Colors.green,
                    ),
                    _buildStatCard(
                      context,
                      'Total ROAS',
                      '${totalRoas.toStringAsFixed(1)}x',
                      '-0.5%',
                      Colors.red,
                    ),
                    _buildStatCard(
                      context,
                      'Products',
                      '${products.length}',
                      '+1',
                      Colors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // AI Insights Banner
                InkWell(
                  onTap: onAiInsightsTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                Colors.purple.shade900.withOpacity(0.5),
                                Colors.blue.shade900.withOpacity(0.5),
                              ]
                            : [Colors.purple.shade50, Colors.blue.shade50],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? Colors.purple.shade800
                            : Colors.purple.shade100,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.auto_awesome,
                            color: Colors.purple.shade400,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AI Insights Available',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'We found 3 ways to improve your margin.',
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: Colors.purple.shade400,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Run Simulation Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: onSimulateTap,
                    icon: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Run Scenario Simulation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Completed Sale Profit Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: onCompletedSaleTap,
                    icon: const Icon(
                      Icons.calculate_outlined,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Completed Sale Profit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade600,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Total Business Profit Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: onTotalProfitTap,
                    icon: const Icon(
                      Icons.bar_chart_outlined,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Total Business Profit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // AI Stock Advisor Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: onAiStockAdvisorTap,
                    icon: const Icon(Icons.auto_awesome, color: Colors.white),
                    label: const Text(
                      'AI Stock Advisor',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo.shade600,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Supply Requests Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const OwnerSupplyRequestsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.inventory_2, color: Colors.white),
                    label: const Text(
                      'Supply Requests',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple.shade600,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Operational Costs Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OwnerOperationalCostsScreen(products: products),
                        ),
                      );
                    },
                    icon: const Icon(Icons.account_balance_wallet, color: Colors.white),
                    label: const Text(
                      'Operational Costs',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Cost Breakdown
                Text(
                  'Average Cost Breakdown',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildProgressRow(
                          context,
                          'Product Cost',
                          0.40,
                          Colors.blue,
                        ),
                        const SizedBox(height: 12),
                        _buildProgressRow(
                          context,
                          'Shipping',
                          0.15,
                          Colors.orange,
                        ),
                        const SizedBox(height: 12),
                        _buildProgressRow(
                          context,
                          'Advertising',
                          0.25,
                          Colors.purple,
                        ),
                        const SizedBox(height: 12),
                        _buildProgressRow(
                          context,
                          'Platform Fees',
                          0.20,
                          Colors.red,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Top Products
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Top Products',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    TextButton(
                      onPressed: onSeeAllTap,
                      child: const Text('See All'),
                    ),
                  ],
                ),
                ...displayTopProducts.map(
                  (p) => _buildTopProductItem(
                    context,
                    p.name,
                    '\$${p.price.toStringAsFixed(2)}',
                    '${p.salesCount} sales',
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    String change,
    Color changeColor,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: changeColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                change,
                style: TextStyle(
                  color: changeColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(
    BuildContext context,
    String label,
    double value,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Text(
              '${(value * 100).toInt()}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: value,
          backgroundColor: Theme.of(context).dividerColor.withOpacity(0.1),
          color: color,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildTopProductItem(
    BuildContext context,
    String name,
    String price,
    String sales,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.inventory_2, color: Colors.blue.shade400),
        ),
        title: Text(
          name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          sales,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        trailing: Text(
          price,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class RoleSelectionScreen extends StatelessWidget {
  final String userName;
  final bool isGuest;
  final ValueChanged<String> onRoleSelected;

  const RoleSelectionScreen({
    super.key,
    required this.userName,
    required this.isGuest,
    required this.onRoleSelected,
  });

  Widget _buildRoleCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color1,
    Color color2,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shadowColor: color1.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => onRoleSelected(title),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [color1.withOpacity(0.1), color2.withOpacity(0.05)],
            ),
            border: Border.all(color: color1.withOpacity(0.2)),
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color1, color2]),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const GradientHeader(title: 'Select Role', showBackButton: false),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, $userName!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please select your role to continue to your customized dashboard.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildRoleCard(
                      context,
                      'Owner',
                      'Full access to analytics, AI insights, and products.',
                      Icons.admin_panel_settings,
                      Colors.purple,
                      Colors.deepPurple,
                    ),
                    _buildRoleCard(
                      context,
                      'Admin',
                      'Manage users, products, orders, and offers.',
                      Icons.manage_accounts,
                      Colors.blue,
                      Colors.indigo,
                    ),
                    _buildRoleCard(
                      context,
                      'Client',
                      'Browse products, send offers, and track orders.',
                      Icons.person,
                      Colors.teal,
                      Colors.green,
                    ),
                    _buildRoleCard(
                      context,
                      'Supplier',
                      'Manage stock capacity and supply proposals.',
                      Icons.local_shipping,
                      Colors.orange,
                      Colors.deepOrange,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const GradientHeader(title: 'Admin Panel', showBackButton: false),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DashboardCard(
                        title: 'Users',
                        value: '1,245',
                        icon: Icons.group,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DashboardCard(
                        title: 'Products',
                        value: '342',
                        icon: Icons.inventory_2,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DashboardCard(
                        title: 'Pending Offers',
                        value: '18',
                        icon: Icons.local_offer,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DashboardCard(
                        title: 'Orders',
                        value: '89',
                        icon: Icons.shopping_cart,
                        color: Colors.teal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ClientDashboardScreen extends StatefulWidget {
  const ClientDashboardScreen({super.key});

  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const GradientHeader(title: 'Client Panel', showBackButton: false),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DashboardCard(
                        title: 'Product Catalog',
                        value: 'Browse',
                        icon: Icons.list_alt,
                        color: Colors.teal,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const ClientProductCatalogScreen(),
                            ),
                          );
                          setState(() {});
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DashboardCard(
                        title: 'My Offers',
                        value: '${globalClientOffers.length} Active',
                        icon: Icons.local_offer,
                        color: Colors.blue,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyOffersScreen(),
                            ),
                          );
                          setState(() {});
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DashboardCard(
                        title: 'Chat with Owner',
                        value: 'Online',
                        icon: Icons.chat,
                        color: Colors.purple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ClientChatScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DashboardCard(
                        title: 'Prediction Demo',
                        value: 'Try',
                        icon: Icons.insights,
                        color: Colors.orange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PredictionDemoScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SupplierDashboardScreen extends StatelessWidget {
  const SupplierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const GradientHeader(title: 'Supplier Panel', showBackButton: false),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DashboardCard(
                        title: 'Supplied Products',
                        value: '14',
                        icon: Icons.inventory,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DashboardCard(
                        title: 'Stock Capacity',
                        value: '85%',
                        icon: Icons.warehouse,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DashboardCard(
                        title: 'Production Cap',
                        value: '1.2k/mo',
                        icon: Icons.precision_manufacturing,
                        color: Colors.teal,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DashboardCard(
                        title: 'Supply Proposals',
                        value: '2 Pending',
                        icon: Icons.handshake,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Open Requests Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SupplierOpenRequestsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.assignment, color: Colors.white),
                    label: const Text(
                      'Open Requests',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 2. PRODUCTS SCREEN
// -----------------------------------------------------------------------------
class ProductsScreen extends StatefulWidget {
  final List<Product> products;
  final VoidCallback onAddProductTap;

  const ProductsScreen({
    super.key,
    required this.products,
    required this.onAddProductTap,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _searchQuery = '';

  void _showFilterSortModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sort & Filter',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.sort),
                  title: const Text('Sort by Highest Profit'),
                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                  leading: const Icon(Icons.sort),
                  title: const Text('Sort by Highest Margin'),
                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                  leading: const Icon(Icons.filter_alt_outlined),
                  title: const Text('Show Only Profitable'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToDetail(Product p) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Placeholder()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final filteredProducts = widget.products
        .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Column(
      children: [
        GradientHeader(
          title: 'Products',
          trailing: IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: widget.onAddProductTap,
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          hintStyle: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withOpacity(0.5),
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withOpacity(0.5),
                          ),
                          filled: true,
                          fillColor: Theme.of(context).cardColor,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.filter_list,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        onPressed: _showFilterSortModal,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final p = filteredProducts[index];
                    return _buildProductCard(
                      context,
                      p,
                      p.name,
                      '\$${p.price.toStringAsFixed(2)}',
                      p.salesCount.toString(),
                      '\$${p.totalNetProfit.toStringAsFixed(0)}',
                      '${p.profitMargin.toStringAsFixed(1)}%',
                      p.status,
                      p.getStatusColor(isDark),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    Product p,
    String name,
    String price,
    String sales,
    String netProfit,
    String margin,
    String status,
    Color statusColor,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _navigateToDetail(p),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildProductStat(context, 'Price', price),
                  _buildProductStat(context, 'Sales', sales),
                  _buildProductStat(context, 'Margin', margin),
                  _buildProductStat(
                    context,
                    'Net Profit',
                    netProfit,
                    isHighlight: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductStat(
    BuildContext context,
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: isHighlight
                ? Theme.of(context).colorScheme.secondary
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// ADD PRODUCT SCREEN
// -----------------------------------------------------------------------------
class AddProductScreen extends StatefulWidget {
  final ValueChanged<Product> onSave;

  const AddProductScreen({super.key, required this.onSave});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _costController = TextEditingController();
  final _commController = TextEditingController();
  final _shipController = TextEditingController();
  final _adController = TextEditingController();
  final _retController = TextEditingController();
  final _salesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _priceController.addListener(_updateCalculations);
    _costController.addListener(_updateCalculations);
    _commController.addListener(_updateCalculations);
    _shipController.addListener(_updateCalculations);
    _adController.addListener(_updateCalculations);
    _retController.addListener(_updateCalculations);
    _salesController.addListener(_updateCalculations);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _costController.dispose();
    _commController.dispose();
    _shipController.dispose();
    _adController.dispose();
    _retController.dispose();
    _salesController.dispose();
    super.dispose();
  }

  void _updateCalculations() {
    setState(() {});
  }

  void _saveProduct() {
    if (_formKey.currentState!.validate()) {
      final p = Product(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        price: double.parse(_priceController.text),
        cost: double.parse(_costController.text),
        commissionRate: double.parse(_commController.text),
        shippingCost: double.parse(_shipController.text),
        advertisingCost: double.parse(_adController.text),
        returnRate: double.parse(_retController.text),
        salesCount: int.parse(_salesController.text),
      );
      widget.onSave(p);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context);
    }
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isNumber = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
          filled: true,
          fillColor: Theme.of(context).cardColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).dividerColor.withOpacity(0.2),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Required';
          }
          if (isNumber && double.tryParse(value) == null) {
            return 'Invalid number';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double price = double.tryParse(_priceController.text) ?? 0.0;
    double cost = double.tryParse(_costController.text) ?? 0.0;
    double comm = double.tryParse(_commController.text) ?? 0.0;
    double ship = double.tryParse(_shipController.text) ?? 0.0;
    double ad = double.tryParse(_adController.text) ?? 0.0;
    double ret = double.tryParse(_retController.text) ?? 0.0;

    double commFee = price * (comm / 100);
    double adCost = price * (ad / 100);
    double retCost = price * (ret / 100);

    double netProfit = price - cost - commFee - ship - adCost - retCost;
    double margin = price > 0 ? (netProfit / price) * 100 : 0.0;
    double roas = adCost > 0 ? price / adCost : 0.0;

    double divisor = 1 - (comm / 100) - (ad / 100) - (ret / 100);
    double breakEven = divisor > 0 ? (cost + ship) / divisor : 0.0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const GradientHeader(title: 'Add Product', showBackButton: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField(
                        'Product Name',
                        _nameController,
                        isNumber: false,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Selling Price (\$)',
                              _priceController,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              'Product Cost (\$)',
                              _costController,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Commission (%)',
                              _commController,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              'Shipping (\$)',
                              _shipController,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Advertising (%)',
                              _adController,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              'Return Rate (%)',
                              _retController,
                            ),
                          ),
                        ],
                      ),
                      _buildTextField(
                        'Estimated Sales Count',
                        _salesController,
                      ),

                      const SizedBox(height: 16),
                      Text(
                        'Live Calculations',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).dividerColor.withOpacity(0.2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildCalcRow(
                              'Net Profit per Unit',
                              '\$${netProfit.toStringAsFixed(2)}',
                              isHighlight: netProfit > 0,
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Divider(),
                            ),
                            _buildCalcRow(
                              'Profit Margin',
                              '${margin.toStringAsFixed(1)}%',
                            ),
                            const SizedBox(height: 8),
                            _buildCalcRow(
                              'ROAS',
                              '${roas.toStringAsFixed(2)}x',
                            ),
                            const SizedBox(height: 8),
                            _buildCalcRow(
                              'Break-even Price',
                              '\$${breakEven.toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _saveProduct,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Save Product',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalcRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isHighlight
                ? Theme.of(context).colorScheme.secondary
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// 3. ANALYTICS SCREEN
// -----------------------------------------------------------------------------
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const GradientHeader(title: 'Analytics'),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tabs
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _selectedTab = 0),
                      child: _buildTab(context, 'Overview', _selectedTab == 0),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(() => _selectedTab = 1),
                      child: _buildTab(context, 'Products', _selectedTab == 1),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(() => _selectedTab = 2),
                      child: _buildTab(context, 'Metrics', _selectedTab == 2),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                if (_selectedTab == 0) ...[
                  // Revenue Trend Chart (Fake)
                  Text(
                    'Revenue & Profit Trend',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildLegendItem(context, 'Revenue', Colors.blue),
                              const SizedBox(width: 24),
                              _buildLegendItem(
                                context,
                                'Profit',
                                Colors.purple,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 180,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _buildTrendBar(80, 40),
                                _buildTrendBar(100, 50),
                                _buildTrendBar(120, 70),
                                _buildTrendBar(90, 45),
                                _buildTrendBar(140, 85),
                                _buildTrendBar(160, 100),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildMonthText(context, 'Jan'),
                              _buildMonthText(context, 'Feb'),
                              _buildMonthText(context, 'Mar'),
                              _buildMonthText(context, 'Apr'),
                              _buildMonthText(context, 'May'),
                              _buildMonthText(context, 'Jun'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Monthly Sales Volume (Fake)
                  Text(
                    'Monthly Sales Volume',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        height: 150,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildSingleBar(60, Colors.indigo),
                            _buildSingleBar(80, Colors.indigo),
                            _buildSingleBar(110, Colors.indigo),
                            _buildSingleBar(90, Colors.indigo),
                            _buildSingleBar(130, Colors.indigo),
                            _buildSingleBar(150, Colors.indigo),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sales by Category (Fake Pie Chart replacement)
                  Text(
                    'Sales by Category',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Container(
                                  height: 24,
                                  color: Colors.blue,
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Container(
                                  height: 24,
                                  color: Colors.purple,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Container(
                                  height: 24,
                                  color: Colors.orange,
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Container(
                                  height: 24,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _buildCategoryRow(
                            context,
                            'Electronics',
                            '40%',
                            Colors.blue,
                          ),
                          _buildCategoryRow(
                            context,
                            'Accessories',
                            '30%',
                            Colors.purple,
                          ),
                          _buildCategoryRow(
                            context,
                            'Home & Office',
                            '20%',
                            Colors.orange,
                          ),
                          _buildCategoryRow(
                            context,
                            'Other',
                            '10%',
                            Colors.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ] else if (_selectedTab == 1) ...[
                  const SizedBox(height: 60),
                  Center(
                    child: Text(
                      'Product Analytics coming soon...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 60),
                  Center(
                    child: Text(
                      'Detailed Metrics coming soon...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthText(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
      ),
    );
  }

  Widget _buildTab(BuildContext context, String title, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: isSelected
            ? null
            : Border.all(
                color: Theme.of(context).dividerColor.withOpacity(0.2),
              ),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: isSelected
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildTrendBar(double h1, double h2) {
    return Row(
      children: [
        Container(width: 10, height: h1, color: Colors.blue.shade300),
        Container(width: 10, height: h2, color: Colors.purple.shade400),
      ],
    );
  }

  Widget _buildSingleBar(double height, Color color) {
    return Container(
      width: 24,
      height: height,
      decoration: BoxDecoration(
        color: color.withOpacity(0.8),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
  }

  Widget _buildCategoryRow(
    BuildContext context,
    String title,
    String percent,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          Text(
            percent,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 4. AI ASSISTANT SCREEN
// -----------------------------------------------------------------------------
class ChatMessageData {
  final String text;
  final bool isUser;
  final Widget? customContent;

  ChatMessageData({
    required this.text,
    required this.isUser,
    this.customContent,
  });
}

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late List<ChatMessageData> _messages;

  @override
  void initState() {
    super.initState();
    _messages = [
      ChatMessageData(
        text:
            'Hello! I analyzed your recent sales data. Would you like to see how to improve your overall profit margin by 3.5% this month?',
        isUser: false,
      ),
    ];
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessageData(text: text, isUser: true));
      _controller.clear();
    });

    _scrollToBottom();

    // Dummy AI response
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _messages.add(
            ChatMessageData(
              text:
                  'Based on your data, reducing the advertising spend on underperforming products and negotiating shipping rates can yield a significant increase.',
              isUser: false,
            ),
          );
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        GradientHeader(
          title: 'AI Assistant',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.bolt, color: Colors.amber, size: 16),
                SizedBox(width: 4),
                Text(
                  'Pro',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(20),
            itemCount:
                _messages.length +
                2, // +1 for date header, +1 for suggestions if at end
            itemBuilder: (context, index) {
              if (index == 0) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(
                      'Today, 10:42 AM',
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }

              if (index == _messages.length + 1) {
                if (_messages.length == 1) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildSuggestionChip(context, 'Yes, show me how'),
                        _buildSuggestionChip(
                          context,
                          'Analyze advertising efficiency',
                        ),
                        _buildSuggestionChip(
                          context,
                          'Which products to focus on?',
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox(height: 20);
              }

              final msg = _messages[index - 1];
              return _buildMessageBubble(context, msg, isDark);
            },
          ),
        ),
        // Chat Input Bar
        Container(
          padding: const EdgeInsets.all(
            16,
          ).copyWith(bottom: MediaQuery.of(context).padding.bottom + 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: _sendMessage,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Ask AI Assistant...',
                    hintStyle: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.5),
                    ),
                    filled: true,
                    fillColor: isDark
                        ? const Color(0xFF1E293B)
                        : Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 24,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: IconButton(
                  icon: Icon(
                    Icons.send,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 20,
                  ),
                  onPressed: () => _sendMessage(_controller.text),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(
    BuildContext context,
    ChatMessageData msg,
    bool isDark,
  ) {
    if (msg.isUser) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(
                    16,
                  ).copyWith(topRight: const Radius.circular(4)),
                ),
                child: Text(
                  msg.text,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: isDark
                  ? Colors.purple.shade900
                  : Colors.purple.shade100,
              child: Icon(
                Icons.auto_awesome,
                color: isDark ? Colors.purple.shade200 : Colors.purple.shade700,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(
                    16,
                  ).copyWith(topLeft: const Radius.circular(4)),
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withOpacity(0.1),
                  ),
                ),
                child: Text(
                  msg.text,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildSuggestionChip(BuildContext context, String text) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => _sendMessage(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.purple.shade400 : Colors.purple.shade200,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isDark ? Colors.purple.shade300 : Colors.purple.shade700,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 5. PROFILE SCREEN
// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// 5. PROFILE SCREEN
// -----------------------------------------------------------------------------
class ProfileScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLogout;
  final String userName;
  final String userEmail;
  final bool isGuest;
  final String selectedRole;
  final Function(String, String) onProfileUpdated;

  const ProfileScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.onLogout,
    required this.userName,
    required this.userEmail,
    required this.isGuest,
    required this.selectedRole,
    required this.onProfileUpdated,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Local state for preferences
  bool _prodUpdates = true;
  bool _weeklyReports = false;
  bool _promoEmails = true;

  bool _pushNotifs = true;
  bool _emailNotifs = true;
  bool _profitAlerts = true;
  bool _aiInsights = false;

  String _selectedLang = 'English';
  String _selectedCurrency = 'USD';

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.secondary,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context,
    IconData icon,
    String title, {
    Widget? trailing,
    VoidCallback? onTap,
    String? subtitle,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withOpacity(0.05),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.secondary,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.6),
                ),
              )
            : null,
        trailing:
            trailing ??
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
        onTap: onTap,
      ),
    );
  }

  void _showPersonalInfoDialog() {
    final nameCtrl = TextEditingController(text: widget.userName);
    final emailCtrl = TextEditingController(text: widget.userEmail);
    final roleCtrl = TextEditingController(
      text: widget.isGuest ? 'Guest' : widget.selectedRole,
    );
    final planCtrl = TextEditingController(
      text: widget.isGuest ? 'Free' : 'Pro Plan',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Personal Information',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: roleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: planCtrl,
                decoration: const InputDecoration(
                  labelText: 'Membership Plan',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.star_outline),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    widget.onProfileUpdated(nameCtrl.text, emailCtrl.text);
                    Navigator.pop(context);
                  },
                  child: const Text('Save Changes'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showEmailPrefsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Email Preferences'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('Product Updates'),
                    value: _prodUpdates,
                    onChanged: (val) {
                      setDialogState(() => _prodUpdates = val);
                      setState(() => _prodUpdates = val);
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Weekly Reports'),
                    value: _weeklyReports,
                    onChanged: (val) {
                      setDialogState(() => _weeklyReports = val);
                      setState(() => _weeklyReports = val);
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Promotional Emails'),
                    value: _promoEmails,
                    onChanged: (val) {
                      setDialogState(() => _promoEmails = val);
                      setState(() => _promoEmails = val);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSecurityDialog() {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            String errorMsg = '';
            return AlertDialog(
              title: const Text('Change Password'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: currentCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Current Password',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: newCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'New Password',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: confirmCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirm Password',
                      ),
                    ),
                    if (errorMsg.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          errorMsg,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (currentCtrl.text.isEmpty || newCtrl.text.isEmpty) {
                      setDialogState(
                        () => errorMsg = 'Fields cannot be empty.',
                      );
                      return;
                    }
                    if (newCtrl.text != confirmCtrl.text) {
                      setDialogState(
                        () => errorMsg = 'Passwords do not match.',
                      );
                      return;
                    }
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Password changed successfully'),
                      ),
                    );
                  },
                  child: const Text('Change'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildModernSwitch(
    String title,
    bool value,
    IconData icon,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.1),
        ),
      ),
      child: SwitchListTile(
        title: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        value: value,
        onChanged: onChanged,
        activeColor: Theme.of(context).colorScheme.secondary,
      ),
    );
  }

  void _showNotificationsDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  _buildModernSwitch(
                    'Push Notifications',
                    _pushNotifs,
                    Icons.notifications_active_outlined,
                    (val) {
                      setSheetState(() => _pushNotifs = val);
                      setState(() => _pushNotifs = val);
                    },
                  ),
                  _buildModernSwitch(
                    'Email Notifications',
                    _emailNotifs,
                    Icons.email_outlined,
                    (val) {
                      setSheetState(() => _emailNotifs = val);
                      setState(() => _emailNotifs = val);
                    },
                  ),
                  _buildModernSwitch(
                    'Profit Alerts',
                    _profitAlerts,
                    Icons.trending_up_outlined,
                    (val) {
                      setSheetState(() => _profitAlerts = val);
                      setState(() => _profitAlerts = val);
                    },
                  ),
                  _buildModernSwitch(
                    'AI Insight Alerts',
                    _aiInsights,
                    Icons.auto_awesome_outlined,
                    (val) {
                      setSheetState(() => _aiInsights = val);
                      setState(() => _aiInsights = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Save & Done'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLanguageRegionDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Language & Region',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Language',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    isExpanded: true,
                    value: _selectedLang,
                    items: ['English', 'Turkish']
                        .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setSheetState(() => _selectedLang = val);
                        setState(() => _selectedLang = val);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Currency',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    isExpanded: true,
                    value: _selectedCurrency,
                    items: ['USD', 'EUR', 'TRY']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setSheetState(() => _selectedCurrency = val);
                        setState(() => _selectedCurrency = val);
                      }
                    },
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFaqItem(String q, String a) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(a, style: const TextStyle(color: Colors.grey, height: 1.4)),
        ],
      ),
    );
  }

  void _showHelpCenter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Help Center & FAQ',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  controller: controller,
                  children: [
                    _buildFaqItem(
                      'How do I add a new product?',
                      'Navigate to the Dashboard and tap the "+" icon in the top right corner. Fill in the product details and cost metrics to instantly calculate margins.',
                    ),
                    _buildFaqItem(
                      'What does ROAS stand for?',
                      'Return On Ad Spend. It measures the revenue generated for every dollar spent on advertising. A ROAS of 3.0 means you earn \$3 for every \$1 spent.',
                    ),
                    _buildFaqItem(
                      'How is Net Profit calculated?',
                      'Net Profit = Total Revenue - (Product Cost + Shipping + Ad Spend + Commission Fees + Return Costs). Our app calculates this automatically.',
                    ),
                    _buildFaqItem(
                      'Can I change my default currency?',
                      'Yes, go to Profile > Language & Region, and select your preferred currency (USD, EUR, TRY).',
                    ),
                    _buildFaqItem(
                      'How do AI Insights work?',
                      'Our AI analyzes your profit margins, ad spend, and sales volume to provide actionable recommendations to improve your business efficiency.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTermsPrivacy() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Terms & Privacy',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  controller: controller,
                  children: const [
                    Text(
                      '1. Terms of Service',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'By using Finance Analysis, you agree to these terms. Our app is designed to help you analyze business metrics and predict profitability. You are responsible for the accuracy of the data entered.',
                      style: TextStyle(height: 1.5),
                    ),
                    SizedBox(height: 24),
                    Text(
                      '2. Privacy Policy',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'We value your privacy. All your business data, product metrics, and personal information are stored locally on your device. We do not transmit or sell your data to any third-party services.',
                      style: TextStyle(height: 1.5),
                    ),
                    SizedBox(height: 24),
                    Text(
                      '3. Data Security',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Since your data remains strictly on your device, its security is tied to your device\'s security. We recommend using a passcode or biometric lock on your mobile device to protect your business information.',
                      style: TextStyle(height: 1.5),
                    ),
                    SizedBox(height: 24),
                    Text(
                      '4. App Usage',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'This app provides financial estimates and AI-generated suggestions. These are for informational purposes only and do not constitute professional financial advice. Always verify calculations before making major business decisions.',
                      style: TextStyle(height: 1.5),
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('I Understand'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const GradientHeader(title: 'Profile'),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Avatar & Info
                Center(
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.blue,
                        child: Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.userName,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.userEmail,
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Plan Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.purple.shade600, Colors.indigo.shade600],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isGuest ? 'Guest / Free' : 'Pro Plan',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.isGuest
                                ? 'Create account to upgrade'
                                : 'Member since 2023',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      if (!widget.isGuest)
                        ElevatedButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Premium Plan'),
                                content: const Text(
                                  'Unlock all features for \$9.99/month.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Upgrade'),
                                  ),
                                ],
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.purple.shade700,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text('Upgrade'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Settings List
                _buildSectionHeader(context, 'Account'),
                _buildSettingsTile(
                  context,
                  Icons.person_outline,
                  'Personal Information',
                  onTap: _showPersonalInfoDialog,
                ),
                _buildSettingsTile(
                  context,
                  Icons.email_outlined,
                  'Email Preferences',
                  onTap: _showEmailPrefsDialog,
                ),
                _buildSettingsTile(
                  context,
                  Icons.security_outlined,
                  'Security',
                  onTap: _showSecurityDialog,
                ),

                const SizedBox(height: 24),
                _buildSectionHeader(context, 'App Settings'),
                _buildSettingsTile(
                  context,
                  Icons.notifications_outlined,
                  'Notifications',
                  onTap: _showNotificationsDialog,
                ),
                _buildSettingsTile(
                  context,
                  Icons.dark_mode_outlined,
                  'Dark Mode',
                  trailing: Switch(
                    value: widget.isDarkMode,
                    onChanged: widget.onThemeChanged,
                    activeColor: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                _buildSettingsTile(
                  context,
                  Icons.language_outlined,
                  'Language & Region',
                  subtitle: '$_selectedLang, $_selectedCurrency',
                  onTap: _showLanguageRegionDialog,
                ),

                const SizedBox(height: 24),
                _buildSectionHeader(context, 'Support'),
                _buildSettingsTile(
                  context,
                  Icons.help_outline,
                  'Help Center',
                  onTap: _showHelpCenter,
                ),
                _buildSettingsTile(
                  context,
                  Icons.privacy_tip_outlined,
                  'Terms & Privacy',
                  onTap: _showTermsPrivacy,
                ),

                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Sign Out'),
                          content: const Text(
                            'Are you sure you want to sign out?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                widget.onLogout();
                              },
                              child: const Text(
                                'Sign Out',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Sign Out',
                      style: TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// AUTHENTICATION & SPLASH SCREENS
// -----------------------------------------------------------------------------

class SplashScreen extends StatefulWidget {
  final VoidCallback onInitializationComplete;

  const SplashScreen({super.key, required this.onInitializationComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        widget.onInitializationComplete();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.show_chart,
                          size: 80,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Finance Analysis',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Insights for Growth',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 16,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final Function(String, String) onLoginSuccess;
  final VoidCallback onGuestLogin;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onGuestLogin,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _rememberMe = false;
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                : [const Color(0xFF1E293B), const Color(0xFF4C1D95)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 40),
                      const Icon(
                        Icons.account_balance_wallet,
                        size: 80,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Welcome Back',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in to continue to Finance Analysis',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 48),
                      Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            children: [
                              TextField(
                                controller: _emailCtrl,
                                decoration: InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: const Icon(Icons.email_outlined),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _passwordCtrl,
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        onChanged: (value) {
                                          setState(() {
                                            _rememberMe = value ?? false;
                                          });
                                        },
                                      ),
                                      const Text('Remember me'),
                                    ],
                                  ),
                                  TextButton(
                                    onPressed: () {},
                                    child: const Text('Forgot Password?'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Container(
                                width: double.infinity,
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF4C1D95),
                                      Color(0xFF8B5CF6),
                                    ],
                                  ),
                                ),
                                child: ElevatedButton(
                                  onPressed: () {
                                    String email = _emailCtrl.text;
                                    String password = _passwordCtrl.text;
                                    
                                    try {
                                      final account = globalAccounts.firstWhere(
                                        (acc) => acc['email'] == email && acc['password'] == password,
                                      );
                                      widget.onLoginSuccess(account['name']!, account['email']!);
                                    } catch (e) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Invalid email or password'), backgroundColor: Colors.red),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Demo Account: demo@finance.com / 123456',
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Don\'t have an account?',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RegisterScreen(
                                    onRegisterSuccess: (name, email) {
                                      Navigator.pop(context);
                                    },
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Register',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  final Function(String, String) onRegisterSuccess;

  const RegisterScreen({super.key, required this.onRegisterSuccess});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                : [const Color(0xFF1E293B), const Color(0xFF4C1D95)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Create Account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Join Finance Analysis today',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 40),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _nameCtrl,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _emailCtrl,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _confirmPasswordCtrl,
                          obscureText: _obscureConfirmPassword,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF4C1D95), Color(0xFF8B5CF6)],
                            ),
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              String name = _nameCtrl.text.trim();
                              String email = _emailCtrl.text.trim();
                              String password = _passwordCtrl.text;
                              String confirm = _confirmPasswordCtrl.text;
                              
                              if (name.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name cannot be empty'), backgroundColor: Colors.red));
                                return;
                              }
                              if (!email.contains('@')) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email must contain @'), backgroundColor: Colors.red));
                                return;
                              }
                              if (password.length < 6) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password must be at least 6 characters'), backgroundColor: Colors.red));
                                return;
                              }
                              if (password != confirm) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match'), backgroundColor: Colors.red));
                                return;
                              }
                              
                              globalAccounts.add({
                                'name': name,
                                'email': email,
                                'password': password,
                              });
                              
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created successfully'), backgroundColor: Colors.green));
                              widget.onRegisterSuccess(name, email);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Create Account',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Global memory for accounts
List<Map<String, String>> globalAccounts = [
  {'name': 'Demo User', 'email': 'demo@finance.com', 'password': '123456'}
];

// Global memory for offers
List<Map<String, dynamic>> globalClientOffers = [];

// Global memory for supply requests and proposals
List<Map<String, dynamic>> globalSupplyRequests = [];
List<Map<String, dynamic>> globalSupplierProposals = [];
List<Map<String, dynamic>> globalOwnerNotifications = [];
List<Map<String, dynamic>> globalOperationalCosts = [];

// Global dummy products for client
final List<Map<String, dynamic>> dummyClientProducts = [
  {
    'name': 'Wireless Earbuds Pro',
    'price': 89.99,
    'stock': 120,
    'category': 'Electronics',
    'supplier': 'TechCorp',
  },
  {
    'name': 'Smart Watch Series 5',
    'price': 199.00,
    'stock': 45,
    'category': 'Electronics',
    'supplier': 'WearablesInc',
  },
  {
    'name': 'Laptop Stand Aluminum',
    'price': 34.50,
    'stock': 300,
    'category': 'Accessories',
    'supplier': 'OfficeGear',
  },
];

// 1. ClientProductCatalogScreen
class ClientProductCatalogScreen extends StatefulWidget {
  const ClientProductCatalogScreen({super.key});
  @override
  State<ClientProductCatalogScreen> createState() =>
      _ClientProductCatalogScreenState();
}

class _ClientProductCatalogScreenState
    extends State<ClientProductCatalogScreen> {
  void _showOfferSheet(Map<String, dynamic> product) {
    final qtyCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final msgCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Make Offer for ${product['name']}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: qtyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(
                  labelText: 'Offered Unit Price',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: msgCtrl,
                decoration: const InputDecoration(
                  labelText: 'Message to Owner',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (qtyCtrl.text.isEmpty ||
                        priceCtrl.text.isEmpty ||
                        msgCtrl.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please fill all fields')),
                      );
                      return;
                    }
                    globalClientOffers.add({
                      'productName': product['name'],
                      'quantity': qtyCtrl.text,
                      'offeredPrice': priceCtrl.text,
                      'message': msgCtrl.text,
                      'status': 'Pending',
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Offer sent to owner.')),
                    );
                  },
                  child: const Text('Submit Offer'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Catalog')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: dummyClientProducts.length,
        itemBuilder: (context, index) {
          final p = dummyClientProducts[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p['name'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Price: \$${p['price']} | Stock: ${p['stock']}'),
                  Text(
                    'Category: ${p['category']} | Supplier: ${p['supplier']}',
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () => _showOfferSheet(p),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Make Offer'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// 2. MyOffersScreen
class MyOffersScreen extends StatelessWidget {
  const MyOffersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Offers')),
      body: globalClientOffers.isEmpty
          ? const Center(child: Text('No offers submitted yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: globalClientOffers.length,
              itemBuilder: (context, index) {
                final o = globalClientOffers[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      o['productName'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Qty: ${o['quantity']} | Price: \$${o['offeredPrice']}\nMsg: ${o['message']}',
                    ),
                    trailing: Chip(
                      label: Text(o['status']),
                      backgroundColor: Colors.orange.withOpacity(0.2),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}

// 3. ClientChatScreen
class ClientChatScreen extends StatefulWidget {
  const ClientChatScreen({super.key});
  @override
  State<ClientChatScreen> createState() => _ClientChatScreenState();
}

class _ClientChatScreenState extends State<ClientChatScreen> {
  final List<Map<String, dynamic>> _messages = [
    {
      'text': 'Hello! Welcome to our store. How can I assist you today?',
      'isMe': false,
      'time':
          '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
    },
  ];
  final _ctrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _messages.add({'text': text, 'isMe': true, 'time': timeStr});
      _isTyping = true;
    });
    _ctrl.clear();
    _scrollToBottom();

    // Determine smart reply
    String replyText =
        "Thank you for your message. Our team will respond shortly.";
    final lowerText = text.toLowerCase();
    if (lowerText.contains('reduce') ||
        lowerText.contains('price') ||
        lowerText.contains('discount')) {
      replyText = "We can offer a discount for bulk purchases.";
    } else if (lowerText.contains('stock') || lowerText.contains('available')) {
      replyText = "Current stock is available and ready for shipment.";
    } else if (lowerText.contains('delivery') || lowerText.contains('time')) {
      replyText = "Estimated delivery is 3-5 business days.";
    }

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add({
            'text': replyText,
            'isMe': false,
            'time':
                '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
          });
        });
        _scrollToBottom();
      }
    });
  }

  Widget _buildQuickAction(String label, String message) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          ),
        ),
        onPressed: () {
          _send(message);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Gradient Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: const Icon(Icons.store, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Business Chat',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Online • Client ↔ Owner',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Messages List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final m = _messages[index];
                  final isMe = m['isMe'] as bool;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      mainAxisAlignment: isMe
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!isMe) ...[
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.indigo.shade100,
                            child: Icon(
                              Icons.store,
                              size: 18,
                              color: Colors.indigo.shade800,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? Theme.of(context).colorScheme.primary
                                  : (isDark
                                        ? Colors.grey.shade800
                                        : Colors.grey.shade200),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isMe ? 16 : 0),
                                bottomRight: Radius.circular(isMe ? 0 : 16),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: isMe
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m['text'],
                                  style: TextStyle(
                                    color: isMe
                                        ? Colors.white
                                        : (isDark
                                              ? Colors.white
                                              : Colors.black87),
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  m['time'],
                                  style: TextStyle(
                                    color: isMe ? Colors.white70 : Colors.grey,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 8),
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.2),
                            child: Icon(
                              Icons.person,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),

            // Typing Indicator
            if (_isTyping)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 32),
                    Text(
                      'Owner is typing...',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

            // Quick Actions
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildQuickAction(
                    'Ask for discount',
                    'Can you reduce the price?',
                  ),
                  _buildQuickAction('Ask stock status', 'Do you have stock?'),
                  _buildQuickAction(
                    'Ask delivery time',
                    'What is delivery time?',
                  ),
                  _buildQuickAction(
                    'Request invoice',
                    'Can I get an invoice for my order?',
                  ),
                ],
              ),
            ),

            // Input Area
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.black : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, -4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.grey.shade900
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: TextField(
                          controller: _ctrl,
                          decoration: const InputDecoration(
                            hintText: 'Type a message...',
                            border: InputBorder.none,
                            hintStyle: TextStyle(fontSize: 14),
                          ),
                          onSubmitted: _send,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => _send(_ctrl.text),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.send,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 4. PredictionDemoScreen
class PredictionDemoScreen extends StatefulWidget {
  const PredictionDemoScreen({super.key});
  @override
  State<PredictionDemoScreen> createState() => _PredictionDemoScreenState();
}

class _PredictionDemoScreenState extends State<PredictionDemoScreen> {
  final _sellPriceCtrl = TextEditingController(text: '100');
  final _costCtrl = TextEditingController(text: '40');
  final _adCostCtrl = TextEditingController(text: '10');
  final _commCtrl = TextEditingController(text: '15');
  final _salesCtrl = TextEditingController(text: '500');

  double _revenue = 0;
  double _profit = 0;
  double _margin = 0;

  @override
  void initState() {
    super.initState();
    _calc();
  }

  void _calc() {
    final sp = double.tryParse(_sellPriceCtrl.text) ?? 0;
    final c = double.tryParse(_costCtrl.text) ?? 0;
    final ac = double.tryParse(_adCostCtrl.text) ?? 0;
    final comm = double.tryParse(_commCtrl.text) ?? 0;
    final sales = double.tryParse(_salesCtrl.text) ?? 0;

    final commissionAmount = sp * (comm / 100);
    final profitPerUnit = sp - c - ac - commissionAmount;

    setState(() {
      _revenue = sp * sales;
      _profit = profitPerUnit * sales;
      _margin = sp > 0 ? (profitPerUnit / sp) * 100 : 0;
    });
  }

  Widget _input(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: TextInputType.number,
        onChanged: (_) => _calc(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profit Prediction')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _input('Selling Price (\$)', _sellPriceCtrl),
            _input('Product Cost (\$)', _costCtrl),
            _input('Ad Cost per Unit (\$)', _adCostCtrl),
            _input('Commission Rate (%)', _commCtrl),
            _input('Expected Sales Count', _salesCtrl),
            const SizedBox(height: 24),
            Card(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.purple.shade900
                  : Colors.purple,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Expected Revenue: \$${_revenue.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Expected Net Profit: \$${_profit.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Profit Margin: ${_margin.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 5. Scenario Simulation Screen
class ScenarioSimulationScreen extends StatefulWidget {
  const ScenarioSimulationScreen({super.key});

  @override
  State<ScenarioSimulationScreen> createState() =>
      _ScenarioSimulationScreenState();
}

class _ScenarioSimulationScreenState extends State<ScenarioSimulationScreen> {
  // Baseline values
  final double _basePrice = 100.0;
  final double _baseCost = 40.0;
  final double _baseCommRate = 15.0; // %
  final double _baseShipping = 10.0;
  final double _baseAdCost = 5.0;
  final double _baseReturnRate = 2.0; // %

  // Current values
  late double _price;
  late double _cost;
  late double _commRate;
  late double _shipping;
  late double _adCost;
  late double _returnRate;

  @override
  void initState() {
    super.initState();
    _price = _basePrice;
    _cost = _baseCost;
    _commRate = _baseCommRate;
    _shipping = _baseShipping;
    _adCost = _baseAdCost;
    _returnRate = _baseReturnRate;
  }

  double _calcNetProfit(
    double price,
    double cost,
    double commRate,
    double shipping,
    double adCost,
    double returnRate,
  ) {
    double commFee = price * (commRate / 100);
    double retCost = price * (returnRate / 100);
    return price - cost - commFee - shipping - adCost - retCost;
  }

  double _calcMargin(double netProfit, double price) {
    if (price <= 0) return 0;
    return (netProfit / price) * 100;
  }

  @override
  Widget build(BuildContext context) {
    final baseProfit = _calcNetProfit(
      _basePrice,
      _baseCost,
      _baseCommRate,
      _baseShipping,
      _baseAdCost,
      _baseReturnRate,
    );
    final baseMargin = _calcMargin(baseProfit, _basePrice);

    final simProfit = _calcNetProfit(
      _price,
      _cost,
      _commRate,
      _shipping,
      _adCost,
      _returnRate,
    );
    final simMargin = _calcMargin(simProfit, _price);

    final profitDiff = simProfit - baseProfit;
    final isImproved = profitDiff >= 0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. Gradient Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Scenario Simulation',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Test different pricing and cost scenarios',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2. Results Cards
                    Row(
                      children: [
                        Expanded(
                          child: _buildResultCard(
                            'Baseline',
                            baseProfit,
                            baseMargin,
                            Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildResultCard(
                            'Simulated',
                            simProfit,
                            simMargin,
                            isImproved ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 5. Impact Summary Card
                    Card(
                      color: isImproved
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isImproved ? Colors.green : Colors.red,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              isImproved
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              color: isImproved ? Colors.green : Colors.red,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isImproved
                                        ? 'Profit Improvement'
                                        : 'Profit Decline',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: isImproved
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                  Text(
                                    '${profitDiff > 0 ? '+' : ''}\$${profitDiff.toStringAsFixed(2)} per unit',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: isImproved
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 3. Adjustable Sliders
                    const Text(
                      'Adjust Variables',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSlider(
                      'Selling Price',
                      _price,
                      10,
                      500,
                      '\$',
                      (val) => setState(() => _price = val),
                    ),
                    _buildSlider(
                      'Product Cost',
                      _cost,
                      1,
                      200,
                      '\$',
                      (val) => setState(() => _cost = val),
                    ),
                    _buildSlider(
                      'Commission Rate',
                      _commRate,
                      0,
                      50,
                      '%',
                      (val) => setState(() => _commRate = val),
                    ),
                    _buildSlider(
                      'Shipping Cost',
                      _shipping,
                      0,
                      50,
                      '\$',
                      (val) => setState(() => _shipping = val),
                    ),
                    _buildSlider(
                      'Advertising Cost',
                      _adCost,
                      0,
                      100,
                      '\$',
                      (val) => setState(() => _adCost = val),
                    ),
                    _buildSlider(
                      'Return Rate',
                      _returnRate,
                      0,
                      100,
                      '%',
                      (val) => setState(() => _returnRate = val),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(
    String title,
    double profit,
    double margin,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Profit: \$${profit.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Margin: ${margin.toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 14, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    String prefix,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(
              prefix == '\$'
                  ? '\$${value.toStringAsFixed(2)}'
                  : '${value.toStringAsFixed(1)}%',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: const Color(0xFF8B5CF6),
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// 6. Completed Sale Profit Screen
class CompletedSaleProfitScreen extends StatefulWidget {
  const CompletedSaleProfitScreen({super.key});

  @override
  State<CompletedSaleProfitScreen> createState() =>
      _CompletedSaleProfitScreenState();
}

class _CompletedSaleProfitScreenState extends State<CompletedSaleProfitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _shippingCtrl = TextEditingController();
  final _adCtrl = TextEditingController();
  final _commCtrl = TextEditingController();
  final _returnCtrl = TextEditingController();

  double _totalRevenue = 0;
  double _totalProductCost = 0;
  double _commissionCost = 0;
  double _totalExpenses = 0;
  double _netProfit = 0;
  double _profitPerUnit = 0;
  double _profitMargin = 0;
  bool _calculated = false;

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    int qty = int.tryParse(_qtyCtrl.text) ?? 0;
    double price = double.tryParse(_priceCtrl.text) ?? 0;
    double cost = double.tryParse(_costCtrl.text) ?? 0;
    double shipping = double.tryParse(_shippingCtrl.text) ?? 0;
    double ad = double.tryParse(_adCtrl.text) ?? 0;
    double commRate = double.tryParse(_commCtrl.text) ?? 0;
    double ret = double.tryParse(_returnCtrl.text) ?? 0;

    setState(() {
      _totalRevenue = price * qty;
      _totalProductCost = cost * qty;
      _commissionCost = _totalRevenue * (commRate / 100);
      _totalExpenses =
          _totalProductCost + shipping + ad + _commissionCost + ret;
      _netProfit = _totalRevenue - _totalExpenses;
      _profitPerUnit = qty > 0 ? _netProfit / qty : 0;
      _profitMargin = _totalRevenue > 0
          ? (_netProfit / _totalRevenue) * 100
          : 0;
      _calculated = true;
    });
  }

  void _reset() {
    _formKey.currentState?.reset();
    _nameCtrl.clear();
    _qtyCtrl.clear();
    _priceCtrl.clear();
    _costCtrl.clear();
    _shippingCtrl.clear();
    _adCtrl.clear();
    _commCtrl.clear();
    _returnCtrl.clear();
    setState(() {
      _calculated = false;
    });
  }

  Widget _buildInput(
    String label,
    TextEditingController ctrl, {
    bool isNumber = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        keyboardType: isNumber
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        validator: (value) {
          if (value == null || value.trim().isEmpty) return 'Required';
          if (isNumber && double.tryParse(value) == null)
            return 'Invalid number';
          return null;
        },
      ),
    );
  }

  Widget _buildResultRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profitColor = _netProfit >= 0 ? Colors.green : Colors.red;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Completed Sale Profit',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Calculate actual profit after sales',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sale Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInput('Product Name', _nameCtrl, isNumber: false),
                      Row(
                        children: [
                          Expanded(
                            child: _buildInput('Quantity Sold', _qtyCtrl),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildInput(
                              'Unit Selling Price',
                              _priceCtrl,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildInput('Unit Product Cost', _costCtrl),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildInput(
                              'Commission Rate (%)',
                              _commCtrl,
                            ),
                          ),
                        ],
                      ),
                      _buildInput('Total Shipping Cost', _shippingCtrl),
                      _buildInput('Total Advertising Cost', _adCtrl),
                      _buildInput('Total Return / Refund Cost', _returnCtrl),

                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _reset,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Reset',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: _calculate,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primary,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Calculate Profit',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      if (_calculated) ...[
                        const Divider(),
                        const SizedBox(height: 16),
                        const Text(
                          'Calculation Results',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                _buildResultRow(
                                  'Total Revenue',
                                  '\$${_totalRevenue.toStringAsFixed(2)}',
                                ),
                                _buildResultRow(
                                  'Total Product Cost',
                                  '-\$${_totalProductCost.toStringAsFixed(2)}',
                                ),
                                _buildResultRow(
                                  'Commission Cost',
                                  '-\$${_commissionCost.toStringAsFixed(2)}',
                                ),
                                _buildResultRow(
                                  'Total Shipping Cost',
                                  '-\$${double.tryParse(_shippingCtrl.text) ?? 0}',
                                ),
                                _buildResultRow(
                                  'Total Adv. Cost',
                                  '-\$${double.tryParse(_adCtrl.text) ?? 0}',
                                ),
                                _buildResultRow(
                                  'Total Return Cost',
                                  '-\$${double.tryParse(_returnCtrl.text) ?? 0}',
                                ),
                                const Divider(height: 24),
                                _buildResultRow(
                                  'Total Expenses',
                                  '\$${_totalExpenses.toStringAsFixed(2)}',
                                  isBold: true,
                                ),
                                _buildResultRow(
                                  'Net Profit',
                                  '\$${_netProfit.toStringAsFixed(2)}',
                                  isBold: true,
                                  color: profitColor,
                                ),
                                _buildResultRow(
                                  'Profit Per Unit',
                                  '\$${_profitPerUnit.toStringAsFixed(2)}',
                                  color: profitColor,
                                ),
                                _buildResultRow(
                                  'Profit Margin',
                                  '${_profitMargin.toStringAsFixed(2)}%',
                                  color: profitColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          color: _netProfit >= 0
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: _netProfit >= 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(
                                  _netProfit >= 0
                                      ? Icons.check_circle
                                      : Icons.warning,
                                  color: profitColor,
                                  size: 32,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    _netProfit >= 0
                                        ? 'This sale is profitable'
                                        : 'This sale needs review',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: profitColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 7. Total Business Profit Screen
class SaleData {
  final String productName;
  final DateTime saleDate;
  final double revenue;
  final double expenses;

  SaleData({
    required this.productName,
    required this.saleDate,
    required this.revenue,
    required this.expenses,
  });
}

class TotalBusinessProfitScreen extends StatefulWidget {
  const TotalBusinessProfitScreen({super.key});

  @override
  State<TotalBusinessProfitScreen> createState() =>
      _TotalBusinessProfitScreenState();
}

class _TotalBusinessProfitScreenState extends State<TotalBusinessProfitScreen> {
  String _selectedDateRange = 'This Month';
  String _selectedProduct = 'All Products';
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  List<SaleData> _allSales = [];

  final List<String> _dateRanges = [
    'Today',
    'This Week',
    'This Month',
    'This Year',
    'Custom Range'
  ];

  final List<String> _products = [
    'All Products',
    'Wireless Earbuds Pro',
    'Smart Watch Series 7',
    'USB-C Hub',
    'Laptop Stand Aluminum'
  ];

  @override
  void initState() {
    super.initState();
    _generateDummyData();
  }

  void _generateDummyData() {
    final now = DateTime.now();
    final products = [
      'Wireless Earbuds Pro',
      'Smart Watch Series 7',
      'USB-C Hub',
      'Laptop Stand Aluminum'
    ];

    // Generate specific dummy data so it's consistent and covers ranges
    for (int i = 0; i < 1000; i++) {
      // distribute more towards recent days
      int daysAgo;
      if (i < 100) daysAgo = 0; // Today
      else if (i < 300) daysAgo = i % 7; // This week
      else if (i < 600) daysAgo = i % 30; // This month
      else daysAgo = i % 365; // This year

      final saleDate = now.subtract(Duration(days: daysAgo));
      final product = products[i % products.length];

      double basePrice = 0;
      double baseExpense = 0;
      switch (product) {
        case 'Wireless Earbuds Pro':
          basePrice = 150;
          baseExpense = 80;
          break;
        case 'Smart Watch Series 7':
          basePrice = 300;
          baseExpense = 180;
          break;
        case 'USB-C Hub':
          basePrice = 45;
          baseExpense = 20;
          break;
        case 'Laptop Stand Aluminum':
          basePrice = 60;
          baseExpense = 35;
          break;
      }

      _allSales.add(SaleData(
        productName: product,
        saleDate: saleDate,
        revenue: basePrice,
        expenses: baseExpense,
      ));
    }
  }

  List<SaleData> _getFilteredSales() {
    final now = DateTime.now();
    return _allSales.where((sale) {
      // Product Filter
      if (_selectedProduct != 'All Products' &&
          sale.productName != _selectedProduct) {
        return false;
      }

      // Date Filter
      if (_selectedDateRange == 'Today') {
        return sale.saleDate.year == now.year &&
            sale.saleDate.month == now.month &&
            sale.saleDate.day == now.day;
      } else if (_selectedDateRange == 'This Week') {
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return sale.saleDate.isAfter(startOfWeek.subtract(const Duration(days: 1)));
      } else if (_selectedDateRange == 'This Month') {
        return sale.saleDate.year == now.year &&
            sale.saleDate.month == now.month;
      } else if (_selectedDateRange == 'This Year') {
        return sale.saleDate.year == now.year;
      } else if (_selectedDateRange == 'Custom Range') {
        if (_customStartDate != null && _customEndDate != null) {
          final start = _customStartDate!.subtract(const Duration(days: 1));
          final end = _customEndDate!.add(const Duration(days: 1));
          return sale.saleDate.isAfter(start) && sale.saleDate.isBefore(end);
        }
      }

      return true;
    }).toList();
  }

  void _openCustomDateBottomSheet() {
    final startCtrl = TextEditingController();
    final endCtrl = TextEditingController();

    if (_customStartDate != null) {
      startCtrl.text = "${_customStartDate!.year}-${_customStartDate!.month.toString().padLeft(2, '0')}-${_customStartDate!.day.toString().padLeft(2, '0')}";
    }
    if (_customEndDate != null) {
      endCtrl.text = "${_customEndDate!.year}-${_customEndDate!.month.toString().padLeft(2, '0')}-${_customEndDate!.day.toString().padLeft(2, '0')}";
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Custom Date Range',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: startCtrl,
                decoration: const InputDecoration(
                  labelText: 'Start Date (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.datetime,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: endCtrl,
                decoration: const InputDecoration(
                  labelText: 'End Date (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.datetime,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    try {
                      final start = DateTime.parse(startCtrl.text);
                      final end = DateTime.parse(endCtrl.text);
                      setState(() {
                        _customStartDate = start;
                        _customEndDate = end;
                        _selectedDateRange = 'Custom Range';
                      });
                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invalid date format. Use YYYY-MM-DD')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Apply', style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedDateRange = 'This Month';
      _selectedProduct = 'All Products';
      _customStartDate = null;
      _customEndDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredSales = _getFilteredSales();

    double totalRevenue = 0;
    double totalExpenses = 0;
    for (var sale in filteredSales) {
      totalRevenue += sale.revenue;
      totalExpenses += sale.expenses;
    }
    double netProfit = totalRevenue - totalExpenses;
    int totalSales = filteredSales.length;
    double margin = totalRevenue > 0 ? (netProfit / totalRevenue) * 100 : 0;

    // Trend bars calculation
    List<double> trendData = List.filled(6, 0.0);
    if (filteredSales.isNotEmpty) {
      // Divide filtered sales into 6 chunks
      int chunkSize = (filteredSales.length / 6).ceil();
      if (chunkSize == 0) chunkSize = 1;
      for (int i = 0; i < filteredSales.length; i++) {
        int trendIndex = (i / chunkSize).floor();
        if (trendIndex > 5) trendIndex = 5;
        trendData[trendIndex] += (filteredSales[i].revenue - filteredSales[i].expenses);
      }
    }
    double maxTrend = trendData.isNotEmpty ? trendData.reduce((a, b) => a > b ? a : b) : 1;
    if (maxTrend <= 0) maxTrend = 1;

    // Product performance
    Map<String, double> productProfits = {};
    for (var sale in filteredSales) {
      productProfits[sale.productName] = (productProfits[sale.productName] ?? 0) + (sale.revenue - sale.expenses);
    }
    
    var sortedProducts = productProfits.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
      
    String bestSelling = sortedProducts.isNotEmpty ? sortedProducts.first.key : 'N/A';
    String lowPerforming = sortedProducts.isNotEmpty ? sortedProducts.last.key : 'N/A';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. Gradient Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Total Business Profit',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Analyze your profit with filters',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Filter Controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filters',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        TextButton.icon(
                          onPressed: _resetFilters,
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Reset Filters'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Date Filter
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _dateRanges.map((range) {
                          final isSelected = _selectedDateRange == range;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(range),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  if (range == 'Custom Range') {
                                    _openCustomDateBottomSheet();
                                  } else {
                                    setState(() => _selectedDateRange = range);
                                  }
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Product Filter
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _products.map((product) {
                          final isSelected = _selectedProduct == product;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(product),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() => _selectedProduct = product);
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Active Filters Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          label: Text('Date: $_selectedDateRange'),
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        ),
                        Chip(
                          label: Text('Product: $_selectedProduct'),
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),

                    // 3. Main Stats Grid
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.2,
                      children: [
                        _buildStatCard(
                          'Total Revenue',
                          '\$${totalRevenue.toStringAsFixed(0)}',
                          Icons.account_balance_wallet,
                          Colors.blue,
                        ),
                        _buildStatCard(
                          'Total Expenses',
                          '\$${totalExpenses.toStringAsFixed(0)}',
                          Icons.money_off,
                          Colors.orange,
                        ),
                        _buildStatCard(
                          'Net Profit',
                          '\$${netProfit.toStringAsFixed(0)}',
                          Icons.attach_money,
                          Colors.green,
                        ),
                        _buildStatCard(
                          'Total Sales',
                          '$totalSales',
                          Icons.shopping_cart,
                          Colors.purple,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Summary card for average profit margin
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.pie_chart,
                            color: Colors.green.shade600,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Average Profit Margin',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${margin.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 4. Trend Bars
                    const Text(
                      'Profit Trend',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 180,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(6, (index) {
                          double barProfit = trendData[index];
                          double normalizedHeight = 40.0;
                          if (barProfit > 0) {
                             normalizedHeight = 40.0 + (barProfit / maxTrend) * 100.0;
                          }
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 30,
                                height: normalizedHeight.clamp(10.0, 140.0),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withOpacity(0.8),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'T${index + 1}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 5. Product Performance
                    const Text(
                      'Product Performance',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildPerformanceRow(
                      'Best Selling / Profitable',
                      bestSelling,
                      Icons.star,
                      Colors.orange,
                    ),
                    _buildPerformanceRow(
                      'Low Performing',
                      lowPerforming,
                      Icons.trending_down,
                      Colors.red,
                    ),
                    const SizedBox(height: 24),

                    // 6. Insight Cards
                    const Text(
                      'AI Insights',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInsightCard(
                      'Your filtering is working correctly. Watch closely on "$lowPerforming".',
                      Icons.auto_graph,
                      Colors.green,
                    ),
                    _buildInsightCard(
                      'Advertising cost is higher than last month. Consider optimizing campaigns.',
                      Icons.warning_amber_rounded,
                      Colors.orange,
                    ),
                    _buildInsightCard(
                      '$bestSelling is driving the most net margin.',
                      Icons.lightbulb_outline,
                      Colors.blue,
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceRow(
    String label,
    String product,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  product,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(String message, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }
}

// 8. AI Stock Advisor Screen
class AiStockAdvisorScreen extends StatelessWidget {
  const AiStockAdvisorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. Gradient Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'AI Stock Advisor',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Smart recommendations for stock and production',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // AI Summary section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.indigo.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            color: Colors.indigo.shade600,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'AI recommends increasing stock for fast-moving products and reviewing low-margin items.',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Top Recommendations',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildRecommendationCard(
                      'Wireless Earbuds Pro',
                      'This product is selling fast. Consider ordering or producing 300 more units.',
                      'High',
                      'Order more units',
                      '+18% revenue potential',
                      Colors.red,
                    ),
                    _buildRecommendationCard(
                      'Smart Watch Series 7',
                      'High margin product. Increase advertising budget by 12%.',
                      'High',
                      'Increase ads',
                      '+9% profit margin improvement',
                      Colors.red,
                    ),
                    _buildRecommendationCard(
                      'USB-C Hub',
                      'Low profit margin detected. Review supplier cost or increase price.',
                      'Medium',
                      'Review pricing',
                      'Reduce margin loss',
                      Colors.orange,
                    ),
                    _buildRecommendationCard(
                      'Laptop Stand Aluminum',
                      'Stable demand. Keep current stock level.',
                      'Low',
                      'Maintain stock',
                      'Maintain stable sales',
                      Colors.green,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(
    String product,
    String text,
    String priority,
    String action,
    String impact,
    Color priorityColor,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    product,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: priorityColor.withOpacity(0.5)),
                  ),
                  child: Text(
                    priority,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: priorityColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(text, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.flash_on, size: 16, color: Colors.amber),
                const SizedBox(width: 6),
                Text(
                  'Action: $action',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.trending_up, size: 16, color: Colors.green),
                const SizedBox(width: 6),
                Text(
                  'Impact: $impact',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// NEW: SUPPLY REQUEST SYSTEM
// -----------------------------------------------------------------------------

// 1. Owner Supply Requests Screen
class OwnerSupplyRequestsScreen extends StatefulWidget {
  const OwnerSupplyRequestsScreen({super.key});
  @override
  State<OwnerSupplyRequestsScreen> createState() => _OwnerSupplyRequestsScreenState();
}

class _OwnerSupplyRequestsScreenState extends State<OwnerSupplyRequestsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supply Requests'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
            ),
          ),
        ),
      ),
      body: globalSupplyRequests.isEmpty
          ? const Center(child: Text('No supply requests yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: globalSupplyRequests.length,
              itemBuilder: (context, index) {
                final req = globalSupplyRequests[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(req['product'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Qty: ${req['quantity']} | Target: \$${req['targetPrice']}'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OwnerProposalReviewScreen(requestIndex: index),
                        ),
                      ).then((_) => setState(() {}));
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateSupplyRequestScreen()),
          ).then((_) => setState(() {}));
        },
        label: const Text('Create Request'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }
}

// 2. Create Supply Request Screen
class CreateSupplyRequestScreen extends StatefulWidget {
  const CreateSupplyRequestScreen({super.key});
  @override
  State<CreateSupplyRequestScreen> createState() => _CreateSupplyRequestScreenState();
}

class _CreateSupplyRequestScreenState extends State<CreateSupplyRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _deadlineCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  void _publishRequest() {
    if (_formKey.currentState!.validate()) {
      globalSupplyRequests.add({
        'product': _productCtrl.text,
        'quantity': _qtyCtrl.text,
        'targetPrice': _priceCtrl.text,
        'deadline': _deadlineCtrl.text,
        'notes': _notesCtrl.text,
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supply Request Published!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Request'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _productCtrl,
                decoration: const InputDecoration(labelText: 'Product Name', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _qtyCtrl,
                decoration: const InputDecoration(labelText: 'Required Quantity', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: 'Target Price', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deadlineCtrl,
                decoration: const InputDecoration(labelText: 'Deadline', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _publishRequest,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Theme.of(context).colorScheme.primary,
                      ),
                      child: const Text('Publish Request', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 3. Supplier Open Requests Screen
class SupplierOpenRequestsScreen extends StatefulWidget {
  const SupplierOpenRequestsScreen({super.key});
  @override
  State<SupplierOpenRequestsScreen> createState() => _SupplierOpenRequestsScreenState();
}

class _SupplierOpenRequestsScreenState extends State<SupplierOpenRequestsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Open Requests'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
            ),
          ),
        ),
      ),
      body: globalSupplyRequests.isEmpty
          ? const Center(child: Text('No active requests.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: globalSupplyRequests.length,
              itemBuilder: (context, index) {
                final req = globalSupplyRequests[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(req['product'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Quantity: ${req['quantity']}'),
                        Text('Target Price: \$${req['targetPrice']}'),
                        Text('Deadline: ${req['deadline']}'),
                        if (req['notes'].toString().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Notes: ${req['notes']}', style: const TextStyle(fontStyle: FontStyle.italic)),
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SupplierSubmitProposalScreen(reqId: req['id']),
                                ),
                              ).then((_) => setState(() {}));
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                            child: const Text('Send Proposal', style: TextStyle(color: Colors.white)),
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// 4. Supplier Submit Proposal Screen
class SupplierSubmitProposalScreen extends StatefulWidget {
  final String reqId;
  const SupplierSubmitProposalScreen({super.key, required this.reqId});
  @override
  State<SupplierSubmitProposalScreen> createState() => _SupplierSubmitProposalScreenState();
}

class _SupplierSubmitProposalScreenState extends State<SupplierSubmitProposalScreen> {
  final _priceCtrl = TextEditingController();
  final _deliveryCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();

  final List<String> dummySuppliers = ['TechSupply Inc.', 'Global Electronics', 'SmartWare Ltd.'];

  void _sendProposal() {
    if (_priceCtrl.text.isEmpty || _deliveryCtrl.text.isEmpty) return;
    
    final supplierName = dummySuppliers[globalSupplierProposals.length % dummySuppliers.length];
    
    globalSupplierProposals.add({
      'reqId': widget.reqId,
      'supplier': supplierName,
      'offeredPrice': _priceCtrl.text,
      'deliveryTime': _deliveryCtrl.text,
      'message': _msgCtrl.text,
      'status': 'Pending',
    });
    
    final req = globalSupplyRequests.firstWhere(
        (r) => r['id'] == widget.reqId, 
        orElse: () => {'product': 'Unknown Product'}
    );
    
    globalOwnerNotifications.insert(0, {
      'title': 'New Supplier Proposal',
      'message': '$supplierName sent an offer for ${req['product']}',
      'type': 'Supply Proposal',
      'read': false,
      'timestamp': DateTime.now(),
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Proposal Sent!'), backgroundColor: Colors.green),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Proposal'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _priceCtrl,
              decoration: const InputDecoration(labelText: 'Offered Price', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _deliveryCtrl,
              decoration: const InputDecoration(labelText: 'Delivery Time', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _msgCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Message', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _sendProposal,
                style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary),
                child: const Text('Send Proposal', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 5. Owner Proposal Review Screen
class OwnerProposalReviewScreen extends StatefulWidget {
  final int requestIndex;
  const OwnerProposalReviewScreen({super.key, required this.requestIndex});
  @override
  State<OwnerProposalReviewScreen> createState() => _OwnerProposalReviewScreenState();
}

class _OwnerProposalReviewScreenState extends State<OwnerProposalReviewScreen> {
  @override
  Widget build(BuildContext context) {
    final req = globalSupplyRequests[widget.requestIndex];
    final proposals = globalSupplierProposals.where((p) => p['reqId'] == req['id']).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Proposals'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surface,
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Request: ${req['product']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Qty: ${req['quantity']} | Target: \$${req['targetPrice']}'),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: proposals.isEmpty
                ? const Center(child: Text('No proposals yet.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: proposals.length,
                    itemBuilder: (context, index) {
                      final prop = proposals[index];
                      Color statusColor = Colors.grey;
                      if (prop['status'] == 'Accepted') statusColor = Colors.green;
                      if (prop['status'] == 'Rejected') statusColor = Colors.red;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: statusColor.withOpacity(0.5), width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(prop['supplier'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  Chip(
                                    label: Text(prop['status'], style: TextStyle(color: statusColor, fontSize: 12)),
                                    backgroundColor: statusColor.withOpacity(0.1),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Offered Price: \$${prop['offeredPrice']}'),
                              Text('Delivery Estimate: ${prop['deliveryTime']}'),
                              if (prop['message'].toString().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text('"${prop['message']}"', style: const TextStyle(fontStyle: FontStyle.italic)),
                              ],
                              if (prop['status'] == 'Pending') ...[
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () {
                                          setState(() => prop['status'] = 'Rejected');
                                        },
                                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                        child: const Text('Reject'),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(() => prop['status'] = 'Accepted');
                                        },
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                        child: const Text('Accept', style: TextStyle(color: Colors.white)),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// 6. Owner Notifications Screen
class OwnerNotificationsScreen extends StatefulWidget {
  const OwnerNotificationsScreen({super.key});
  @override
  State<OwnerNotificationsScreen> createState() => _OwnerNotificationsScreenState();
}

class _OwnerNotificationsScreenState extends State<OwnerNotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
            ),
          ),
        ),
      ),
      body: globalOwnerNotifications.isEmpty
          ? const Center(child: Text('No notifications yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: globalOwnerNotifications.length,
              itemBuilder: (context, index) {
                final notif = globalOwnerNotifications[index];
                final isUnread = !(notif['read'] as bool);
                
                return Card(
                  color: isUnread ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : null,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: const Icon(Icons.handshake, color: Colors.white, size: 20),
                    ),
                    title: Text(
                      notif['title'], 
                      style: TextStyle(fontWeight: isUnread ? FontWeight.bold : FontWeight.normal),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(notif['message']),
                        const SizedBox(height: 4),
                        Text(
                          notif['timestamp'].toString().substring(0, 16),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                    trailing: isUnread ? Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ) : null,
                    onTap: () {
                      setState(() {
                        notif['read'] = true;
                      });
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OwnerSupplyRequestsScreen(),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

// -----------------------------------------------------------------------------
// NEW: OPERATIONAL COSTS SYSTEM
// -----------------------------------------------------------------------------

class OwnerOperationalCostsScreen extends StatefulWidget {
  final List<Product> products;
  const OwnerOperationalCostsScreen({super.key, required this.products});

  @override
  State<OwnerOperationalCostsScreen> createState() => _OwnerOperationalCostsScreenState();
}

class _OwnerOperationalCostsScreenState extends State<OwnerOperationalCostsScreen> {
  String _filter = 'All';

  final List<String> _categories = [
    'Rent', 'Electricity', 'Water', 'Internet', 'Salaries', 
    'Packaging', 'Warehouse', 'Maintenance', 'Other'
  ];

  IconData _getCategoryIcon(String cat) {
    switch(cat) {
      case 'Rent': return Icons.home_work;
      case 'Electricity': return Icons.electrical_services;
      case 'Water': return Icons.water_drop;
      case 'Internet': return Icons.wifi;
      case 'Salaries': return Icons.people;
      case 'Packaging': return Icons.inventory;
      case 'Warehouse': return Icons.warehouse;
      case 'Maintenance': return Icons.build;
      default: return Icons.money;
    }
  }

  void _showAddCostSheet() {
    final formKey = GlobalKey<FormState>();
    final amountCtrl = TextEditingController();
    final dueDateCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String selectedCat = _categories.first;
    String selectedStatus = 'Unpaid';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16, right: 16, top: 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Add Operational Cost', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedCat,
                        decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                        items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) => setModalState(() => selectedCat = v!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Amount', border: OutlineInputBorder()),
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: dueDateCtrl,
                        decoration: const InputDecoration(labelText: 'Due Date (e.g. YYYY-MM-DD)', border: OutlineInputBorder()),
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedStatus,
                        decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                        items: ['Paid', 'Unpaid'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) => setModalState(() => selectedStatus = v!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: notesCtrl,
                        decoration: const InputDecoration(labelText: 'Notes (Optional)', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary),
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              setState(() {
                                globalOperationalCosts.add({
                                  'category': selectedCat,
                                  'amount': double.tryParse(amountCtrl.text) ?? 0.0,
                                  'dueDate': dueDateCtrl.text,
                                  'status': selectedStatus,
                                  'notes': notesCtrl.text,
                                });
                              });
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Cost Added!'), backgroundColor: Colors.green),
                              );
                            }
                          },
                          child: const Text('Add Cost', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    double totalNetProfit = widget.products.fold(0.0, (sum, p) => sum + p.totalNetProfit);
    double totalCost = globalOperationalCosts.fold(0.0, (sum, c) => sum + (c['amount'] as double));
    double paidCost = globalOperationalCosts.where((c) => c['status'] == 'Paid').fold(0.0, (sum, c) => sum + (c['amount'] as double));
    double unpaidCost = totalCost - paidCost;
    double profitAfterCosts = totalNetProfit - totalCost;

    List<Map<String, dynamic>> filteredList = globalOperationalCosts;
    if (_filter == 'Paid') filteredList = globalOperationalCosts.where((c) => c['status'] == 'Paid').toList();
    if (_filter == 'Unpaid') filteredList = globalOperationalCosts.where((c) => c['status'] == 'Unpaid').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Operational Costs'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF4C1D95)],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.surface,
              child: const Text('Track fixed and monthly business expenses', style: TextStyle(fontSize: 14)),
              width: double.infinity,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Summary grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      Card(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text('Total Monthly', style: TextStyle(fontSize: 12)),
                        Text('\$${totalCost.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ])),
                      Card(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text('Next Due', style: TextStyle(fontSize: 12)),
                        Text('\$${unpaidCost.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                      ])),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Profit After Costs
                  Card(
                    color: profitAfterCosts >= 0 ? Colors.green.shade900 : Colors.red.shade900,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Profit After Costs', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('\$${profitAfterCosts.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _filter == 'All',
                        onSelected: (_) => setState(() => _filter = 'All'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Paid'),
                        selected: _filter == 'Paid',
                        onSelected: (_) => setState(() => _filter = 'Paid'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Unpaid'),
                        selected: _filter == 'Unpaid',
                        onSelected: (_) => setState(() => _filter = 'Unpaid'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (filteredList.isEmpty)
                    const Padding(padding: EdgeInsets.all(24), child: Text('No costs found.'))
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final cost = filteredList[index];
                        final isPaid = cost['status'] == 'Paid';
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isPaid ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                              child: Icon(_getCategoryIcon(cost['category']), color: isPaid ? Colors.green : Colors.red),
                            ),
                            title: Text(cost['category'], style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Due: ${cost['dueDate']}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('\$${(cost['amount'] as double).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                if (!isPaid)
                                  InkWell(
                                    onTap: () {
                                      setState(() { cost['status'] = 'Paid'; });
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked as Paid'), backgroundColor: Colors.green));
                                    },
                                    child: const Text('Mark Paid', style: TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold)),
                                  )
                                else
                                  const Text('Paid', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCostSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add Cost'),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }
}

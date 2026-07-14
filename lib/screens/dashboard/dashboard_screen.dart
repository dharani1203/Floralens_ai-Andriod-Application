// lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_theme.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../widgets/scan_card.dart';
import '../medicinal/medicinal_scan_screen.dart';
import '../disease/disease_scan_screen.dart';
import '../chatbot/chatbot_screen.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  UserModel? _user;
  bool _loadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService().getCurrentUser();
    setState(() {
      _user = user;
      _loadingUser = false;
    });
  }

  void _refreshUser() => _loadUser();

  @override
  Widget build(BuildContext context) {
    if (_loadingUser) {
      return const Scaffold(
        backgroundColor: AppTheme.bg,
        body: Center(child: CircularProgressIndicator(color: AppTheme.neonGreen)),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.bg,
      drawer: _buildDrawer(),
      body: Builder(
        builder: (scaffoldCtx) => IndexedStack(
          index: _selectedIndex,
          children: [
            _HomeTab(
              user: _user,
              onRefresh: _refreshUser,
              onOpenDrawer: () => Scaffold.of(scaffoldCtx).openDrawer(),
            ),
            const MedicinalScanScreen(),
            const DiseaseScanScreen(),
            const ChatbotScreen(),
            HistoryScreen(userId: _user?.id ?? ''),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: const Border(top: BorderSide(color: AppTheme.divider)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neonGreen.withAlpha(13),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded, 'Home'),
              _navItem(1, Icons.local_florist_rounded, 'Plants'),
              _navItem(2, Icons.bug_report_rounded, 'Disease'),
              _navItem(3, Icons.chat_bubble_rounded, 'Chat'),
              _navItem(4, Icons.history_rounded, 'History'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isActive = _selectedIndex == index;
    final color = isActive ? AppTheme.neonGreen : AppTheme.textSecondary;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: isActive ? AppTheme.neonGreen.withAlpha(31) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppTheme.bgCard,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppTheme.neonGreen.withAlpha(31),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.neonGreen.withAlpha(77), width: 2),
                    ),
                    child: Center(
                      child: Text(
                        (_user?.username.isNotEmpty == true)
                            ? _user!.username[0].toUpperCase()
                            : 'F',
                        style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.neonGreen,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _user?.username ?? 'User',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    _user?.email ?? '',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),

            const Divider(color: AppTheme.divider, height: 1),
            const SizedBox(height: 12),

            _drawerItem(Icons.person_rounded, 'Edit Profile', () {
              Navigator.pop(context);
              if (_user == null) return;
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => ProfileScreen(user: _user!, onUpdate: _refreshUser),
              ));
            }),
            _drawerItem(Icons.local_florist_rounded, 'Medicinal Plants', () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 1);
            }),
            _drawerItem(Icons.bug_report_rounded, 'Disease Detector', () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 2);
            }),
            _drawerItem(Icons.chat_bubble_rounded, 'FloraBot AI', () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 3);
            }),
            _drawerItem(Icons.history_rounded, 'Prediction History', () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 4);
            }),

            const Spacer(),
            const Divider(color: AppTheme.divider, height: 1),

            _drawerItem(Icons.logout_rounded, 'Logout', () async {
              await AuthService().logout();
              if (mounted) Navigator.pushReplacementNamed(context, '/login');
            }, color: AppTheme.errorRed),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, VoidCallback onTap,
      {Color color = AppTheme.textPrimary}) {
    return ListTile(
      leading: Icon(icon, color: color, size: 20),
      title: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
      onTap: onTap,
      dense: true,
    );
  }
}

// Home tab widget
class _HomeTab extends StatelessWidget {
  final UserModel? user;
  final VoidCallback onRefresh;
  final VoidCallback onOpenDrawer;

  const _HomeTab({
    required this.user,
    required this.onRefresh,
    required this.onOpenDrawer,
  });

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top bar
                    Row(
                      children: [
                        GestureDetector(
                            onTap: onOpenDrawer,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.bgCard2,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppTheme.divider),
                              ),
                              child: const Icon(Icons.menu_rounded,
                                  color: AppTheme.neonGreen, size: 22),
                            ),
                          ),
                        const Spacer(),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 36,
                            height: 36,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.local_florist,
                              color: AppTheme.neonGreen,
                              size: 36,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Greeting
                    Text(
                      '$greeting,',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 15,
                      ),
                    ).animate().fadeIn(duration: 500.ms),

                    Text(
                      user?.username ?? 'Explorer 🌿',
                      style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ).animate().slideX(begin: -0.2, duration: 500.ms).fadeIn(),

                    const SizedBox(height: 20),

                    // Hero banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.neonGreen.withAlpha(38),
                            AppTheme.neonCyan.withAlpha(20),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.neonGreen.withAlpha(64),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Scan a leaf or plant',
                                  style: GoogleFonts.spaceGrotesk(
                                    color: AppTheme.textPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Identify plants & detect diseases instantly with AI',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text('🌿', style: TextStyle(fontSize: 48)),
                        ],
                      ),
                    ).animate().fadeIn(duration: 700.ms, delay: 200.ms),

                    const SizedBox(height: 28),

                    Text(
                      'Quick Actions',
                      style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Scan cards — mainAxisExtent fixes overflow on ALL screen sizes
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 162,
                ),
                delegate: SliverChildListDelegate([
                  ScanCard(
                    title: 'Medicinal Plant',
                    subtitle: 'Identify 13 medicinal plants',
                    icon: Icons.local_florist_rounded,
                    accentColor: AppTheme.neonGreen,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MedicinalScanScreen())),
                  ).animate().scale(duration: 500.ms, delay: 300.ms, curve: Curves.elasticOut),
                  ScanCard(
                    title: 'Disease Detector',
                    subtitle: 'Detect 24 leaf diseases',
                    icon: Icons.bug_report_rounded,
                    accentColor: AppTheme.neonAmber,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const DiseaseScanScreen())),
                  ).animate().scale(duration: 500.ms, delay: 400.ms, curve: Curves.elasticOut),
                  ScanCard(
                    title: 'FloraBot AI',
                    subtitle: 'Chat with plant expert AI',
                    icon: Icons.chat_bubble_rounded,
                    accentColor: AppTheme.neonCyan,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ChatbotScreen())),
                  ).animate().scale(duration: 500.ms, delay: 500.ms, curve: Curves.elasticOut),
                  ScanCard(
                    title: 'History',
                    subtitle: 'View past predictions',
                    icon: Icons.history_rounded,
                    accentColor: AppTheme.neonLime,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => HistoryScreen(userId: user?.id ?? ''))),
                  ).animate().scale(duration: 500.ms, delay: 600.ms, curve: Curves.elasticOut),
                ]),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

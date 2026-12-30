import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/floating_bottom_nav_bar.dart';
import '../../core/widgets/meal_connect_logo.dart';
import '../../core/widgets/soft_card.dart';
import '../../state/app_store.dart';

class HomeScreen extends StatefulWidget {
  final AppStore store;

  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Row(
          children: [
            MealConnectLogo(size: 38),
            SizedBox(width: 12),
            Text('MealConnect'),
          ],
        ),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _OverviewTab(store: widget.store),
            const _EmptySectionTab(
              icon: Icons.how_to_reg_rounded,
              iconColor: AppColors.primaryGreen,
              iconBg: AppColors.softGreen,
              title: 'No Meal Registrations Yet',
              subtitle:
                  'Registrations added for your community kitchen will appear here.',
            ),
            const _EmptySectionTab(
              icon: Icons.restaurant_menu_rounded,
              iconColor: AppColors.accentOrange,
              iconBg: AppColors.softOrange,
              title: 'No Meal Plans Yet',
              subtitle:
                  'Meal plans and ingredients you create will be organized here.',
            ),
            const _EmptySectionTab(
              icon: Icons.settings_rounded,
              iconColor: AppColors.primaryGreen,
              iconBg: AppColors.softGreen,
              title: 'Kitchen Settings',
              subtitle:
                  'Manage your MealConnect preferences and storage options here.',
            ),
          ],
        ),
      ),
      bottomNavigationBar: FloatingBottomNavBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final AppStore store;

  const _OverviewTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
          children: [
            SoftCard(
              color: AppColors.primaryGreen,
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Community Kitchen Hub',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Welcome to MealConnect',
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Manage meal registrations, attendance, and food preparation in one warm, organized workspace.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Kitchen Snapshot', style: textTheme.headlineSmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Registrations',
                    value: '${store.registrationCount}',
                    icon: Icons.how_to_reg_rounded,
                    color: AppColors.primaryGreen,
                    bgColor: AppColors.softGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Attendance',
                    value: '${store.attendanceCount}',
                    icon: Icons.fact_check_rounded,
                    color: AppColors.accentOrange,
                    bgColor: AppColors.softOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Meal Plans',
                    value: '${store.mealPlanCount}',
                    icon: Icons.menu_book_rounded,
                    color: AppColors.accentOrange,
                    bgColor: AppColors.softOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Ingredients',
                    value: '${store.ingredientCount}',
                    icon: Icons.eco_rounded,
                    color: AppColors.primaryGreen,
                    bgColor: AppColors.softGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SoftCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.softOrange,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.accentOrange,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ready for a Fresh Start',
                            style: textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Storage is empty with no demo records or predefined ingredients. Use the sections below as features are added.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(label, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _EmptySectionTab extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;

  const _EmptySectionTab({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SoftCard(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

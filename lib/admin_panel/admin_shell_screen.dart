import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_localizations.dart';
import '../core/providers/app_providers.dart';
import '../core/utils/responsive.dart';
import 'admin_crm_tab.dart';
import 'admin_dashboard_tab.dart';
import 'admin_marketing_tab.dart';
import 'admin_orders_tab.dart';
import 'admin_products_tab.dart';
import 'admin_settings_tab.dart';

class AdminShellScreen extends ConsumerStatefulWidget {
  const AdminShellScreen({super.key});

  @override
  ConsumerState<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends ConsumerState<AdminShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isWide = Responsive.isTablet(context);

    final tabs = [
      (loc.tr('admin_dashboard'), Icons.dashboard_rounded, const AdminDashboardTab()),
      (loc.tr('admin_products'), Icons.inventory_2_rounded, const AdminProductsTab()),
      (loc.tr('admin_orders'), Icons.receipt_long_rounded, const AdminOrdersTab()),
      (loc.tr('admin_marketing'), Icons.campaign_rounded, const AdminMarketingTab()),
      (loc.tr('admin_settings'), Icons.tune_rounded, const AdminSettingsTab()),
      (loc.tr('admin_crm'), Icons.groups_rounded, const AdminCrmTab()),
    ];

    final current = tabs[_selectedIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('${loc.tr('admin_panel')} • ${current.$1}'),
        actions: [
          IconButton(
            tooltip: loc.tr('sign_out'),
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            onPressed: () async {
              await ref.read(currentUserProvider.notifier).signOut();
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      drawer: isWide
          ? null
          : Drawer(
              child: SafeArea(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      color: AppColors.primary,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.spa_rounded,
                            color: AppColors.accent,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            loc.tr('app_name'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            loc.tr('admin_panel'),
                            style: const TextStyle(
                              color: AppColors.goldBorder,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: tabs.length,
                        itemBuilder: (ctx, i) {
                          return ListTile(
                            leading: Icon(
                              tabs[i].$2,
                              color: i == _selectedIndex
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                            title: Text(
                              tabs[i].$1,
                              style: TextStyle(
                                fontWeight: i == _selectedIndex
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                            selected: i == _selectedIndex,
                            selectedTileColor: AppColors.primarySoft,
                            onTap: () {
                              setState(() => _selectedIndex = i);
                              Navigator.of(ctx).pop();
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: AppColors.surface,
                  indicatorColor: AppColors.primarySoft,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  destinations: tabs
                      .map(
                        (t) => NavigationRailDestination(
                          icon: Icon(t.$2),
                          label: Text(t.$1, style: const TextStyle(fontSize: 11)),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: current.$3),
              ],
            )
          : current.$3,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/medicine_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/medicine_card.dart';
import '../widgets/time_section_header.dart';
import 'add_medicine_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicineState = ref.watch(medicineListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Custom App Bar
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.homeTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (medicineState.medicines.isNotEmpty)
                    Text(
                      '${medicineState.medicines.length} medicine${medicineState.medicines.length > 1 ? 's' : ''} scheduled',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 30,
                      bottom: 60,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              if (medicineState.medicines.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'Notifications are enabled for all active medicines',
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(width: 8),
            ],
          ),

          // Content
          if (medicineState.isLoading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              ),
            )
          else if (medicineState.medicines.isEmpty)
            SliverFillRemaining(
              child: EmptyState(
                onAddPressed: () => _navigateToAddMedicine(context),
              ),
            )
          else
            SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),
                // Today's header
                _buildTodayHeader(context),
                // Medicine list grouped by time
                ..._buildMedicineList(context, ref, medicineState),
                const SizedBox(height: 100), // Space for FAB
              ]),
            ),
        ],
      ),
      floatingActionButton: medicineState.medicines.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _navigateToAddMedicine(context),
              backgroundColor: AppColors.accent,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Add Medicine',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildTodayHeader(BuildContext context) {
    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.accent, AppColors.accentLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Stay healthy, take your medicines on time!',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.favorite,
                color: Colors.white,
                size: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting(int hour) {
    if (hour >= 5 && hour < 12) return 'Good Morning!';
    if (hour >= 12 && hour < 17) return 'Good Afternoon!';
    if (hour >= 17 && hour < 21) return 'Good Evening!';
    return 'Good Night!';
  }

  List<Widget> _buildMedicineList(
    BuildContext context,
    WidgetRef ref,
    MedicineListState state,
  ) {
    final widgets = <Widget>[];
    final notifier = ref.read(medicineListProvider.notifier);

    final morningMeds = ref.watch(morningMedicinesProvider);
    final afternoonMeds = ref.watch(afternoonMedicinesProvider);
    final eveningMeds = ref.watch(eveningMedicinesProvider);
    final nightMeds = ref.watch(nightMedicinesProvider);

    if (morningMeds.isNotEmpty) {
      widgets.add(
        TimeSectionHeader(
          title: AppStrings.morning,
          icon: Icons.wb_sunny_outlined,
          color: AppColors.accent,
          count: morningMeds.length,
        ),
      );
      widgets.addAll(morningMeds.map((medicine) => MedicineCard(
            medicine: medicine,
            onTap: () => _navigateToEditMedicine(context, medicine.id),
            onDelete: () => notifier.deleteMedicine(medicine.id),
            onToggle: (_) => notifier.toggleMedicineActive(medicine.id),
          )));
    }

    if (afternoonMeds.isNotEmpty) {
      widgets.add(
        TimeSectionHeader(
          title: AppStrings.afternoon,
          icon: Icons.wb_sunny,
          color: AppColors.accentDark,
          count: afternoonMeds.length,
        ),
      );
      widgets.addAll(afternoonMeds.map((medicine) => MedicineCard(
            medicine: medicine,
            onTap: () => _navigateToEditMedicine(context, medicine.id),
            onDelete: () => notifier.deleteMedicine(medicine.id),
            onToggle: (_) => notifier.toggleMedicineActive(medicine.id),
          )));
    }

    if (eveningMeds.isNotEmpty) {
      widgets.add(
        TimeSectionHeader(
          title: AppStrings.evening,
          icon: Icons.wb_twilight,
          color: AppColors.primaryLight,
          count: eveningMeds.length,
        ),
      );
      widgets.addAll(eveningMeds.map((medicine) => MedicineCard(
            medicine: medicine,
            onTap: () => _navigateToEditMedicine(context, medicine.id),
            onDelete: () => notifier.deleteMedicine(medicine.id),
            onToggle: (_) => notifier.toggleMedicineActive(medicine.id),
          )));
    }

    if (nightMeds.isNotEmpty) {
      widgets.add(
        TimeSectionHeader(
          title: AppStrings.night,
          icon: Icons.nightlight_round,
          color: AppColors.primaryDark,
          count: nightMeds.length,
        ),
      );
      widgets.addAll(nightMeds.map((medicine) => MedicineCard(
            medicine: medicine,
            onTap: () => _navigateToEditMedicine(context, medicine.id),
            onDelete: () => notifier.deleteMedicine(medicine.id),
            onToggle: (_) => notifier.toggleMedicineActive(medicine.id),
          )));
    }

    return widgets;
  }

  void _navigateToAddMedicine(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddMedicineScreen(),
      ),
    );
  }

  void _navigateToEditMedicine(BuildContext context, String medicineId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddMedicineScreen(medicineId: medicineId),
      ),
    );
  }
}

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'features/expenses/widgets/expense_card.dart';
import 'features/expenses/widgets/expense_empty_state.dart';
import 'providers/day_limit_provider.dart';
import 'providers/grouped_expense_provider.dart';
import 'features/expenses/widgets/expense_group_header.dart';
import 'features/home/controllers/home_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  
  // Note: FlutterGemma.initialize() is now handled within the feature gating flow
  // to prevent unnecessary overhead if the feature is disabled.

  runApp(const ProviderScope(child: WalletBillTrackerApp()));
}

class WalletBillTrackerApp extends StatelessWidget {
  const WalletBillTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wallet Bill Tracker',
      debugShowCheckedModeBanner: false,
      theme: FlexThemeData.light(
        scheme: FlexScheme.blueM3,
        surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
        blendLevel: 7,
        subThemesData: const FlexSubThemesData(
          blendOnLevel: 10,
          blendOnColors: false,
          useMaterial3Typography: true,
          useM2StyleDividerInM3: true,
          alignedDropdown: true,
          useInputDecoratorThemeInDialogs: true,
        ),
        visualDensity: FlexColorScheme.comfortablePlatformDensity,
        useMaterial3: true,
        swapLegacyOnMaterial3: true,
        fontFamily: GoogleFonts.outfit().fontFamily,
      ),
      darkTheme: FlexThemeData.dark(
        scheme: FlexScheme.blueM3,
        surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
        blendLevel: 13,
        subThemesData: const FlexSubThemesData(
          blendOnLevel: 20,
          useMaterial3Typography: true,
          useM2StyleDividerInM3: true,
          alignedDropdown: true,
          useInputDecoratorThemeInDialogs: true,
        ),
        visualDensity: FlexColorScheme.comfortablePlatformDensity,
        useMaterial3: true,
        swapLegacyOnMaterial3: true,
        fontFamily: GoogleFonts.outfit().fontFamily,
      ),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupedExpensesAsync = ref.watch(groupedExpensesProvider);
    final dayLimit = ref.watch(dayLimitProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet'),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      body: Column(
        children: [
          Expanded(
            child: groupedExpensesAsync.when(
              data: (groupedExpenses) {
                if (groupedExpenses.isEmpty) {
                  return const ExpenseEmptyState();
                }

                // Keys are the dates. Take up to 'dayLimit'
                var visibleDates = groupedExpenses.keys.take(dayLimit).toList();

                return CustomScrollView(
                  slivers: [
                    for (final date in visibleDates) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: ExpenseGroupHeader(date: date, expenses: groupedExpenses[date]!),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final expense = groupedExpenses[date]![index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: ExpenseCard(expense: expense),
                              );
                            },
                            childCount: groupedExpenses[date]!.length,
                          ),
                        ),
                      ),
                    ],
                    if (groupedExpenses.length > dayLimit)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: ElevatedButton(
                            onPressed: () => ref.read(homeControllerProvider.notifier).loadMore(),
                            child: const Text('Load More'),
                          ),
                        ),
                      ),
                    // Adding padding at the bottom so FAB doesn't obscure content
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 80),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ref.read(homeControllerProvider.notifier).openAddExpenseSheet(context),
        icon: const Icon(Icons.add_a_photo_rounded),
        label: const Text('Expense'),
      ),
    );
  }
}

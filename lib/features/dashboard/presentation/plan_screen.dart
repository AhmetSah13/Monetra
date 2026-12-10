import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../budgets/presentation/budgets_view.dart';
import '../../goals/presentation/goals_view.dart';
import '../../recurring/presentation/recurring_view.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navPlan),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.budgets),
              Tab(text: l10n.savingsGoals),
              Tab(text: l10n.recurring),
            ],
          ),
        ),
        body: const TabBarView(
          children: [BudgetsView(), GoalsView(), RecurringView()],
        ),
      ),
    );
  }
}

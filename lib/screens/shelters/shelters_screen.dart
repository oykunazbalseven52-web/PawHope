import 'package:material_ui/material_ui.dart';

import '../../routes/app_routes.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_spacing.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/cards/shelter_card.dart';
import '../../widgets/demo_notice.dart';

class SheltersScreen extends StatelessWidget {
  const SheltersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xl,
              AppSpacing.screen,
              120,
            ),
            itemCount: state.shelters.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Shelters', style: text.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Meet the places giving paws a fresh start.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const DemoNotice(
                      message: 'These shelters are fictional and created for demo purposes only.',
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                );
              }
              final shelter = state.shelters[index - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: ShelterCard(
                  heroTag: 'shelter-${shelter.id}',
                  imagePath: shelter.imagePath,
                  name: shelter.name,
                  location: '${shelter.city}, ${shelter.region}',
                  animalCount: shelter.animalCount,
                  activeNeeds: state.activeNeedsOfShelter(shelter.id),
                  progress: state.shelterProgress(shelter.id),
                  goalLabel: CurrencyFormatter.formatMinor(
                    state.shelterGoalMinor(shelter.id).round(),
                  ),
                  hasUrgent: state
                      .productsOfShelter(shelter.id)
                      .any((p) => p.isUrgent && state.remainingAmountOf(p) > 0),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.shelterDetail,
                    arguments: shelter.id,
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

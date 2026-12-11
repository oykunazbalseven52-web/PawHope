import 'package:material_ui/material_ui.dart';

import '../../routes/app_routes.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/motion.dart';
import '../../widgets/app_image.dart';
import '../../widgets/buttons/circle_icon_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/demo_notice.dart';

/// Demo role selection; no account or password is required.
class OwnerLoginScreen extends StatefulWidget {
  const OwnerLoginScreen({super.key});
  @override
  State<OwnerLoginScreen> createState() => _OwnerLoginScreenState();
}

class _OwnerLoginScreenState extends State<OwnerLoginScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final selected = state.shelters.where((s) => s.id == _selected).firstOrNull;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: CircleIconButton(
          icon: Icons.arrow_back_rounded,
          semanticLabel: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                Text('Shelter owner access', style: text.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'A little care, organized. Manage your shelter’s needs and share its news.',
                  style: text.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.xl),
                const DemoNotice(
                  message: 'Demo access – no real account or password. Choose your shelter to continue.',
                ),
                const SizedBox(height: AppSpacing.xl),
                for (final shelter in state.shelters)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Semantics(
                      selected: _selected == shelter.id,
                      button: true,
                      child: InkWell(
                        borderRadius: AppRadius.lgAll,
                        onTap: () => setState(() => _selected = shelter.id),
                        child: AnimatedContainer(
                          duration: Motion.of(context, Motion.fast),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.lgAll,
                            boxShadow: AppShadows.card,
                            border: Border.all(
                              color: _selected == shelter.id
                                  ? AppColors.secondary
                                  : AppColors.surface,
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: AppRadius.mdAll,
                                child: SizedBox.square(
                                  dimension: 64,
                                  child: AppImage(shelter.imagePath),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(shelter.name, style: text.titleMedium),
                                    Text(shelter.city, style: text.bodyMedium),
                                  ],
                                ),
                              ),
                              if (_selected == shelter.id)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.secondaryDeep,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: selected == null
                      ? 'Choose your shelter'
                      : 'Continue as ${selected.name}',
                  onPressed: selected == null
                      ? null
                      : () {
                          state.signInAsOwner(selected.id);
                          Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.ownerDashboard,
                          );
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

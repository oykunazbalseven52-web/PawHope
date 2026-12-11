import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../routes/app_routes.dart';
import '../../services/need_validator.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/app_image.dart';
import '../../widgets/buttons/circle_icon_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/progress/support_progress_bar.dart';
import '../../widgets/tags/soft_chip.dart';

/// Adds or edits a session-only shelter need with shared validation.
class NeedEditorScreen extends StatefulWidget {
  const NeedEditorScreen({super.key, this.productId});
  final String? productId;
  @override
  State<NeedEditorScreen> createState() => _NeedEditorScreenState();
}

class _NeedEditorScreenState extends State<NeedEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _amount = TextEditingController(text: '1');
  final _label = TextEditingController();
  final _price = TextEditingController();
  final _goal = TextEditingController();
  String _category = 'food';
  String _unit = 'kg';
  bool _urgent = false;
  bool _initialized = false;
  String? _error;
  bool _submitted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final p = AppStateScope.read(context).products
        .where((p) => p.id == widget.productId)
        .firstOrNull;
    if (p != null) {
      _name.text = p.name;
      _description.text = p.description;
      _amount.text = _number(p.unitAmount);
      _label.text = p.unitLabel;
      _price.text = (p.priceMinor / 100).toStringAsFixed(2);
      _goal.text = _number(p.goalAmount);
      _category = p.categoryId;
      _unit = p.unit;
      _urgent = p.isUrgent;
    }
  }

  String _number(double value) => value == value.truncateToDouble()
      ? value.toInt().toString()
      : value.toString();
  double _parse(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.')) ?? double.nan;
  String? _positiveError(String value, String label) {
    final number = _parse(value);
    if (!number.isFinite) return 'Enter a valid number for $label.';
    if (number <= 0) return '$label must be greater than zero.';
    return null;
  }

  int get _priceMinor {
    final value = _parse(_price.text);
    return value.isFinite && value > 0 ? (value * 100).round() : 0;
  }

  String get _suggestion =>
      '${_amount.text.trim().isEmpty ? '1' : _amount.text.trim()} $_unit${_unit == 'kg'
          ? ' bag'
          : _unit == 'L'
          ? ' bottle'
          : ' pack'}';

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _amount,
      _label,
      _price,
      _goal,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save(Product? old) {
    final state = AppStateScope.read(context);
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (!_form.currentState!.validate()) return;
    try {
      final label = _label.text.trim().isEmpty
          ? _suggestion
          : _label.text.trim();
      final String productId;
      if (old == null) {
        productId = state
            .addNeed(
              shelterId: state.ownerShelterId!,
              name: _name.text,
              categoryId: _category,
              description: _description.text,
              unit: _unit,
              unitAmount: _parse(_amount.text),
              unitLabel: label,
              priceMinor: _priceMinor,
              goalAmount: _parse(_goal.text),
              isUrgent: _urgent,
            )
            .id;
      } else {
        productId = old.id;
        state.updateNeed(
          old.copyWith(
            name: _name.text.trim(),
            categoryId: _category,
            description: _description.text.trim(),
            unit: _unit,
            unitAmount: _parse(_amount.text),
            unitLabel: label,
            priceMinor: _priceMinor,
            goalAmount: _parse(_goal.text),
            isUrgent: _urgent,
          ),
        );
      }
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 3),
          content: const Text('Need saved'),
          action: SnackBarAction(
            label: 'View as supporter',
            onPressed: () => navigator.pushNamed(
              AppRoutes.productDetail,
              arguments: productId,
            ),
          ),
        ),
      );
    } on ArgumentError catch (error) {
      setState(() => _error = '${error.message}');
    }
  }

  Future<void> _delete(Product p) async {
    final state = AppStateScope.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this need?'),
        content: const Text(
          'It will also be removed from support carts and favorites. Past supports will remain in history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete need'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final index = state.products.indexWhere((product) => product.id == p.id);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final removed = state.removeNeed(p.id);
    navigator.pop();
    if (removed == null) return;
    messenger.showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 3),
        content: const Text('Need deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => state.restoreNeed(removed, index: index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final old = state.products
        .where((p) => p.id == widget.productId)
        .firstOrNull;
    final allowed =
        state.isOwnerSignedIn &&
        (widget.productId == null ||
            (old != null && old.shelterId == state.ownerShelterId));
    final text = Theme.of(context).textTheme;
    if (!allowed) {
      return Scaffold(
        appBar: AppBar(),
        body: const SafeArea(
          child: Center(
            child: EmptyState(
              icon: Icons.house_outlined,
              title: 'Need unavailable',
              message: 'Open your shelter dashboard to manage its needs.',
            ),
          ),
        ),
      );
    }
    final fulfilled = old == null ? 0.0 : state.fulfilledAmountOf(old);
    final goal = _parse(_goal.text);
    Widget field(
      String title,
      TextEditingController controller, {
      bool numeric = false,
      int lines = 1,
      bool enabled = true,
      String? hint,
      String? helper,
      String? Function(String?)? validator,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        maxLines: lines,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: title,
          hintText: hint,
          helperText: helper,
          helperMaxLines: 2,
          errorMaxLines: 3,
        ),
        validator: validator,
        onChanged: (_) => setState(() => _error = null),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(old == null ? 'Add a need' : 'Edit need'),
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
            child: Form(
              key: _form,
              autovalidateMode: _submitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  Text('Preview', style: text.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.lgAll,
                      boxShadow: AppShadows.card,
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: AppRadius.mdAll,
                          child: SizedBox.square(
                            dimension: 80,
                            child: AppImage(
                              old?.imagePath ??
                                  NeedValidator.imageForCategory(_category),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _name.text.trim().isEmpty
                                    ? 'Your next shelter need'
                                    : _name.text,
                                style: text.titleMedium,
                              ),
                              Text(
                                '${CurrencyFormatter.formatMinor(_priceMinor)} · ${_label.text.trim().isEmpty ? _suggestion : _label.text}',
                                style: text.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              SupportProgressBar(
                                value: goal.isFinite && goal > 0
                                    ? (fulfilled / goal).clamp(0.0, 1.0)
                                    : 0,
                              ),
                              if (_urgent) const SoftChip(label: 'Urgent'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (old != null) ...[
                    Text(
                      'Already fulfilled: ${CurrencyFormatter.formatAmount(fulfilled, old.unit)}. Keep the goal at or above this amount.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  field(
                    'Name',
                    _name,
                    hint: 'e.g. Dry dog food',
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a need name.'
                        : null,
                  ),
                  field(
                    'Description',
                    _description,
                    lines: 3,
                    hint: 'Why does your shelter need this?',
                  ),
                  Text('Category', style: text.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final category in state.categories)
                        ChoiceChip(
                          label: Text(category.name),
                          selected: _category == category.id,
                          onSelected: (_) =>
                              setState(() => _category = category.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Unit', style: text.titleMedium),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final unit in const ['kg', 'pcs', 'L'])
                        ChoiceChip(
                          label: Text(unit),
                          selected: _unit == unit,
                          onSelected: fulfilled > 0
                              ? null
                              : (_) => setState(() => _unit = unit),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  field(
                    'Unit amount',
                    _amount,
                    numeric: true,
                    enabled: fulfilled == 0,
                    helper: fulfilled > 0
                        ? 'Unit and unit amount cannot change after support is received.'
                        : null,
                    validator: (_) =>
                        _positiveError(_amount.text, 'Unit amount'),
                  ),
                  TextFormField(
                    controller: _label,
                    decoration: InputDecoration(
                      labelText: 'Unit label',
                      hintText: _suggestion,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  field(
                    'Price (₺)',
                    _price,
                    numeric: true,
                    validator: (_) =>
                        _positiveError(_price.text, 'Price') ??
                        (_priceMinor <= 0
                            ? 'Price must be at least ₺0.01.'
                            : null),
                  ),
                  field(
                    'Goal amount',
                    _goal,
                    numeric: true,
                    validator: (_) {
                      final error = _positiveError(_goal.text, 'Goal amount');
                      if (error != null) return error;
                      final goal = _parse(_goal.text);
                      if (goal < fulfilled) {
                        return 'Goal cannot be less than the amount already fulfilled.';
                      }
                      final amount = _parse(_amount.text);
                      if (!amount.isFinite || amount <= 0) return null;
                      final units = goal / amount;
                      if (!units.isFinite ||
                          (units - units.roundToDouble()).abs() > 1e-9) {
                        return 'Goal must be a multiple of the unit amount.';
                      }
                      return null;
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mark urgent'),
                    value: _urgent,
                    onChanged: (v) => setState(() => _urgent = v),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      child: Text(
                        _error!,
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.urgent,
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Save need',
                    onPressed: () => _save(old),
                  ),
                  if (old != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    SecondaryButton(
                      label: 'Delete need',
                      icon: Icons.delete_outline_rounded,
                      onPressed: () => _delete(old),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../models/visit_model.dart';
import '../providers/visit_provider.dart';

import '../widgets/app_illustrations.dart';
import '../widgets/outcome_card.dart';

class AddVisitScreen extends StatefulWidget {
  const AddVisitScreen({super.key});

  @override
  State<AddVisitScreen> createState() => _AddVisitScreenState();
}

class _AddVisitScreenState extends State<AddVisitScreen> {
  final _formKey = GlobalKey<FormState>();

  final _shopController = TextEditingController();
  final _noteController = TextEditingController();

  VisitOutcome? _selectedOutcome;

  String? _outcomeError;

  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();

    super.dispose();
  }

  Future<void> _saveVisit() async {
    final valid = _formKey.currentState!.validate();

    setState(() {
      _outcomeError = _selectedOutcome == null
          ? 'Please select a visit outcome.'
          : null;
    });

    if (!valid || _selectedOutcome == null) {
      return;
    }

    FocusScope.of(context).unfocus();

    try {
      await context.read<VisitProvider>().addVisit(
        shopName: _shopController.text,
        outcome: _selectedOutcome!,
        note: _noteController.text,
      );

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);

      Navigator.pop(context);

      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                width: 35,
                height: 35,

                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(11),
                ),

                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.gold,
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Visit saved successfully!',

                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),

                    SizedBox(height: 3),

                    Text(
                      'Your visit is safe on this device.',

                      style: TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.error,

          content: Text('Unable to save your visit. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.select<VisitProvider, bool>(
      (provider) => provider.isSaving,
    );

    return PopScope(
      canPop: !isSaving,

      child: Scaffold(
        appBar: _buildAppBar(isSaving),

        body: SafeArea(
          bottom: false,

          child: Form(
            key: _formKey,

            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,

              padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),

              children: [
                _buildFormBanner(),

                const SizedBox(height: 26),

                _sectionTitle(
                  number: '01',
                  title: 'Shop details',
                  subtitle: 'Which shop did you visit?',
                  requiredField: true,
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller: _shopController,
                  enabled: !isSaving,

                  textCapitalization: TextCapitalization.words,

                  textInputAction: TextInputAction.next,
                  maxLength: 100,

                  decoration: const InputDecoration(
                    hintText: 'Enter shop name',

                    prefixIcon: Icon(Icons.storefront_outlined),

                    counterText: '',
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the shop name.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 28),

                _sectionTitle(
                  number: '02',
                  title: 'Visit outcome',
                  subtitle: 'How did your visit go?',
                  requiredField: true,
                ),

                const SizedBox(height: 15),

                _buildOutcomeGrid(isSaving),

                if (_outcomeError != null) ...[
                  const SizedBox(height: 9),

                  Text(
                    _outcomeError!,

                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ],

                const SizedBox(height: 28),

                _sectionTitle(
                  number: '03',
                  title: 'Visit notes',
                  subtitle: 'Capture any important details.',
                  requiredField: false,
                ),

                const SizedBox(height: 14),

                _buildNotesField(isSaving),

                const SizedBox(height: 20),

                _offlineProtectionCard(),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),

        bottomNavigationBar: _buildSaveButton(isSaving),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isSaving) {
    return AppBar(
      toolbarHeight: 70,
      leadingWidth: 64,

      leading: Padding(
        padding: const EdgeInsets.only(left: 17),

        child: Center(
          child: Container(
            width: 42,
            height: 42,

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),

              border: Border.all(color: AppColors.border),
            ),

            child: IconButton(
              onPressed: isSaving ? null : () => Navigator.pop(context),

              icon: const Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ),

      title: const Text(
        'New visit',

        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),

      actions: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),

          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(30),
          ),

          child: const Row(
            children: [
              Icon(Icons.shield_outlined, color: AppColors.secondary, size: 15),

              SizedBox(width: 5),

              Text(
                'Offline ready',

                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildFormBanner() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 10, 20),

      decoration: BoxDecoration(
        gradient: AppColors.lightGradient,
        borderRadius: BorderRadius.circular(24),

        border: Border.all(color: AppColors.mintDark),
      ),

      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'MAKE IT COUNT',

                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                    color: AppColors.secondary,
                  ),
                ),

                SizedBox(height: 9),

                Text(
                  'Log a visit',

                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    color: AppColors.primary,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Capture today.\n'
                  'Sync when connected.',

                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const AppIllustration(type: IllustrationType.clipboard, size: 112),
        ],
      ),
    );
  }

  Widget _sectionTitle({
    required String number,
    required String title,
    required String subtitle,
    required bool requiredField,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Container(
          width: 38,
          height: 38,

          decoration: BoxDecoration(
            gradient: AppColors.lightGradient,
            borderRadius: BorderRadius.circular(12),
          ),

          alignment: Alignment.center,

          child: Text(
            number,

            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Wrap(
                spacing: 6,

                crossAxisAlignment: WrapCrossAlignment.center,

                children: [
                  Text(
                    title,

                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  if (requiredField)
                    const Text(
                      '*',

                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else
                    const Text(
                      'Optional',

                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,

                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOutcomeGrid(bool isSaving) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 300 ? 1 : 2;

        final textScale = MediaQuery.textScalerOf(context).scale(1);

        return GridView.builder(
          shrinkWrap: true,

          physics: const NeverScrollableScrollPhysics(),

          itemCount: VisitOutcome.values.length,

          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,

            mainAxisExtent: 126 + (textScale > 1 ? 40 : 0),
          ),

          itemBuilder: (context, index) {
            final outcome = VisitOutcome.values[index];

            return OutcomeCard(
              outcome: outcome,
              selected: _selectedOutcome == outcome,

              onTap: () {
                if (isSaving) return;

                setState(() {
                  _selectedOutcome = outcome;
                  _outcomeError = null;
                });
              },
            );
          },
        );
      },
    );
  }

  Widget _buildNotesField(bool isSaving) {
    return TextFormField(
      controller: _noteController,
      enabled: !isSaving,
      maxLines: 4,
      maxLength: 500,

      textCapitalization: TextCapitalization.sentences,

      decoration: const InputDecoration(
        hintText:
            'What happened during your visit?\n'
            'Add your observations here...',

        alignLabelWithHint: true,
      ),

      buildCounter:
          (context, {required currentLength, required isFocused, maxLength}) {
            return Text(
              '$currentLength / ${maxLength ?? 500}',

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
            );
          },
    );
  }

  Widget _offlineProtectionCard() {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        gradient: AppColors.lightGradient,
        borderRadius: BorderRadius.circular(19),

        border: Border.all(color: AppColors.mintDark),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 45,
            height: 45,

            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),

            child: const Icon(
              Icons.verified_user_outlined,
              color: AppColors.gold,
              size: 25,
            ),
          ),

          const SizedBox(width: 13),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Saved locally. Always.',

                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                SizedBox(height: 6),

                Text(
                  'Your visit is stored on this device '
                  'even without internet. It will sync '
                  'automatically when connectivity returns.',

                  style: TextStyle(
                    fontSize: 11,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(bool isSaving) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        border: const Border(top: BorderSide(color: AppColors.border)),

        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, -5),
          ),
        ],
      ),

      child: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,

                  borderRadius: BorderRadius.circular(18),
                ),

                child: Material(
                  color: Colors.transparent,

                  child: InkWell(
                    onTap: isSaving ? null : _saveVisit,

                    borderRadius: BorderRadius.circular(18),

                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 17,
                      ),

                      child: isSaving
                          ? const Center(
                              child: SizedBox(
                                width: 23,
                                height: 23,

                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : const Row(
                              children: [
                                Icon(
                                  Icons.save_outlined,
                                  color: AppColors.gold,
                                  size: 22,
                                ),

                                SizedBox(width: 12),

                                Expanded(
                                  child: Text(
                                    'Save visit',

                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),

                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              const Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 12,
                    color: AppColors.textSecondary,
                  ),

                  SizedBox(width: 5),

                  Flexible(
                    child: Text(
                      'No internet connection required',

                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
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

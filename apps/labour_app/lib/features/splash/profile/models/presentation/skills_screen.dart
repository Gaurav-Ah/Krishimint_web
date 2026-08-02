import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/custom_textfield.dart';
import '../../../../../core/widgets/primary_button.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/widgets/loading_widget.dart';
import '../widgets/skill_chip.dart';

/// Allows the labourer to view, add, and remove their listed skills.
///
/// NOTE: This screen currently uses local mock state. Once
/// `profile_provider.dart` is available, replace `_loadSkills` and
/// `_saveSkills` with data from `context.read<ProfileProvider>()`.
class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  final _newSkillController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  List<String> _skills = [];

  // NOTE: Replace with actual suggested skills list from backend,
  // if the domain requires a fixed taxonomy of farm labour skills.
  static const List<String> _suggestedSkills = [
    'Harvesting',
    'Irrigation',
    'Sowing',
    'Loading',
    'Ploughing',
    'Weeding',
    'Spraying',
    'Cattle Handling',
  ];

  @override
  void initState() {
    super.initState();
    _loadSkills();
  }

  @override
  void dispose() {
    _newSkillController.dispose();
    super.dispose();
  }

  Future<void> _loadSkills() async {
    setState(() => _isLoading = true);

    // NOTE: Replace with actual ProfileProvider/LabourService call:
    // final skills = await context.read<ProfileProvider>().fetchSkills();
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    setState(() {
      _skills = ['Harvesting', 'Irrigation', 'Sowing', 'Loading'];
      _isLoading = false;
    });
  }

  void _addSkill(String skill) {
    final trimmed = skill.trim();
    if (trimmed.isEmpty || _skills.contains(trimmed)) return;

    setState(() {
      _skills.add(trimmed);
      _newSkillController.clear();
    });
  }

  void _removeSkill(String skill) {
    setState(() => _skills.remove(skill));
  }

  Future<void> _saveSkills() async {
    setState(() => _isSaving = true);

    // NOTE: Replace with actual ProfileProvider/LabourService call:
    // await context.read<ProfileProvider>().updateSkills(_skills);
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Skills updated successfully')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final availableSuggestions =
        _suggestedSkills.where((s) => !_skills.contains(s)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Skills & Expertise', style: AppTextStyles.heading3),
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading skills...')
          : SingleChildScrollView(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Skills', style: AppTextStyles.heading3),
                  SizedBox(height: AppSpacing.sm),
                  _skills.isEmpty
                      ? Text(
                          'No skills added yet',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        )
                      : Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: _skills
                              .map((skill) => SkillChip(
                                    label: skill,
                                    onRemove: () => _removeSkill(skill),
                                  ))
                              .toList(),
                        ),
                  SizedBox(height: AppSpacing.xl),

                  Text('Add a Skill', style: AppTextStyles.heading3),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _newSkillController,
                          hint: 'e.g. Fruit Picking',
                          onChanged: (_) {},
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () => _addSkill(_newSkillController.text),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                          ),
                          child: const Icon(Icons.add_rounded),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xl),

                  if (availableSuggestions.isNotEmpty) ...[
                    Text('Suggested Skills', style: AppTextStyles.heading3),
                    SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: availableSuggestions
                          .map((skill) => SkillChip(
                                label: skill,
                                onTap: () => _addSkill(skill),
                              ))
                          .toList(),
                    ),
                    SizedBox(height: AppSpacing.xl),
                  ],

                  PrimaryButton(
                    label: 'Save Skills',
                    onPressed: _saveSkills,
                    isLoading: _isSaving,
                  ),
                ],
              ),
            ),
    );
  }
}
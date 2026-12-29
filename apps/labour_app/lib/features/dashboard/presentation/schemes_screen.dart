import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/labour_empty_state.dart';
import '../../../core/widgets/labour_loading_state.dart';

class SchemesScreen extends StatefulWidget {
  const SchemesScreen({super.key});

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<_SchemeItem> _allSchemes = [];
  List<_SchemeItem> _filteredSchemes = [];
  String _selectedCategory = 'All';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSchemesData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSchemesData() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/schemes.json');
      final Map<String, dynamic> data = json.decode(jsonString);
      final List rawList = data['schemes'] as List? ?? [];

      final list = rawList.map((e) => _SchemeItem.fromJson(e)).toList();

      if (mounted) {
        setState(() {
          _allSchemes = list;
          _filteredSchemes = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading schemes: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _filterSchemes() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredSchemes = _allSchemes.where((scheme) {
        final matchesQuery = query.isEmpty ||
            scheme.title.toLowerCase().contains(query) ||
            scheme.shortDescription.toLowerCase().contains(query) ||
            scheme.category.toLowerCase().contains(query);

        final matchesCategory = _selectedCategory == 'All' ||
            scheme.category == _selectedCategory;

        return matchesQuery && matchesCategory;
      }).toList();
    });
  }

  List<String> get _categories {
    final cats = _allSchemes.map((s) => s.category).toSet().toList();
    return ['All', ...cats];
  }

  void _showSchemeDetails(_SchemeItem scheme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified_outlined, size: 16, color: Color(0xFF059669)),
                      const SizedBox(width: 6),
                      Text(
                        'VERIFIED GOV.IN SCHEME · DEC 2026',
                        style: AppTextStyles.caption.copyWith(
                          color: const Color(0xFF047857),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  scheme.title,
                  style: AppTextStyles.heading1,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        scheme.category,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Deadline: ${scheme.applicationDeadline}',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const Divider(height: 28),
                Text(
                  'Description',
                  style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  scheme.shortDescription,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                Text(
                  'Eligibility',
                  style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  scheme.eligibility,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                Text(
                  'Benefits',
                  style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  scheme.benefits,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                Text(
                  'Documents Required',
                  style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                ...scheme.documentsRequired.map(
                  (doc) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(doc, style: AppTextStyles.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        centerTitle: true,
        title: const Text('Welfare & Schemes'),
      ),
      body: _isLoading
          ? const LabourLoadingState(message: 'Loading Schemes...')
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadSchemesData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => _filterSchemes(),
                        decoration: InputDecoration(
                          hintText: 'Search worker schemes & benefits...',
                          prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _categories.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          final isSelected = _selectedCategory == cat;
                          return ChoiceChip(
                            label: Text(cat),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                            backgroundColor: Colors.white,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _selectedCategory = cat;
                                  _filterSchemes();
                                });
                              }
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_filteredSchemes.isEmpty)
                      const LabourEmptyState(
                        title: 'No Schemes Found',
                        message: 'Try adjusting your search criteria.',
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _filteredSchemes.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final scheme = _filteredSchemes[index];
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            color: Colors.white,
                            child: InkWell(
                              onTap: () => _showSchemeDetails(scheme),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            scheme.category,
                                            style: AppTextStyles.caption.copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'OFFICIAL',
                                          style: AppTextStyles.caption.copyWith(
                                            color: const Color(0xFF047857),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 9,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      scheme.title,
                                      style: AppTextStyles.heading2,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      scheme.shortDescription,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Deadline: ${scheme.applicationDeadline}',
                                          style: AppTextStyles.caption,
                                        ),
                                        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.primary),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }
}

class _SchemeItem {
  final String id;
  final String title;
  final String category;
  final String shortDescription;
  final String eligibility;
  final String benefits;
  final List<String> documentsRequired;
  final String applicationDeadline;
  final bool isFeatured;
  final String badge;

  const _SchemeItem({
    required this.id,
    required this.title,
    required this.category,
    required this.shortDescription,
    required this.eligibility,
    required this.benefits,
    required this.documentsRequired,
    required this.applicationDeadline,
    required this.isFeatured,
    required this.badge,
  });

  factory _SchemeItem.fromJson(Map<String, dynamic> json) {
    return _SchemeItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? '',
      shortDescription: json['short_description'] ?? '',
      eligibility: json['eligibility'] ?? '',
      benefits: json['benefits'] ?? '',
      documentsRequired: List<String>.from(json['documents_required'] ?? []),
      applicationDeadline: json['application_deadline'] ?? '',
      isFeatured: json['is_featured'] ?? false,
      badge: json['badge'] ?? 'General',
    );
  }
}

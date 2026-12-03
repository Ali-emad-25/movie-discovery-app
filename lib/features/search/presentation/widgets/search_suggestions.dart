import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/features/search/presentation/view_models/search_state.dart';
import 'package:movie_discovery_app/features/search/presentation/widgets/search_empty_state.dart';

class SearchSuggestions extends StatelessWidget {
  final SearchState state;
  final ValueChanged<String> onSelectQuery;

  const SearchSuggestions({
    super.key,
    required this.state,
    required this.onSelectQuery,
  });

  @override
  Widget build(BuildContext context) {
    const popular = [
      'The Odyssey',
      'The Beast',
      'Spider-Man',
      'Dune',
      'Project Hail Mary',
    ];

    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(18.w, 10.h, 18.w, 22.h),
      children: [
        if (state.recentSearches.isNotEmpty) ...[
          _SectionLabel(label: 'search.recent_searches'.tr()),
          SizedBox(height: 17.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 9.h,
            children: state.recentSearches
                .take(4)
                .map(
                  (query) => _SearchChip(
                    label: query,
                    onTap: () => onSelectQuery(query),
                  ),
                )
                .toList(),
          ),
          SizedBox(height: 22.h),
        ],

        _SectionLabel(label: 'search.popular_searches'.tr()),
        SizedBox(height: 17.h),

        Wrap(
          spacing: 6.w,
          runSpacing: 9.h,
          children: popular
              .map(
                (query) => _SearchChip(
                  label: query,
                  onTap: () => onSelectQuery(query),
                ),
              )
              .toList(),
        ),

        SizedBox(height: 108.h),

        SearchEmptyState(
          icon: Icons.search_rounded,
          title: 'search.search_prompt'.tr(),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 10.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: .6,
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SearchChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(10.w, 9.h, 10.w, 9.h),
          child: Text(
            label,
            style: TextStyle(color: colors.onSurface, fontSize: 11.sp),
          ),
        ),
      ),
    );
  }
}

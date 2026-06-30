import 'package:flutter/material.dart';

class SalesHistoryFilterBar extends StatelessWidget {
  final TextEditingController controller;
  final String selectedFilter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onFilterChanged;

  const SalesHistoryFilterBar({
    super.key,
    required this.controller,
    required this.selectedFilter,
    required this.onSearchChanged,
    required this.onFilterChanged,
  });

  static const List<String> filters = [
    'ALL',
    'COMPLETED',
    'CREDIT',
    'REFUNDED',
    'VOIDED',
    'HELD',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        //////////////////////////////////////////////////
        // SEARCH BOX
        //////////////////////////////////////////////////

        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText:
                  'Search receipt, customer, payment...',
              prefixIcon: const Icon(
                Icons.search_rounded,
              ),
              suffixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        controller.clear();
                        onSearchChanged('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Theme.of(context)
                      .primaryColor,
                  width: 2,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        //////////////////////////////////////////////////
        // FILTER CHIPS
        //////////////////////////////////////////////////

        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,

            separatorBuilder: (_, __) =>
                const SizedBox(width: 8),

            itemBuilder: (context, index) {
              final filter = filters[index];

              final isSelected =
                  selectedFilter == filter;

              return ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected)
                      const Padding(
                        padding:
                            EdgeInsets.only(right: 6),
                        child: Icon(
                          Icons.check,
                          size: 16,
                        ),
                      ),
                    Text(filter),
                  ],
                ),

                selected: isSelected,

                onSelected: (_) {
                  onFilterChanged(filter);
                },

                selectedColor:
                    Theme.of(context)
                        .primaryColor
                        .withValues(alpha: 0.15),

                backgroundColor:
                    Colors.white,

                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Theme.of(context)
                          .primaryColor
                      : Colors.black87,
                ),

                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected
                        ? Theme.of(context)
                            .primaryColor
                        : Colors.grey.shade300,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
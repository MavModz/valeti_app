import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:valeti_app/config/theme.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:valeti_app/controllers/property_controller.dart';
import 'package:valeti_app/models/property_model.dart';
import 'package:valeti_app/utils/global_bottom_nav.dart';
import 'package:valeti_app/screens/search_screen.dart';
import 'package:valeti_app/widgets/property_listing_card.dart';
import 'package:valeti_app/screens/property_details_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  String? selectedLotSize; // Track selected lot size globally
  String? selectedCategory; // Track selected category globally

  late final AnimationController _entrance;

  /// `null` means "All". When set, only that category section is shown below.
  String? _homeCategoryFilter;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    )..forward();
    Future.microtask(
      () => Provider.of<PropertyController>(context, listen: false)
        ..loadFilters()
        ..loadProperties(),
    );
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ensure home tab is selected when this screen is active
    if (_selectedIndex != 0) {
      setState(() {
        _selectedIndex = 0;
      });
    }
  }

  void _onTabTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    final nav = Navigator.of(context);
    switch (index) {
      case 1:
        nav.pushNamedAndRemoveUntil('/search', (route) => false);
        break;
      case 2:
        nav.pushNamedAndRemoveUntil('/saved', (route) => false);
        break;
      case 3:
        nav.pushNamedAndRemoveUntil('/notifications', (route) => false);
        break;
      default:
        break;
    }
  }

  Widget _fadeSlide(int index, Widget child) {
    return AnimatedBuilder(
      animation: _entrance,
      builder: (context, _) {
        final delay = index * 0.08;
        final t = ((_entrance.value - delay) / 0.42).clamp(0.0, 1.0);
        final curved = Curves.easeOutCubic.transform(t);
        return Opacity(
          opacity: curved,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - curved)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isPortrait = orientation == Orientation.portrait;
    final controller = Provider.of<PropertyController>(context);
    final lotSizes = controller.propertyForOptions;
    final featuredProperties = controller.properties
        .where((p) => p.featured)
        .toList();
    final categories =
        controller.properties
            .map((p) => p.category.trim())
            .where((c) => c.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final pillLabels = <String>['All', ...categories];

    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      body: Stack(
        children: [
          SafeArea(
            bottom:
                false, // Exclude bottom safe area since we have floating nav
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fadeSlide(
                    0,
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        size.width * 0.06,
                        isPortrait ? size.height * 0.012 : size.height * 0.008,
                        size.width * 0.06,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: isPortrait ? 16 : 12,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Image.asset(
                                        'assets/images/valeti-constructions-logo-black.png',
                                        height: isPortrait ? 44 : 40,
                                        width: isPortrait ? 160 : 200,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SearchScreen(
                                          onBackPressed: () {
                                            setState(() {
                                              _selectedIndex = 0;
                                            });
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.search,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      Navigator.pushNamed(context, '/about'),
                                  icon: Icon(
                                    Icons.info_outline,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                  tooltip: 'About',
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Hey there 👋',
                            style: AppFonts.secondaryText.copyWith(
                              fontSize: isPortrait ? 15 : 14,
                            ),
                          ),
                          SizedBox(height: isPortrait ? 6 : 4),
                          Text(
                            'Welcome',
                            style: AppFonts.heading2.copyWith(
                              fontSize: isPortrait ? 30 : 26,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: isPortrait ? 20 : 16),
                          _HomeCategoryPillsRow(
                            labels: pillLabels,
                            selectedCategory: _homeCategoryFilter,
                            onSelect: (label) {
                              setState(() {
                                if (label == 'All') {
                                  _homeCategoryFilter = null;
                                } else {
                                  _homeCategoryFilter = label;
                                }
                              });
                            },
                          ),
                          SizedBox(height: isPortrait ? 18 : 14),
                          Material(
                            color: AppColors.whiteColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                              side: const BorderSide(
                                color: AppColors.borderColor,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SearchScreen(
                                      onBackPressed: () {
                                        setState(() {
                                          _selectedIndex = 0;
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(999),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: isPortrait ? 15 : 13,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.search,
                                      size: 22,
                                      color: AppColors.textColorSecondary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Search floor plans',
                                        style: AppFonts.bodyText.copyWith(
                                          color: AppColors.textColorSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.north_east,
                                      size: 20,
                                      color: AppColors.textColorPrimary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: isPortrait ? 10 : 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                TextButton(
                                  onPressed: lotSizes.isEmpty
                                      ? null
                                      : () async {
                                          final picked = await _pickFromList(
                                            context: context,
                                            title: 'Lot size',
                                            options: lotSizes,
                                            selected: selectedLotSize,
                                          );
                                          if (picked == null) return;
                                          setState(
                                            () => selectedLotSize = picked,
                                          );
                                          if (!context.mounted) return;
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  SearchScreen(
                                                    initialLotSizeFilter:
                                                        picked,
                                                  ),
                                            ),
                                          );
                                        },
                                  child: Text(
                                    selectedLotSize == null
                                        ? 'Lot size'
                                        : 'Lot: $selectedLotSize',
                                    style: AppFonts.secondaryText.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text('·', style: AppFonts.secondaryText),
                                TextButton(
                                  onPressed: categories.isEmpty
                                      ? null
                                      : () async {
                                          final picked = await _pickFromList(
                                            context: context,
                                            title: 'Category',
                                            options: categories,
                                            selected: selectedCategory,
                                          );
                                          if (picked == null) return;
                                          setState(
                                            () => selectedCategory = picked,
                                          );
                                          if (!context.mounted) return;
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  SearchScreen(
                                                    initialCategoryFilter:
                                                        picked,
                                                  ),
                                            ),
                                          );
                                        },
                                  child: Text(
                                    selectedCategory == null
                                        ? 'Category'
                                        : selectedCategory!,
                                    style: AppFonts.secondaryText.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text('·', style: AppFonts.secondaryText),
                                TextButton(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const SearchScreen(
                                        openFiltersOnStart: true,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'Beds & baths',
                                    style: AppFonts.secondaryText.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Featured Plans — only when viewing all categories
                  if (_homeCategoryFilter == null &&
                      (controller.isLoading || featuredProperties.isNotEmpty))
                    _fadeSlide(
                      1,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: isPortrait
                                  ? size.height * 0.026
                                  : size.height * 0.018,
                              horizontal: size.width * 0.06,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Featured Plans',
                                  style: AppFonts.heading2,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SearchScreen(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'See All',
                                    style: AppFonts.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: isPortrait
                                ? size.height * 0.38
                                : size.height * 0.46,
                            child: controller.isLoading
                                ? SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: size.width * 0.06,
                                    ),
                                    child: Row(
                                      children: List.generate(
                                        isPortrait ? 5 : 7,
                                        (index) => Padding(
                                          padding: EdgeInsets.only(
                                            right: size.width * 0.05,
                                          ),
                                          child: featureCardSkeleton(
                                            width: size.width * 0.72,
                                            height: isPortrait
                                                ? size.height * 0.36
                                                : size.height * 0.44,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : featuredProperties.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: size.width * 0.12,
                                      ),
                                      child: Text(
                                        'No featured plans right now.',
                                        textAlign: TextAlign.center,
                                        style: AppFonts.secondaryText,
                                      ),
                                    ),
                                  )
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: size.width * 0.06,
                                    ),
                                    child: Row(
                                      children: featuredProperties
                                          .take(isPortrait ? 5 : 7)
                                          .map(
                                            (property) => Padding(
                                              padding: EdgeInsets.only(
                                                right: size.width * 0.05,
                                              ),
                                              child: PropertyListingCard(
                                                property: property,
                                                width: size.width * 0.72,
                                                height: isPortrait
                                                    ? size.height * 0.36
                                                    : size.height * 0.44,
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          PropertyDetailsScreen(
                                                            property: property,
                                                          ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  _fadeSlide(
                    2,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildCategorySections(
                        context: context,
                        controller: controller,
                        size: size,
                        isPortrait: isPortrait,
                        onlyCategory: _homeCategoryFilter,
                      ),
                    ),
                  ),
                  // Add bottom padding to account for the floating bottom nav
                  SizedBox(
                    height: isPortrait
                        ? size.height * 0.10
                        : size.height * 0.06,
                  ),
                ],
              ),
            ),
          ),
          // Floating bottom navigation bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlobalBottomNav(
              currentIndex: _selectedIndex,
              onTap: _onTabTapped,
            ),
          ),
        ],
      ),
    );
  }
}

Widget lotSizeCard(String size, bool isSelected, Function(String) onSelect) =>
    _LotSizeCard(size: size, isSelected: isSelected, onSelect: onSelect);

List<Widget> _buildCategorySections({
  required BuildContext context,
  required PropertyController controller,
  required Size size,
  required bool isPortrait,
  String? onlyCategory,
}) {
  final categories =
      controller.properties
          .map((p) => p.category.trim())
          .where((c) => c.isNotEmpty)
          .toSet()
          .toList()
        ..sort();

  if (categories.isEmpty) return const [];

  late final Iterable<String> visibleCategories;
  if (onlyCategory != null && onlyCategory.trim().isNotEmpty) {
    final want = onlyCategory.trim().toLowerCase();
    final match = categories.where((c) => c.toLowerCase() == want);
    if (match.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.06,
            vertical: size.height * 0.04,
          ),
          child: Center(
            child: Text(
              'No plans in this category.',
              textAlign: TextAlign.center,
              style: AppFonts.secondaryText,
            ),
          ),
        ),
      ];
    }
    visibleCategories = match;
  } else {
    const maxSections = 4;
    visibleCategories = categories.length > maxSections
        ? categories.take(maxSections)
        : categories;
  }

  return visibleCategories
      .map(
        (category) => _CategorySection(
          title: category,
          properties: controller.properties
              .where((p) => p.category.toLowerCase() == category.toLowerCase())
              .toList(),
          isLoading: controller.isLoading,
          size: size,
          isPortrait: isPortrait,
          onSeeAll: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SearchScreen(initialCategoryFilter: category),
              ),
            );
          },
          onTapProperty: (property) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PropertyDetailsScreen(property: property),
              ),
            );
          },
        ),
      )
      .toList();
}

class _HomeCategoryPillsRow extends StatelessWidget {
  final List<String> labels;
  final String? selectedCategory;
  final ValueChanged<String> onSelect;

  const _HomeCategoryPillsRow({
    required this.labels,
    required this.selectedCategory,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final label in labels)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _AnimatedFilterPill(
                label: label,
                selected: label == 'All'
                    ? selectedCategory == null
                    : selectedCategory == label,
                onTap: () => onSelect(label),
              ),
            ),
        ],
      ),
    );
  }
}

class _AnimatedFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AnimatedFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? AppColors.primaryColor : const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Text(
              label,
              style: AppFonts.bodyText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: selected
                    ? AppColors.whiteColor
                    : AppColors.textColorPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final String title;
  final List<PropertyModel> properties;
  final bool isLoading;
  final Size size;
  final bool isPortrait;
  final VoidCallback onSeeAll;
  final void Function(PropertyModel property) onTapProperty;

  const _CategorySection({
    required this.title,
    required this.properties,
    required this.isLoading,
    required this.size,
    required this.isPortrait,
    required this.onSeeAll,
    required this.onTapProperty,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            vertical: isPortrait ? size.height * 0.03 : size.height * 0.02,
            horizontal: size.width * 0.06,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppFonts.heading2),
              GestureDetector(
                onTap: onSeeAll,
                child: Text('See All', style: AppFonts.secondaryText),
              ),
            ],
          ),
        ),
        SizedBox(
          height: isPortrait ? size.height * 0.38 : size.height * 0.46,
          child: isLoading
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.06),
                  child: Row(
                    children: List.generate(
                      isPortrait ? 3 : 5,
                      (index) => Padding(
                        padding: EdgeInsets.only(right: size.width * 0.05),
                        child: featureCardSkeleton(
                          width: size.width * 0.72,
                          height: isPortrait
                              ? size.height * 0.36
                              : size.height * 0.44,
                        ),
                      ),
                    ),
                  ),
                )
              : properties.isEmpty
              ? Center(
                  child: Text('No Data Found', style: AppFonts.secondaryText),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.06),
                  child: Row(
                    children: properties
                        .take(isPortrait ? 5 : 7)
                        .map(
                          (property) => Padding(
                            padding: EdgeInsets.only(right: size.width * 0.05),
                            child: PropertyListingCard(
                              property: property,
                              width: size.width * 0.72,
                              height: isPortrait
                                  ? size.height * 0.36
                                  : size.height * 0.44,
                              onTap: () => onTapProperty(property),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
        ),
      ],
    );
  }
}

Future<String?> _pickFromList({
  required BuildContext context,
  required String title,
  required List<String> options,
  String? selected,
}) async {
  if (options.isEmpty) return null;

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) {
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppFonts.heading2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: options.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final opt = options[index];
                  final isSelected =
                      selected != null &&
                      opt.toLowerCase() == selected.toLowerCase();
                  return ListTile(
                    title: Text(opt),
                    trailing: isSelected ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.pop(context, opt),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _LotSizeCard extends StatefulWidget {
  final String size;
  final bool isSelected;
  final Function(String) onSelect;

  const _LotSizeCard({
    required this.size,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  State<_LotSizeCard> createState() => _LotSizeCardState();
}

class _LotSizeCardState extends State<_LotSizeCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onSelect(widget.size);
      },
      child: MouseRegion(
        onEnter: (_) {
          setState(() {
            isHovered = true;
          });
        },
        onExit: (_) {
          setState(() {
            isHovered = false;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? AppColors.primaryColor
                      : isHovered
                      ? AppColors.primaryColor.withValues(alpha: 0.08)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(40),
                  border: widget.isSelected
                      ? Border.all(color: AppColors.primaryColor, width: 2)
                      : isHovered
                      ? Border.all(
                          color: AppColors.primaryColor.withValues(alpha: 0.25),
                          width: 1,
                        )
                      : null,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/svg/icon_17.svg',
                    width: 25,
                    height: 25,
                    colorFilter: widget.isSelected
                        ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                        : null,
                  ),
                ),
              ),
              SizedBox(height: 8),
              Text(
                widget.size,
                style: AppFonts.secondaryText.copyWith(
                  color: widget.isSelected ? AppColors.primaryColor : null,
                  fontWeight: widget.isSelected ? FontWeight.w500 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget featureCardSkeleton({
  double width = 280,
  double height = 180,
}) => Shimmer.fromColors(
  baseColor: Colors.grey[300]!,
  highlightColor: Colors.grey[100]!,
  child: Container(
    width: width,
    height: height,
    decoration: propertyListingCardDecoration(),
    child: LayoutBuilder(
      builder: (context, outer) {
        final H = outer.maxHeight;
        final topH = (H * 70 / 100).floorToDouble();
        final botH = H - topH;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: topH,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(kPropertyListingCardRadius),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: botH,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final maxH = constraints.maxHeight;
                    return ClipRect(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: maxW,
                          height: maxH,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.topLeft,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 14,
                                  width: width * 0.55,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  height: 10,
                                  width: width * 0.4,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      height: 22,
                                      width: 56,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      height: 22,
                                      width: 50,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    ),
  ),
);

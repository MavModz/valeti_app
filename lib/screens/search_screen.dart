import 'package:flutter/material.dart';
import 'package:valeti_app/config/theme.dart';
import 'package:provider/provider.dart';
import 'package:valeti_app/controllers/property_controller.dart';
import 'package:valeti_app/utils/global_bottom_nav.dart';
import 'package:valeti_app/screens/property_details_screen.dart';
import 'package:valeti_app/widgets/property_listing_card.dart';

class SearchScreen extends StatefulWidget {
  final VoidCallback? onBackPressed;
  final String? initialLotSizeFilter;
  final String? initialCategoryFilter;
  final bool openFiltersOnStart;

  const SearchScreen({
    Key? key,
    this.onBackPressed,
    this.initialLotSizeFilter,
    this.initialCategoryFilter,
    this.openFiltersOnStart = false,
  }) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  int _selectedIndex = 1; // Search tab is selected
  final TextEditingController _searchController = TextEditingController();

  // Filter state variables
  String? selectedLotSize;
  String? selectedCategory;
  String? selectedBedrooms;
  String? selectedBathrooms;

  String? selectedArea;

  @override
  void initState() {
    super.initState();
    // Apply initial lot size filter if provided
    if (widget.initialLotSizeFilter != null) {
      selectedLotSize = widget.initialLotSizeFilter;
    }
    if (widget.initialCategoryFilter != null) {
      selectedCategory = widget.initialCategoryFilter;
    }
    // Load properties if not already loaded
    Future.microtask(
      () => Provider.of<PropertyController>(context, listen: false)
        ..loadFilters()
        ..loadProperties(),
    );

    if (widget.openFiltersOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showFilterBottomSheet();
      });
    }
  }

  void _onTabTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    final nav = Navigator.of(context);
    switch (index) {
      case 0:
        nav.pushNamedAndRemoveUntil('/home', (route) => false);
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isPortrait = orientation == Orientation.portrait;
    final controller = Provider.of<PropertyController>(context);

    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // App Bar
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.06,
                    vertical: isPortrait
                        ? size.height * 0.02
                        : size.height * 0.015,
                  ),
                  child: Row(
                    children: [
                      // Back Arrow
                      IconButton(
                        onPressed: () {
                          widget.onBackPressed?.call();
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            '/home',
                            (route) => false,
                          );
                        },
                        icon: Icon(
                          Icons.arrow_back,
                          color: AppColors.textColorPrimary,
                        ),
                      ),

                      // Search Title
                      Expanded(
                        child: Text(
                          'Search',
                          style: AppFonts.heading2,
                          textAlign: TextAlign.center,
                        ),
                      ),

                      // Filter Icon
                      IconButton(
                        onPressed: () {
                          _showFilterBottomSheet();
                        },
                        icon: Icon(
                          Icons.filter_list,
                          color: AppColors.textColorPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Search Bar
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.06,
                    vertical: isPortrait
                        ? size.height * 0.02
                        : size.height * 0.015,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(50.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search Floor Plans',
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.primaryColor,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.05,
                          vertical: isPortrait
                              ? size.height * 0.02
                              : size.height * 0.015,
                        ),
                      ),
                      onChanged: (value) {
                        // Trigger rebuild to filter results based on search query
                        setState(() {
                          // The filtering logic is already implemented in _buildSearchResults
                          // This setState will trigger a rebuild and apply the search filter
                        });
                      },
                    ),
                  ),
                ),

                // Search Results
                Expanded(
                  child: controller.isLoading
                      ? Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                          ),
                        )
                      : _buildSearchResults(controller, size, isPortrait),
                ),
              ],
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

  Widget _buildSearchResults(
    PropertyController controller,
    Size size,
    bool isPortrait,
  ) {
    // Filter properties based on search query and filters
    var filteredProperties = controller.properties.where((property) {
      bool matchesSearch =
          _searchController.text.isEmpty ||
          property.title.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          ) ||
          property.excerpt.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          );

      bool matchesLotSize =
          selectedLotSize == null ||
          property.propertyFor.toLowerCase() == selectedLotSize!.toLowerCase();

      bool matchesCategory =
          selectedCategory == null ||
          property.category.toLowerCase() == selectedCategory!.toLowerCase();

      bool matchesBedrooms =
          selectedBedrooms == null || property.bedrooms == selectedBedrooms;

      bool matchesBathrooms =
          selectedBathrooms == null || property.bathrooms == selectedBathrooms;

      bool matchesArea =
          selectedArea == null ||
          (property.area != null &&
              property.area == double.tryParse(selectedArea!));

      return matchesSearch &&
          matchesLotSize &&
          matchesCategory &&
          matchesBedrooms &&
          matchesBathrooms &&
          matchesArea;
    }).toList();

    if (filteredProperties.isEmpty) {
      final hasFiltersApplied =
          (selectedLotSize != null) ||
          (selectedCategory != null) ||
          (selectedBedrooms != null) ||
          (selectedBathrooms != null) ||
          (selectedArea != null) ||
          _searchController.text.trim().isNotEmpty;
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: isPortrait ? size.width * 0.15 : size.height * 0.12,
              color: Colors.grey[400],
            ),
            SizedBox(
              height: isPortrait ? size.height * 0.02 : size.height * 0.015,
            ),
            Text(
              'No Plans found',
              style: AppFonts.heading2.copyWith(
                color: Colors.grey[600],
                fontSize: isPortrait ? 18 : 16,
              ),
            ),
            SizedBox(
              height: isPortrait ? size.height * 0.01 : size.height * 0.008,
            ),
            Text(
              'Try adjusting your search criteria',
              style: AppFonts.secondaryText.copyWith(
                color: Colors.grey[500],
                fontSize: isPortrait ? 14 : 12,
              ),
            ),
            SizedBox(
              height: isPortrait ? size.height * 0.02 : size.height * 0.015,
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _showFilterBottomSheet,
                  icon: const Icon(Icons.tune),
                  label: const Text('Open filters'),
                ),
                if (hasFiltersApplied)
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        selectedLotSize = null;
                        selectedBedrooms = null;
                        selectedBathrooms = null;
                        selectedCategory = null;
                        selectedArea = null;
                        _searchController.clear();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Clear & try again'),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          // Load more data when user reaches the bottom
          if (controller.hasMoreData && !controller.isLoadingMore) {
            controller.loadMoreProperties();
          }
        }
        return false;
      },
      child: ListView.separated(
        padding: EdgeInsets.only(
          left: size.width * 0.06,
          right: size.width * 0.06,
          top: isPortrait ? size.height * 0.02 : size.height * 0.015,
          bottom: isPortrait ? size.height * 0.12 : size.height * 0.08,
        ),
        itemCount:
            filteredProperties.length + (controller.isLoadingMore ? 1 : 0),
        separatorBuilder: (context, index) =>
            SizedBox(height: isPortrait ? 18 : 14),
        itemBuilder: (context, index) {
          if (index >= filteredProperties.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: size.height * 0.03),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              ),
            );
          }
          final property = filteredProperties[index];
          final cardHeight = isPortrait
              ? size.height * 0.36
              : size.height * 0.42;
          final cardWidth = size.width - size.width * 0.12;
          return PropertyListingCard(
            property: property,
            width: cardWidth,
            height: cardHeight,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      PropertyDetailsScreen(property: property),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) =>
            _buildFilterBottomSheet(setModalState),
      ),
    );
  }

  Widget _buildFilterBottomSheet([StateSetter? setModalState]) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isPortrait = orientation == Orientation.portrait;
    final controller = Provider.of<PropertyController>(context, listen: false);
    final categoryOptions = controller.categoryOptions;
    final lotSizes = controller.propertyForOptions;
    final bedroomOptions = controller.bedroomOptions;
    final bathroomOptions = controller.bathroomOptions;
    final areaOptions = controller.areaOptions;

    return Container(
      height: isPortrait ? size.height * 0.8 : size.height * 0.9,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(
              top: isPortrait ? size.height * 0.015 : size.height * 0.01,
            ),
            width: size.width * 0.1,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(size.width * 0.05),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Plans',
                  style: AppFonts.heading2.copyWith(
                    fontSize: isPortrait ? 20 : 18,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                ),
              ],
            ),
          ),

          // Filter content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Filter
                  if (categoryOptions.isNotEmpty) ...[
                    _buildFilterSection(
                      'Category',
                      categoryOptions,
                      selectedCategory,
                      (value) {
                        setState(() {
                          selectedCategory = selectedCategory == value
                              ? null
                              : value;
                        });
                        setModalState?.call(() {});
                      },
                      size,
                      isPortrait,
                    ),
                    SizedBox(
                      height: isPortrait
                          ? size.height * 0.03
                          : size.height * 0.02,
                    ),
                  ],
                  // Lot Size Filter
                  _buildFilterSection(
                    'Lot Size',
                    lotSizes,
                    selectedLotSize,
                    (value) {
                      setState(() {
                        selectedLotSize = selectedLotSize == value
                            ? null
                            : value;
                      });
                      setModalState?.call(() {}); // Rebuild bottom sheet
                    },
                    size,
                    isPortrait,
                  ),

                  SizedBox(
                    height: isPortrait
                        ? size.height * 0.03
                        : size.height * 0.02,
                  ),

                  // Bedrooms Filter
                  _buildFilterSection(
                    'Bedrooms',
                    bedroomOptions,
                    selectedBedrooms,
                    (value) {
                      setState(() {
                        selectedBedrooms = selectedBedrooms == value
                            ? null
                            : value;
                      });
                      setModalState?.call(() {}); // Rebuild bottom sheet
                    },
                    size,
                    isPortrait,
                  ),

                  SizedBox(
                    height: isPortrait
                        ? size.height * 0.03
                        : size.height * 0.02,
                  ),

                  // Bathrooms Filter
                  _buildFilterSection(
                    'Bathrooms',
                    bathroomOptions,
                    selectedBathrooms,
                    (value) {
                      setState(() {
                        selectedBathrooms = selectedBathrooms == value
                            ? null
                            : value;
                      });
                      setModalState?.call(() {}); // Rebuild bottom sheet
                    },
                    size,
                    isPortrait,
                  ),

                  SizedBox(
                    height: isPortrait
                        ? size.height * 0.03
                        : size.height * 0.02,
                  ),

                  // Area Filter
                  if (areaOptions.isNotEmpty) ...[
                    SizedBox(
                      height: isPortrait
                          ? size.height * 0.03
                          : size.height * 0.02,
                    ),
                    _buildFilterSection(
                      'Area',
                      areaOptions,
                      selectedArea,
                      (value) {
                        setState(() {
                          selectedArea = selectedArea == value ? null : value;
                        });
                        setModalState?.call(() {});
                      },
                      size,
                      isPortrait,
                    ),
                  ],

                  SizedBox(
                    height: isPortrait
                        ? size.height * 0.05
                        : size.height * 0.03,
                  ),
                ],
              ),
            ),
          ),

          // Action buttons
          Padding(
            padding: EdgeInsets.all(size.width * 0.05),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Reset all filters
                      setState(() {
                        selectedLotSize = null;
                        selectedBedrooms = null;
                        selectedBathrooms = null;
                        selectedCategory = null;
                        selectedArea = null;
                      });
                      setModalState?.call(
                        () {},
                      ); // Rebuild bottom sheet to show reset
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.symmetric(
                        vertical: isPortrait
                            ? size.height * 0.02
                            : size.height * 0.015,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: isPortrait ? 16 : 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: size.width * 0.04),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        vertical: isPortrait
                            ? size.height * 0.02
                            : size.height * 0.015,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Apply',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: isPortrait ? 16 : 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(
    String title,
    List<String> options,
    String? selectedValue,
    Function(String) onTap,
    Size size,
    bool isPortrait,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppFonts.heading2.copyWith(
            fontSize: isPortrait ? size.width * 0.04 : size.height * 0.03,
          ),
        ),
        SizedBox(height: isPortrait ? size.height * 0.015 : size.height * 0.01),
        Wrap(
          spacing: size.width * 0.02,
          runSpacing: size.height * 0.01,
          children: options.map((option) {
            bool isSelected = selectedValue == option;
            final displayLabel = title == 'Area' ? '$option sqm' : option;
            return GestureDetector(
              onTap: () => onTap(option),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.04,
                  vertical: isPortrait
                      ? size.height * 0.01
                      : size.height * 0.008,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryColor : Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryColor
                        : Colors.transparent,
                    width: 1,
                  ),
                ),
                child: Text(
                  displayLabel,
                  style: AppFonts.secondaryText.copyWith(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isSelected
                        ? FontWeight.w500
                        : FontWeight.w400,
                    fontSize: isPortrait
                        ? size.width * 0.032
                        : size.height * 0.025,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

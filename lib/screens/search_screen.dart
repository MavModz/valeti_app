import 'package:flutter/material.dart';
import 'package:valeti_app/config/theme.dart';
import 'package:provider/provider.dart';
import 'package:valeti_app/controllers/property_controller.dart';
import 'package:valeti_app/utils/global_bottom_nav.dart';
import 'package:valeti_app/screens/property_details_screen.dart';

class SearchScreen extends StatefulWidget {
  final VoidCallback? onBackPressed;
  final String? initialLotSizeFilter;

  const SearchScreen({Key? key, this.onBackPressed, this.initialLotSizeFilter})
    : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  int _selectedIndex = 1; // Search tab is selected
  final TextEditingController _searchController = TextEditingController();

  // Filter state variables
  String? selectedLotSize;
  String? selectedBedrooms;
  String? selectedBathrooms;
  String? selectedGarages;
  String? selectedDepth;

  // Filter options
  final List<String> lotSizes = [
    '8m Lot',
    '10m Lot',
    '12m Lot',
    '13m Lot',
    '14m Lot',
    '16m Lot',
    '18m Lot',
    '20m Lot',
  ];
  final List<String> bedrooms = ['1', '2', '3', '4', '5+'];
  final List<String> bathrooms = ['1', '1.5', '2', '2.5', '3', '3.5', '4+'];
  final List<String> garages = ['1', '2', '3+'];
  final List<String> depths = [
    '14X28',
    '14X30',
    '16X28',
    '16X30',
    '18X28',
    '18X30',
  ];

  @override
  void initState() {
    super.initState();
    // Apply initial lot size filter if provided
    if (widget.initialLotSizeFilter != null) {
      selectedLotSize = widget.initialLotSizeFilter;
    }
    // Load properties if not already loaded
    Future.microtask(
      () => Provider.of<PropertyController>(
        context,
        listen: false,
      ).loadProperties(),
    );
  }

  void _onTabTapped(int index) {
    setState(() => _selectedIndex = index);
    // Handle navigation to other tabs
    if (index == 0) {
      // Navigate back to home screen
      Navigator.pop(context);
    } else if (index == 2) {
      Navigator.pushReplacementNamed(context, '/notifications');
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
                          if (widget.onBackPressed != null) {
                            widget.onBackPressed!();
                          }
                          Navigator.pop(context);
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
          property.propertyType.any(
            (type) =>
                type.toLowerCase().contains(
                  selectedLotSize!.toLowerCase().replaceAll('m lot', ''),
                ) ||
                type.toLowerCase().contains(
                  selectedLotSize!.toLowerCase().replaceAll('m lot', ' meter'),
                ),
          );

      bool matchesBedrooms =
          selectedBedrooms == null || property.bedrooms == selectedBedrooms;

      bool matchesBathrooms =
          selectedBathrooms == null || property.bathrooms == selectedBathrooms;

      bool matchesGarages =
          selectedGarages == null || property.garages == selectedGarages;

      bool matchesDepth =
          selectedDepth == null || property.depth == selectedDepth;

      return matchesSearch &&
          matchesLotSize &&
          matchesBedrooms &&
          matchesBathrooms &&
          matchesGarages &&
          matchesDepth;
    }).toList();

    if (filteredProperties.isEmpty) {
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
              'No properties found',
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
      child: GridView.builder(
        padding: EdgeInsets.only(
          left: size.width * 0.06,
          right: size.width * 0.06,
          top: isPortrait ? size.height * 0.02 : size.height * 0.015,
          bottom: isPortrait
              ? size.height * 0.12
              : size.height *
                    0.08, // Add extra bottom padding to avoid bottom nav overlap
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isPortrait ? 2 : 3, // More columns in landscape
          childAspectRatio: isPortrait
              ? 0.75
              : 0.85, // Adjust aspect ratio for better display
          mainAxisSpacing: isPortrait
              ? size.height * 0.02
              : size.height * 0.015, // Spacing between rows
          crossAxisSpacing: size.width * 0.04, // Spacing between columns
        ),
        itemCount:
            filteredProperties.length + (controller.isLoadingMore ? 2 : 0),
        itemBuilder: (context, index) {
          // Show loading indicator at the bottom
          if (index >= filteredProperties.length) {
            return Container(
              padding: EdgeInsets.all(size.width * 0.04),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              ),
            );
          }
          final property = filteredProperties[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      PropertyDetailsScreen(property: property),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Property Image
                  Expanded(
                    flex: 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(15),
                      ),
                      child: Image.network(
                        property.image,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey[600],
                              size: isPortrait
                                  ? size.width * 0.1
                                  : size.height * 0.08,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Property Details
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.all(size.width * 0.02),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            property.title,
                            style: AppFonts.heading2.copyWith(
                              fontSize: isPortrait
                                  ? size.width * 0.035
                                  : size.height * 0.025,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: size.height * 0.005),
                          Expanded(
                            child: Text(
                              property.excerpt,
                              style: AppFonts.secondaryText.copyWith(
                                fontSize: isPortrait
                                    ? size.width * 0.028
                                    : size.height * 0.02,
                                color: Colors.grey[600],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(height: size.height * 0.008),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _iconText(
                                Icons.bed,
                                property.bedrooms,
                                size,
                                isPortrait,
                              ),
                              SizedBox(width: size.width * 0.015),
                              _iconText(
                                Icons.bathtub,
                                property.bathrooms,
                                size,
                                isPortrait,
                              ),
                              SizedBox(width: size.width * 0.015),
                              _iconText(
                                Icons.garage,
                                property.garages,
                                size,
                                isPortrait,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _iconText(IconData icon, String value, Size size, bool isPortrait) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: AppColors.textColorPrimary,
          size: isPortrait ? size.width * 0.03 : size.height * 0.025,
        ),
        SizedBox(width: size.width * 0.005),
        Text(
          value,
          style: AppFonts.secondaryText.copyWith(
            color: AppColors.textColorPrimary,
            fontSize: isPortrait ? size.width * 0.025 : size.height * 0.018,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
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
                  'Filter Properties',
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
                    bedrooms,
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
                    bathrooms,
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

                  // Garages Filter
                  _buildFilterSection(
                    'Garages',
                    garages,
                    selectedGarages,
                    (value) {
                      setState(() {
                        selectedGarages = selectedGarages == value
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

                  // Depth Filter
                  _buildFilterSection(
                    'Depth',
                    depths,
                    selectedDepth,
                    (value) {
                      setState(() {
                        selectedDepth = selectedDepth == value ? null : value;
                      });
                      setModalState?.call(() {}); // Rebuild bottom sheet
                    },
                    size,
                    isPortrait,
                  ),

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
                        selectedGarages = null;
                        selectedDepth = null;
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
                        fontSize: isPortrait ? 16 : 14,
                        fontWeight: FontWeight.w600,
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
                        fontSize: isPortrait ? 16 : 14,
                        fontWeight: FontWeight.w600,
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
                  border: isSelected
                      ? Border.all(color: AppColors.primaryColor, width: 1)
                      : null,
                ),
                child: Text(
                  option,
                  style: AppFonts.secondaryText.copyWith(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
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

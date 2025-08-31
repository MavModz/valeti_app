import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:shimmer/shimmer.dart';
import 'package:valeti_app/config/theme.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:valeti_app/controllers/property_controller.dart';
import 'package:valeti_app/utils/global_bottom_nav.dart';
import 'package:valeti_app/screens/search_screen.dart';
import 'package:valeti_app/screens/property_details_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String? selectedLotSize; // Track selected lot size globally

  // List of lot sizes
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

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => Provider.of<PropertyController>(
        context,
        listen: false,
      ).loadProperties(),
    );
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
    setState(() => _selectedIndex = index);
    // Handle navigation to different tabs
    if (index == 1) {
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
    } else if (index == 2) {
      Navigator.pushNamed(context, '/notifications');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isPortrait = orientation == Orientation.portrait;
    final controller = Provider.of<PropertyController>(context);
    final featuredProperties = controller.properties
        .where((p) => p.featured)
        .toList();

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
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: size.width * 0.06,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.asset(
                            'assets/images/valeti-full-logo.png',
                            width: size.width * 0.4,
                            height: isPortrait
                                ? size.height * 0.12
                                : size.height * 0.18,
                            fit: BoxFit.contain,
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
                      ],
                    ),
                  ),
                  ClipPath(
                    clipper: InverseCurveClipper(),
                    child: Container(
                      width: double.infinity,
                      color: AppColors.primaryColor,
                      padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.06,
                        vertical: isPortrait
                            ? size.height * 0.08
                            : size.height * 0.04,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Innovative Designs, Quality Construction',
                            style: AppFonts.heading1,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: isPortrait
                                ? size.height * 0.025
                                : size.height * 0.04,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(50.0),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.01),
                                  spreadRadius: 1,
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                            child: GestureDetector(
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
                              child: TextField(
                                enabled:
                                    false, // Disable text input to make it read-only
                                decoration: InputDecoration(
                                  icon: Padding(
                                    padding: EdgeInsets.only(
                                      left: size.width * 0.03,
                                    ),
                                    child: Icon(
                                      Icons.search,
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                  hintText: 'Search Floor Plans',
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.06,
                          vertical: isPortrait
                              ? size.height * 0.03
                              : size.height * 0.02,
                        ),
                        child: SizedBox(
                          height: isPortrait
                              ? size.height * 0.13
                              : size.height * 0.22,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) => lotSizeCard(
                              lotSizes[index],
                              selectedLotSize == lotSizes[index],
                              (size) {
                                setState(() {
                                  selectedLotSize = size;
                                });
                              },
                            ),
                            separatorBuilder: (context, _) =>
                                SizedBox(width: size.width * 0.03),
                            itemCount: lotSizes.length,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Featured Plans Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: isPortrait
                              ? size.height * 0.03
                              : size.height * 0.02,
                          horizontal: size.width * 0.06,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Featured Plans', style: AppFonts.heading2),
                            GestureDetector(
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
                                      // No initial filter for featured plans
                                    ),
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
                            ? size.height * 0.22
                            : size.height * 0.35,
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
                                        right: size.width * 0.03,
                                      ),
                                      child: featureCardSkeleton(
                                        width: size.width * 0.7,
                                        height: isPortrait
                                            ? size.height * 0.20
                                            : size.height * 0.32,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : featuredProperties.isEmpty
                            ? Center(
                                child: Text(
                                  'No Data Found',
                                  style: AppFonts.secondaryText,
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
                                            right: size.width * 0.03,
                                          ),
                                          child: GestureDetector(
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
                                            child: featureCard(
                                              imagePath: property.image,
                                              title: property.title,
                                              bedrooms: property.bedrooms,
                                              bathrooms: property.bathrooms,
                                              garages: property.garages,
                                              width: size.width * 0.7,
                                              height: isPortrait
                                                  ? size.height * 0.20
                                                  : size.height * 0.32,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                      ),
                    ],
                  ),
                  // 8 Meter Lot Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: isPortrait
                              ? size.height * 0.03
                              : size.height * 0.02,
                          horizontal: size.width * 0.06,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('8 Meter Lot', style: AppFonts.heading2),
                            GestureDetector(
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
                                      initialLotSizeFilter: '8m Lot',
                                    ),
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
                            ? size.height * 0.22
                            : size.height * 0.35,
                        child: controller.isLoading
                            ? SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.06,
                                ),
                                child: Row(
                                  children: List.generate(
                                    isPortrait ? 3 : 5,
                                    (index) => Padding(
                                      padding: EdgeInsets.only(
                                        right: size.width * 0.03,
                                      ),
                                      child: featureCardSkeleton(
                                        width: size.width * 0.7,
                                        height: isPortrait
                                            ? size.height * 0.20
                                            : size.height * 0.32,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : controller.properties
                                  .where(
                                    (p) => p.propertyType.any(
                                      (type) =>
                                          type.toLowerCase().contains('8') ||
                                          type.toLowerCase().contains(
                                            '8 meter',
                                          ),
                                    ),
                                  )
                                  .isEmpty
                            ? Center(
                                child: Text(
                                  'No Data Found',
                                  style: AppFonts.secondaryText,
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.06,
                                ),
                                child: Row(
                                  children: controller.properties
                                      .where(
                                        (p) => p.propertyType.any(
                                          (type) =>
                                              type.toLowerCase().contains(
                                                '8',
                                              ) ||
                                              type.toLowerCase().contains(
                                                '8 meter',
                                              ),
                                        ),
                                      )
                                      .take(isPortrait ? 5 : 7)
                                      .map(
                                        (property) => Padding(
                                          padding: EdgeInsets.only(
                                            right: size.width * 0.03,
                                          ),
                                          child: GestureDetector(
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
                                            child: featureCard(
                                              imagePath: property.image,
                                              title: property.title,
                                              bedrooms: property.bedrooms,
                                              bathrooms: property.bathrooms,
                                              garages: property.garages,
                                              width: size.width * 0.7,
                                              height: isPortrait
                                                  ? size.height * 0.20
                                                  : size.height * 0.32,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                      ),
                    ],
                  ),
                  // 10 Meter Lot Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: isPortrait
                              ? size.height * 0.03
                              : size.height * 0.02,
                          horizontal: size.width * 0.06,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('10 Meter Lot', style: AppFonts.heading2),
                            GestureDetector(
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
                                      initialLotSizeFilter: '10m Lot',
                                    ),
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
                            ? size.height * 0.22
                            : size.height * 0.35,
                        child: controller.isLoading
                            ? SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.06,
                                ),
                                child: Row(
                                  children: List.generate(
                                    isPortrait ? 3 : 5,
                                    (index) => Padding(
                                      padding: EdgeInsets.only(
                                        right: size.width * 0.03,
                                      ),
                                      child: featureCardSkeleton(
                                        width: size.width * 0.7,
                                        height: isPortrait
                                            ? size.height * 0.20
                                            : size.height * 0.32,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : controller.properties
                                  .where(
                                    (p) => p.propertyType.any(
                                      (type) =>
                                          type.toLowerCase().contains('10') ||
                                          type.toLowerCase().contains(
                                            '10 meter',
                                          ),
                                    ),
                                  )
                                  .isEmpty
                            ? Center(
                                child: Text(
                                  'No Data Found',
                                  style: AppFonts.secondaryText,
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.06,
                                ),
                                child: Row(
                                  children: controller.properties
                                      .where(
                                        (p) => p.propertyType.any(
                                          (type) =>
                                              type.toLowerCase().contains(
                                                '10',
                                              ) ||
                                              type.toLowerCase().contains(
                                                '10 meter',
                                              ),
                                        ),
                                      )
                                      .take(isPortrait ? 5 : 7)
                                      .map(
                                        (property) => Padding(
                                          padding: EdgeInsets.only(
                                            right: size.width * 0.03,
                                          ),
                                          child: GestureDetector(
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
                                            child: featureCard(
                                              imagePath: property.image,
                                              title: property.title,
                                              bedrooms: property.bedrooms,
                                              bathrooms: property.bathrooms,
                                              garages: property.garages,
                                              width: size.width * 0.7,
                                              height: isPortrait
                                                  ? size.height * 0.20
                                                  : size.height * 0.32,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                      ),
                    ],
                  ),
                  // 12 Meter Lot Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: isPortrait
                              ? size.height * 0.03
                              : size.height * 0.02,
                          horizontal: size.width * 0.06,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('12 Meter Lot', style: AppFonts.heading2),
                            GestureDetector(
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
                                      initialLotSizeFilter: '12m Lot',
                                    ),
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
                            ? size.height * 0.22
                            : size.height * 0.35,
                        child: controller.isLoading
                            ? SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.06,
                                ),
                                child: Row(
                                  children: List.generate(
                                    isPortrait ? 3 : 5,
                                    (index) => Padding(
                                      padding: EdgeInsets.only(
                                        right: size.width * 0.03,
                                      ),
                                      child: featureCardSkeleton(
                                        width: size.width * 0.7,
                                        height: isPortrait
                                            ? size.height * 0.20
                                            : size.height * 0.32,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : controller.properties
                                  .where(
                                    (p) => p.propertyType.any(
                                      (type) =>
                                          type.toLowerCase().contains('12') ||
                                          type.toLowerCase().contains(
                                            '12 meter',
                                          ),
                                    ),
                                  )
                                  .isEmpty
                            ? Center(
                                child: Text(
                                  'No Data Found',
                                  style: AppFonts.secondaryText,
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.06,
                                ),
                                child: Row(
                                  children: controller.properties
                                      .where(
                                        (p) => p.propertyType.any(
                                          (type) =>
                                              type.toLowerCase().contains(
                                                '12',
                                              ) ||
                                              type.toLowerCase().contains(
                                                '12 meter',
                                              ),
                                        ),
                                      )
                                      .take(isPortrait ? 5 : 7)
                                      .map(
                                        (property) => Padding(
                                          padding: EdgeInsets.only(
                                            right: size.width * 0.03,
                                          ),
                                          child: GestureDetector(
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
                                            child: featureCard(
                                              imagePath: property.image,
                                              title: property.title,
                                              bedrooms: property.bedrooms,
                                              bathrooms: property.bathrooms,
                                              garages: property.garages,
                                              width: size.width * 0.7,
                                              height: isPortrait
                                                  ? size.height * 0.20
                                                  : size.height * 0.32,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                      ),
                    ],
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

class InverseCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    // 🔹 Curve depth as 15% of the height (adjust as needed)
    final curveDepth = size.height * 0.2;

    // 🔹 Start from top-left
    path.moveTo(0, 0);

    // 🔹 Top inverse curve (concave downward)
    path.quadraticBezierTo(size.width / 2, curveDepth, size.width, 0);

    // 🔹 Right edge down to bottom
    path.lineTo(size.width, size.height);

    // 🔹 Bottom inverse curve (concave upward)
    path.quadraticBezierTo(
      size.width / 2,
      size.height - curveDepth,
      0,
      size.height,
    );

    // 🔹 Close the path
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

Widget lotSizeCard(String size, bool isSelected, Function(String) onSelect) =>
    _LotSizeCard(size: size, isSelected: isSelected, onSelect: onSelect);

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
                      ? AppColors.primaryColor.withOpacity(0.1)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(40),
                  border: widget.isSelected
                      ? Border.all(color: AppColors.primaryColor, width: 2)
                      : isHovered
                      ? Border.all(
                          color: AppColors.primaryColor.withOpacity(0.3),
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
                  fontWeight: widget.isSelected ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget featureCard({
  required String imagePath,
  required String title,
  required String bedrooms,
  required String bathrooms,
  required String garages,
  double width = 280,
  double height = 180,
}) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    boxShadow: [
      BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
    ],
  ),
  child: Stack(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.network(
          imagePath,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
      Positioned(
        left: 16,
        right: 16,
        bottom: 12,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.white.withOpacity(0.15),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(
                    color: AppColors.whiteColor,
                    fontSize: 14,
                    fontFamily: AppFonts.primaryFont
                  )),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      _iconText(Icons.bed, bedrooms),
                      SizedBox(width: 12),
                      _iconText(Icons.bathtub, bathrooms),
                      SizedBox(width: 12),
                      _iconText(Icons.garage, garages),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  ),
);

Widget _iconText(IconData icon, String value) {
  return Row(
    children: [
      Icon(icon, color: AppColors.textColorPrimary, size: 16),
      SizedBox(width: 4),
      Text(
        value,
        style: AppFonts.secondaryText.copyWith(
          color: AppColors.textColorPrimary,
        ),
      ),
    ],
  );
}

Widget featureCardSkeleton({double width = 280, double height = 180}) =>
    Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );

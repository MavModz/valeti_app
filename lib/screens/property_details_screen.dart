import 'package:flutter/material.dart';
import 'package:valeti_app/models/property_model.dart';
import 'package:valeti_app/utils/area_display.dart';
import 'package:valeti_app/config/theme.dart';
import 'package:valeti_app/api/urls.dart';
import 'package:valeti_app/services/property_service.dart';
import 'package:valeti_app/widgets/fullscreen_image_gallery.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PropertyDetailsScreen extends StatefulWidget {
  final PropertyModel property;
  const PropertyDetailsScreen({Key? key, required this.property})
    : super(key: key);

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  final propertyService _service = propertyService();
  PropertyModel? _detailedProperty;
  bool _loadingDetails = true;

  final PageController _propertyImagePageController = PageController();
  int _propertyImagePageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  @override
  void dispose() {
    _propertyImagePageController.dispose();
    super.dispose();
  }

  Future<void> _loadDetails() async {
    try {
      final response = await _service.fetchPropertyDetails(widget.property.id);
      final data = (response?['data'] as Map?)?.cast<String, dynamic>() ?? {};
      final propertyJson =
          (data['property'] as Map?)?.cast<String, dynamic>() ?? {};

      if (propertyJson.isNotEmpty) {
        _detailedProperty = PropertyModel.fromJson(propertyJson);
      }
    } catch (_) {
      // fall back to passed-in model
    } finally {
      if (mounted) {
        setState(() => _loadingDetails = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isPortrait = orientation == Orientation.portrait;
    final property = _detailedProperty ?? widget.property;
    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      body: SafeArea(
        child: Column(
          children: [
            // AppBar
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.04,
                vertical: isPortrait ? size.height * 0.01 : size.height * 0.008,
              ),
              child: Row(
                children: [
                  // Back Arrow
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                      size: isPortrait ? size.width * 0.07 : size.height * 0.06,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  // Title (centered, ellipsis)
                  Expanded(
                    child: Text(
                      property.title,
                      style: AppFonts.heading2.copyWith(
                        fontSize: isPortrait
                            ? size.width * 0.045
                            : size.height * 0.035,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  // Search Icon
                  IconButton(
                    icon: Icon(
                      Icons.search,
                      color: Colors.black,
                      size: isPortrait ? size.width * 0.07 : size.height * 0.06,
                    ),
                    onPressed: () {
                      // TODO: Implement search navigation if needed
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Image gallery (swipe, thumbnails, tap to fullscreen + zoom)
                    _buildPropertyImageGallery(
                      context,
                      property,
                      size,
                      isPortrait,
                    ),
                    // Details
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.06,
                        vertical: isPortrait
                            ? size.height * 0.025
                            : size.height * 0.018,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryColor,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Title
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      property.title,
                                      style: AppFonts.heading2.copyWith(
                                        fontSize: isPortrait
                                            ? size.width * 0.045
                                            : size.height * 0.035,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: isPortrait
                                ? size.height * 0.02
                                : size.height * 0.015,
                          ),
                          // Volume Pack (attributes as chips)
                          Text(
                            'Details of the Plan',
                            style: AppFonts.heading2.copyWith(
                              fontSize: isPortrait
                                  ? size.width * 0.04
                                  : size.height * 0.03,
                            ),
                          ),
                          SizedBox(
                            height: isPortrait
                                ? size.height * 0.015
                                : size.height * 0.01,
                          ),
                          Wrap(
                            spacing: size.width * 0.03,
                            runSpacing: size.height * 0.01,
                            children: [
                              if (property.propertyType.isNotEmpty)
                                _chip(
                                  property.propertyType.join(', '),
                                  true,
                                  size,
                                  isPortrait,
                                ),
                              _chip(
                                '${property.bedrooms} Bed',
                                false,
                                size,
                                isPortrait,
                              ),
                              _chip(
                                '${property.bathrooms} Bath',
                                false,
                                size,
                                isPortrait,
                              ),
                              if (property.garages.isNotEmpty &&
                                  property.garages != '0')
                                _chip(
                                  '${property.garages} Garage',
                                  false,
                                  size,
                                  isPortrait,
                                ),
                              if (property.area != null)
                                _chip(
                                  formatAreaWithUnit(
                                    property.area!,
                                    property.areaUnit,
                                    fallbackUnit: 'sqm',
                                  ),
                                  false,
                                  size,
                                  isPortrait,
                                ),
                              if (property.depth.isNotEmpty)
                                _chip(
                                  'Depth: ${property.depth}',
                                  false,
                                  size,
                                  isPortrait,
                                ),
                            ],
                          ),
                          SizedBox(
                            height: isPortrait
                                ? size.height * 0.02
                                : size.height * 0.015,
                          ),

                          PlanDetailsFloorPlanSection(
                            property: property,
                            isLoading: _loadingDetails,
                          ),

                          SizedBox(
                            height: isPortrait
                                ? size.height * 0.02
                                : size.height * 0.015,
                          ),
                          // Description
                          Text(
                            'Description',
                            style: AppFonts.heading2.copyWith(
                              fontSize: isPortrait
                                  ? size.width * 0.04
                                  : size.height * 0.03,
                            ),
                          ),
                          SizedBox(
                            height: isPortrait
                                ? size.height * 0.01
                                : size.height * 0.008,
                          ),
                          Text(
                            property.excerpt.isNotEmpty
                                ? property.excerpt
                                : 'No description available.',
                            style: AppFonts.secondaryText.copyWith(
                              fontSize: isPortrait
                                  ? size.width * 0.032
                                  : size.height * 0.025,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Enquire Now Button
            Padding(
              padding: EdgeInsets.all(size.width * 0.06),
              child: SizedBox(
                width: double.infinity,
                height: isPortrait ? size.height * 0.07 : size.height * 0.12,
                child: ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => _EnquiryDialog(property: property),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text(
                    'Enquire Now',
                    style: AppFonts.heading2.copyWith(
                      color: Colors.white,
                      fontSize: isPortrait
                          ? size.width * 0.045
                          : size.height * 0.035,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyImageGallery(
    BuildContext context,
    PropertyModel property,
    Size size,
    bool isPortrait,
  ) {
    final urls = property.allImageUrls;
    final h = isPortrait ? size.height * 0.25 : size.height * 0.45;
    final w = size.width * 0.85;

    if (urls.isEmpty) {
      return Container(
        margin: EdgeInsets.symmetric(
          vertical: isPortrait ? size.height * 0.01 : size.height * 0.008,
        ),
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: AppColors.secondaryColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Icons.image,
          size: isPortrait ? size.width * 0.12 : size.height * 0.09,
          color: Colors.grey[500],
        ),
      );
    }

    void openFullscreen(int index) {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (context) => FullscreenImageGallery(
            urls: urls,
            initialIndex: index,
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          margin: EdgeInsets.symmetric(
            vertical: isPortrait ? size.height * 0.01 : size.height * 0.008,
          ),
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: AppColors.secondaryColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  controller: _propertyImagePageController,
                  onPageChanged: (i) =>
                      setState(() => _propertyImagePageIndex = i),
                  itemCount: urls.length,
                  itemBuilder: (context, i) {
                    final tile = GestureDetector(
                      onTap: () => openFullscreen(i),
                      behavior: HitTestBehavior.opaque,
                      child: Image.network(
                        urls[i],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.broken_image,
                          size: isPortrait
                              ? size.width * 0.12
                              : size.height * 0.09,
                          color: Colors.grey[500],
                        ),
                      ),
                    );
                    if (i == 0) {
                      return Hero(
                        tag: propertyImageHeroTag(property),
                        transitionOnUserGestures: true,
                        child: Material(
                          color: Colors.transparent,
                          child: tile,
                        ),
                      );
                    }
                    return Material(
                      color: Colors.transparent,
                      child: tile,
                    );
                  },
                ),
                if (urls.length > 1)
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(urls.length, (i) {
                        final active = i == _propertyImagePageIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 8 : 6,
                          height: active ? 8 : 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: active
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.55),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (urls.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.075),
              itemCount: urls.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final selected = i == _propertyImagePageIndex;
                return GestureDetector(
                  onTap: () {
                    _propertyImagePageController.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                    );
                  },
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected
                            ? AppColors.primaryColor
                            : AppColors.borderColor,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.network(
                      urls[i],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.broken_image,
                        size: 24,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _chip(String label, bool selected, Size size, bool isPortrait) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.width * 0.04,
        vertical: isPortrait ? size.height * 0.012 : size.height * 0.01,
      ),
      decoration: BoxDecoration(
        color: selected ? AppColors.primaryColor : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected ? AppColors.primaryColor : AppColors.borderColor,
        ),
      ),
      child: Text(
        label,
        style: AppFonts.secondaryText.copyWith(
          color: selected ? Colors.white : Colors.black,
          fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
          fontSize: isPortrait ? size.width * 0.032 : size.height * 0.025,
        ),
      ),
    );
  }
}

class PlanDetailsFloorPlanSection extends StatefulWidget {
  final PropertyModel property;
  final bool isLoading;

  const PlanDetailsFloorPlanSection({
    Key? key,
    required this.property,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<PlanDetailsFloorPlanSection> createState() =>
      _PlanDetailsFloorPlanSectionState();
}

class _PlanDetailsFloorPlanSectionState extends State<PlanDetailsFloorPlanSection> {
  int selectedPlanIndex = 0;
  int selectedVariantIndex = 0;
  bool isFlipped = false;

  @override
  Widget build(BuildContext context) {
    final property = widget.property;
    final floorPlans = property.floorPlans;

    if (widget.isLoading && floorPlans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: CircularProgressIndicator(color: AppColors.primaryColor),
        ),
      );
    }

    if (floorPlans.isEmpty) {
      return Text(
        'No floor plan drawings are available for this listing yet.',
        style: AppFonts.secondaryText.copyWith(color: Colors.grey[700]),
      );
    }

    if (selectedPlanIndex >= floorPlans.length) selectedPlanIndex = 0;
    final currentPlan = floorPlans[selectedPlanIndex];
    final variants = _buildVariants(currentPlan);
    if (selectedVariantIndex >= variants.length) selectedVariantIndex = 0;
    final currentVariant = variants[selectedVariantIndex];
    final hasFlip = (currentVariant.flipImageUrl ?? '').trim().isNotEmpty;
    final displayedUrl =
        (isFlipped && hasFlip) ? currentVariant.flipImageUrl! : currentVariant.url;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Floor plan', style: AppFonts.heading2),
        const SizedBox(height: 8),

        if (floorPlans.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(floorPlans.length, (i) {
                final p = floorPlans[i];
                final label = p.caption.isNotEmpty ? p.caption : p.name;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label.isEmpty ? 'Plan ${i + 1}' : label),
                    selected: selectedPlanIndex == i,
                    onSelected: (_) {
                      setState(() {
                        selectedPlanIndex = i;
                        selectedVariantIndex = 0;
                        isFlipped = false;
                      });
                    },
                  ),
                );
              }),
            ),
          ),

        const SizedBox(height: 12),

        GestureDetector(
          onTap: () => _openViewer(context, displayedUrl, currentVariant.caption),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              color: Colors.white,
              height: 280,
              width: double.infinity,
              child: Image.network(
                displayedUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Center(
                  child: Icon(Icons.broken_image, color: Colors.grey[500]),
                ),
              ),
            ),
          ),
        ),

        if (currentVariant.caption.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            currentVariant.caption,
            style: AppFonts.secondaryText.copyWith(color: Colors.grey[700]),
          ),
        ],

        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: () =>
                  _openViewer(context, displayedUrl, currentVariant.caption),
              icon: const Icon(Icons.fullscreen),
              label: const Text('Enlarge floorplan'),
            ),
            if (hasFlip)
              ElevatedButton.icon(
                onPressed: () => setState(() => isFlipped = !isFlipped),
                icon: const Icon(Icons.repeat),
                label: Text(isFlipped ? 'Show original' : 'Flip floorplan'),
              ),
          ],
        ),

        if (variants.length > 1) ...[
          const SizedBox(height: 18),
          Text('Design options', style: AppFonts.heading2),
          const SizedBox(height: 6),
          Text(
            'Select a variant to view its floorplan.',
            style: AppFonts.secondaryText.copyWith(color: Colors.grey[700]),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3.2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: variants.length,
            itemBuilder: (context, i) {
              final v = variants[i];
              final selected = i == selectedVariantIndex;
              final label = v.caption.isNotEmpty ? v.caption : v.name;
              return InkWell(
                onTap: () {
                  setState(() {
                    selectedVariantIndex = i;
                    isFlipped = false;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? AppColors.primaryColor
                          : Colors.grey.withOpacity(0.25),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 18,
                        color: selected ? Colors.white : Colors.grey[700],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          label.isEmpty ? 'Option ${i + 1}' : label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.secondaryText.copyWith(
                            color: selected ? Colors.white : Colors.black,
                            fontWeight:
                                selected ? FontWeight.w500 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],

        const SizedBox(height: 18),
        _PlanSidebarCard(property: property),
      ],
    );
  }

  List<_Variant> _buildVariants(FloorPlanModel plan) {
    return [
      _Variant(
        name: plan.name,
        url: plan.url,
        caption: plan.caption,
        flipImageUrl: plan.flipImageUrl,
      ),
      ...plan.subPlans.map(
        (sp) => _Variant(
          name: sp.name,
          url: sp.url,
          caption: sp.caption,
          flipImageUrl: sp.flipImageUrl,
        ),
      ),
    ].where((v) => v.url.trim().isNotEmpty).toList();
  }

  Future<void> _openViewer(BuildContext context, String url, String caption) async {
    if (url.trim().isEmpty) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FloorPlanViewerPage(url: url, caption: caption),
      ),
    );
  }
}

class _Variant {
  final String name;
  final String url;
  final String caption;
  final String? flipImageUrl;

  const _Variant({
    required this.name,
    required this.url,
    required this.caption,
    this.flipImageUrl,
  });
}

class _PlanSidebarCard extends StatelessWidget {
  final PropertyModel property;

  const _PlanSidebarCard({required this.property});

  @override
  Widget build(BuildContext context) {
    final stats = <_StatItem>[
      _StatItem(icon: Icons.bed, label: property.bedrooms),
      _StatItem(icon: Icons.bathtub, label: property.bathrooms),
      if (property.garages.isNotEmpty && property.garages != '0')
        _StatItem(icon: Icons.garage, label: property.garages),
      if (property.area != null)
        _StatItem(
          icon: Icons.square_foot,
          label: formatAreaWithUnit(
            property.area!,
            property.areaUnit,
            fallbackUnit: 'sqm',
          ),
        ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(property.title, style: AppFonts.heading2),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: stats
                .map(
                  (s) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(s.icon, size: 16, color: Colors.grey[800]),
                        const SizedBox(width: 6),
                        Text(
                          s.label,
                          style: AppFonts.secondaryText.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          if (property.specifications != null &&
              property.specifications!.isNotEmpty) ...[
            Text('Specifications', style: AppFonts.heading2),
            const SizedBox(height: 8),
            ...property.specifications!.entries.map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _humanizeKey(e.key),
                        style: AppFonts.secondaryText.copyWith(
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      e.value.toString(),
                      style: AppFonts.secondaryText.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (property.roomDimensions != null &&
              property.roomDimensions!.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: Text('Room dimensions', style: AppFonts.heading2),
              children: property.roomDimensions!
                  .map(
                    (rd) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        rd.toString(),
                        style: AppFonts.secondaryText,
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  String _humanizeKey(String key) {
    final s = key.replaceAll('_', ' ').trim();
    if (s.isEmpty) return key;
    return s[0].toUpperCase() + s.substring(1);
  }
}

class _StatItem {
  final IconData icon;
  final String label;

  const _StatItem({required this.icon, required this.label});
}

class _FloorPlanViewerPage extends StatelessWidget {
  final String url;
  final String caption;

  const _FloorPlanViewerPage({required this.url, required this.caption});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Floor plan'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          if (caption.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(caption, style: AppFonts.secondaryText),
            ),
          Expanded(
            child: InteractiveViewer(
              minScale: 0.6,
              maxScale: 5,
              child: Center(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Center(
                    child: Icon(Icons.broken_image, color: Colors.grey[500]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnquiryDialog extends StatefulWidget {
  final PropertyModel property;
  const _EnquiryDialog({required this.property});

  @override
  State<_EnquiryDialog> createState() => _EnquiryDialogState();
}

class _EnquiryDialogState extends State<_EnquiryDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _loading = false;
  String? _resultMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  /// Same shareable URL as the marketing site, e.g.
  /// `https://valeti.com.au/property-details.html?id=...`
  String _planUrl() {
    var id = widget.property.id.trim();
    if (id.isEmpty) {
      id = (widget.property.rawId ?? '').trim();
    }
    if (id.isEmpty) {
      return ApiUrls.publicSiteOrigin;
    }
    final base = Uri.parse(ApiUrls.publicSiteOrigin);
    return base
        .replace(
          path: '/property-details.html',
          queryParameters: {'id': id},
        )
        .toString();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isPortrait = orientation == Orientation.portrait;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: EdgeInsets.all(size.width * 0.05),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Enquiry',
                    style: AppFonts.heading2.copyWith(
                      fontSize: isPortrait
                          ? size.width * 0.045
                          : size.height * 0.035,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      size: isPortrait
                          ? size.width * 0.06
                          : size.height * 0.045,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(
                height: isPortrait ? size.height * 0.015 : size.height * 0.01,
              ),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Name',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.04,
                          vertical: isPortrait
                              ? size.height * 0.018
                              : size.height * 0.012,
                        ),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Name is required'
                          : null,
                    ),
                    SizedBox(
                      height: isPortrait
                          ? size.height * 0.018
                          : size.height * 0.012,
                    ),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.04,
                          vertical: isPortrait
                              ? size.height * 0.018
                              : size.height * 0.012,
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email is required';
                        }
                        final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+');
                        if (!emailRegex.hasMatch(v)) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    SizedBox(
                      height: isPortrait
                          ? size.height * 0.018
                          : size.height * 0.012,
                    ),
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.04,
                          vertical: isPortrait
                              ? size.height * 0.018
                              : size.height * 0.012,
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Phone number is required'
                          : null,
                    ),
                    SizedBox(
                      height: isPortrait
                          ? size.height * 0.018
                          : size.height * 0.012,
                    ),
                    TextFormField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        labelText: 'Message (optional)',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.04,
                          vertical: isPortrait
                              ? size.height * 0.018
                              : size.height * 0.012,
                        ),
                      ),
                      keyboardType: TextInputType.multiline,
                      minLines: 2,
                      maxLines: 5,
                    ),
                    SizedBox(
                      height: isPortrait
                          ? size.height * 0.025
                          : size.height * 0.018,
                    ),
                    Text(
                      'Property Details:',
                      style: AppFonts.heading2.copyWith(
                        fontSize: isPortrait
                            ? size.width * 0.035
                            : size.height * 0.025,
                      ),
                    ),
                    SizedBox(
                      height: isPortrait
                          ? size.height * 0.01
                          : size.height * 0.008,
                    ),
                    Card(
                      color: Colors.grey[50],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.035,
                          vertical: isPortrait
                              ? size.height * 0.012
                              : size.height * 0.01,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _detailRow(
                              'Title',
                              widget.property.title,
                              size,
                              isPortrait,
                            ),
                            SizedBox(
                              height: isPortrait
                                  ? size.height * 0.008
                                  : size.height * 0.006,
                            ),
                            _detailRow(
                              'ID',
                              widget.property.id.toString(),
                              size,
                              isPortrait,
                            ),
                            if (widget.property.propertyType.isNotEmpty) ...[
                              SizedBox(
                                height: isPortrait
                                    ? size.height * 0.008
                                    : size.height * 0.006,
                              ),
                              _detailRow(
                                'Lot Size',
                                widget.property.propertyType.join(', '),
                                size,
                                isPortrait,
                              ),
                            ],
                            SizedBox(
                              height: isPortrait
                                  ? size.height * 0.008
                                  : size.height * 0.006,
                            ),
                            _detailRow(
                              'Permalink',
                              widget.property.permalink,
                              size,
                              isPortrait,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: isPortrait
                          ? size.height * 0.018
                          : size.height * 0.012,
                    ),
                    if (_loading)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      if (_resultMessage != null)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: isPortrait
                                ? size.height * 0.012
                                : size.height * 0.008,
                          ),
                          child: Text(
                            _resultMessage!,
                            style: TextStyle(
                              fontFamily: AppFonts.primaryFont,
                              color: _resultMessage!.contains('Enquiry sent')
                                  ? Colors.green
                                  : Colors.red,
                              fontSize: isPortrait
                                  ? size.width * 0.032
                                  : size.height * 0.025,
                            ),
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: isPortrait
                                  ? size.height * 0.018
                                  : size.height * 0.012,
                            ),
                          ),
                          child: Text(
                            'Send Enquiry',
                            style: TextStyle(
                              fontFamily: AppFonts.primaryFont,
                              fontSize: isPortrait
                                  ? size.width * 0.035
                                  : size.height * 0.025,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, Size size, bool isPortrait) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: AppFonts.secondaryText.copyWith(
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
            fontSize: isPortrait ? size.width * 0.03 : size.height * 0.022,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppFonts.secondaryText.copyWith(
              color: Colors.black87,
              fontSize: isPortrait ? size.width * 0.03 : size.height * 0.022,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _resultMessage = null;
    });
    try {
      final response = await http.post(
        Uri.parse(ApiUrls.enquiries),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'type': 'floorplan',
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'planUrl': _planUrl(),
          'message': _messageController.text.trim(),
        }),
      );
      final ok = response.statusCode >= 200 && response.statusCode < 300;
      if (ok) {
        setState(() {
          _loading = false;
          _resultMessage = 'Enquiry sent! We will contact you soon.';
        });
        await Future.delayed(const Duration(seconds: 1, milliseconds: 500));
        if (mounted) {
          FocusScope.of(context).unfocus();
          Navigator.pop(context);
        }
      } else {
        setState(() {
          _loading = false;
          _resultMessage = 'Failed to send enquiry. Please try again.';
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _resultMessage = 'An error occurred. Please try again.';
      });
    }
  }
}

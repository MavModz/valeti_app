import 'package:flutter/material.dart';
import 'package:valeti_app/config/theme.dart';
import 'package:valeti_app/models/property_model.dart';
import 'package:valeti_app/utils/area_display.dart';
import 'package:valeti_app/utils/saved_plans_store.dart';

const double kPropertyListingCardRadius = 30;

BoxDecoration propertyListingCardDecoration() => BoxDecoration(
      borderRadius: BorderRadius.circular(kPropertyListingCardRadius),
      color: AppColors.whiteColor,
      boxShadow: [
        BoxShadow(
          color: AppColors.blackColor.withValues(alpha: 0.05),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
      border: Border.all(
        color: AppColors.borderColor.withValues(alpha: 0.55),
        width: 1,
      ),
    );

String _propertyStatusLabel(PropertyModel p) {
  final raw = p.propertyFor.trim();
  if (raw.isEmpty) return 'For Sale';
  final lower = raw.toLowerCase();
  if (lower.contains('rent')) return 'For Rent';
  if (lower.contains('sale')) return 'For Sale';
  return raw;
}

String? _formattedArea(PropertyModel p) {
  if (p.area == null) return null;
  return formatAreaWithUnit(p.area!, p.areaUnit);
}

class PropertyListingCard extends StatefulWidget {
  final PropertyModel property;
  final double width;
  final double height;
  final VoidCallback onTap;

  const PropertyListingCard({
    super.key,
    required this.property,
    required this.width,
    required this.height,
    required this.onTap,
  });

  @override
  State<PropertyListingCard> createState() => _PropertyListingCardState();
}

class _PropertyListingCardState extends State<PropertyListingCard> {
  bool _saved = false;

  String get _persistId {
    final id = widget.property.id.trim();
    if (id.isNotEmpty) return id;
    return (widget.property.rawId ?? '').trim();
  }

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final id = _persistId;
    if (id.isEmpty) return;
    final v = await SavedPlansStore.isSaved(id);
    if (mounted) setState(() => _saved = v);
  }

  Future<void> _onHeart() async {
    final id = _persistId;
    if (id.isEmpty) return;
    final ids = await SavedPlansStore.toggleSaved(id);
    if (mounted) setState(() => _saved = ids.contains(id));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.property;
    final status = _propertyStatusLabel(p);
    final area = _formattedArea(p);
    final price = p.price.trim();
    final title = p.title.trim();

    final pills = <String>[
      if (area != null && area.isNotEmpty) area,
      if (p.bedrooms.trim().isNotEmpty) '${p.bedrooms.trim()} Beds',
      if (p.bathrooms.trim().isNotEmpty) '${p.bathrooms.trim()} Washroom',
      if (p.garages.trim().isNotEmpty)
        '${p.garages.trim()} ${p.garages.trim() == '1' ? 'Garage' : 'Garages'}',
    ];

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Container(
        decoration: propertyListingCardDecoration(),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: LayoutBuilder(
            builder: (context, outer) {
              final H = outer.maxHeight;
              final topH = (H * 70 / 100).floorToDouble();
              final botH = H - topH;
              return InkWell(
                borderRadius: BorderRadius.circular(kPropertyListingCardRadius),
                onTap: widget.onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    SizedBox(
                      height: topH,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(kPropertyListingCardRadius),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Hero(
                              tag: propertyImageHeroTag(p),
                              transitionOnUserGestures: true,
                              child: Material(
                                color: Colors.grey[200],
                                child: Image.network(
                                  p.image,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: Colors.grey[200],
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.home_outlined,
                                      size: 48,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: topH * 0.42,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.white,
                                      Colors.white.withValues(alpha: 0.92),
                                      Colors.white.withValues(alpha: 0),
                                    ],
                                    stops: const [0.0, 0.35, 1.0],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_persistId.isNotEmpty)
                                    Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: _onHeart,
                                        customBorder: const CircleBorder(),
                                        child: Ink(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white.withValues(
                                              alpha: 0.94,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.blackColor
                                                    .withValues(alpha: 0.08),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            _saved
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            size: 20,
                                            color: _saved
                                                ? AppColors.primaryColor
                                                : AppColors.textColorPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (_persistId.isNotEmpty)
                                    const SizedBox(width: 8),
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: widget.onTap,
                                      customBorder: const CircleBorder(),
                                      child: Ink(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white.withValues(
                                            alpha: 0.94,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.blackColor
                                                  .withValues(alpha: 0.08),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.north_east,
                                          size: 18,
                                          color: AppColors.textColorPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              left: 12,
                              bottom: 12,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _StatusPill(text: status),
                                  if (p.featured ||
                                      p.category.trim().isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    _ImageMetaPill(
                                      featured: p.featured,
                                      category: p.category.trim(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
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
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: maxW,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: maxW,
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    title.isNotEmpty
                                                        ? title
                                                        : 'Floor plan',
                                                    style: AppFonts.bodyText
                                                        .copyWith(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors
                                                          .textColorPrimary,
                                                      height: 1.12,
                                                    ),
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                if (price.isNotEmpty) ...[
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    price,
                                                    style: AppFonts.bodyText
                                                        .copyWith(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors
                                                          .textColorPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          if (pills.isNotEmpty) ...[
                                            const SizedBox(height: 6),
                                            SizedBox(
                                              width: maxW,
                                              child: Wrap(
                                                spacing: 8,
                                                runSpacing: 6,
                                                children: pills
                                                    .map(
                                                      (t) =>
                                                          _SpecPill(label: t),
                                                    )
                                                    .toList(),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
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
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String text;

  const _StatusPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFECECEC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.textColorPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppFonts.secondaryText.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textColorPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageMetaPill extends StatelessWidget {
  final bool featured;
  final String category;

  const _ImageMetaPill({required this.featured, required this.category});

  @override
  Widget build(BuildContext context) {
    final label = featured
        ? 'Featured'
        : (category.length > 16 ? '${category.substring(0, 14)}…' : category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFECECEC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            featured ? Icons.star_rounded : Icons.layers_outlined,
            size: 14,
            color: AppColors.textColorPrimary,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppFonts.secondaryText.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textColorPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecPill extends StatelessWidget {
  final String label;

  const _SpecPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFFF3F3F3),
      ),
      child: Text(
        label,
        style: AppFonts.secondaryText.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.textColorPrimary,
        ),
      ),
    );
  }
}

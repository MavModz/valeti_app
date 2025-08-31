import 'package:flutter/material.dart';
import 'package:valeti_app/models/property_model.dart';
import 'package:valeti_app/config/theme.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PropertyDetailsScreen extends StatelessWidget {
  final PropertyModel property;
  const PropertyDetailsScreen({Key? key, required this.property})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isPortrait = orientation == Orientation.portrait;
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
                    // Image
                    Container(
                      margin: EdgeInsets.symmetric(
                        vertical: isPortrait
                            ? size.height * 0.01
                            : size.height * 0.008,
                      ),
                      width: size.width * 0.85,
                      height: isPortrait
                          ? size.height * 0.25
                          : size.height * 0.45,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: property.image.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                property.image,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(
                                      Icons.broken_image,
                                      size: isPortrait
                                          ? size.width * 0.12
                                          : size.height * 0.09,
                                      color: Colors.grey[500],
                                    ),
                              ),
                            )
                          : Icon(
                              Icons.image,
                              size: isPortrait
                                  ? size.width * 0.12
                                  : size.height * 0.09,
                              color: Colors.grey[500],
                            ),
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
                              // Title & subtitle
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
                                    if (property.excerpt.isNotEmpty)
                                      Text(
                                        property.excerpt,
                                        style: AppFonts.secondaryText.copyWith(
                                          color: Colors.grey[700],
                                          fontSize: isPortrait
                                              ? size.width * 0.032
                                              : size.height * 0.025,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                              // Price (if available)
                              if (property.price.isNotEmpty)
                                Text(
                                  property.price,
                                  style: AppFonts.heading2.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: isPortrait
                                        ? size.width * 0.045
                                        : size.height * 0.035,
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
                              _chip(
                                '${property.garages} Garage',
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

  Widget _chip(String label, bool selected, Size size, bool isPortrait) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.width * 0.04,
        vertical: isPortrait ? size.height * 0.012 : size.height * 0.01,
      ),
      decoration: BoxDecoration(
        color: selected ? AppColors.primaryColor : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: selected ? Border.all(color: AppColors.primaryColor) : null,
      ),
      child: Text(
        label,
        style: AppFonts.secondaryText.copyWith(
          color: selected ? Colors.white : Colors.black,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          fontSize: isPortrait ? size.width * 0.032 : size.height * 0.025,
        ),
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
  bool _loading = false;
  String? _resultMessage;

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
                        if (v == null || v.trim().isEmpty)
                          return 'Email is required';
                        final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+');
                        if (!emailRegex.hasMatch(v))
                          return 'Enter a valid email';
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
                      Center(child: CircularProgressIndicator())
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
                              color: Colors.green,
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
                              fontSize: isPortrait
                                  ? size.width * 0.035
                                  : size.height * 0.025,
                              fontWeight: FontWeight.w600,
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
            fontWeight: FontWeight.bold,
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
        Uri.parse('https://valeti.com.au/wp-json/homy/v1/send-enquiry/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'property_id': widget.property.id,
          'property_title': widget.property.title,
          'lot_size': widget.property.propertyType.join(', '),
          'permalink': widget.property.permalink,
        }),
      );
      if (response.statusCode == 200) {
        setState(() {
          _loading = false;
          _resultMessage = 'Enquiry sent! We will contact you soon.';
        });
        await Future.delayed(Duration(seconds: 1, milliseconds: 500));
        if (mounted) {
          FocusScope.of(context).unfocus(); // Hide the keyboard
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

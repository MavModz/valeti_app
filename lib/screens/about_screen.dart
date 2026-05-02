import 'package:flutter/material.dart';
import 'package:valeti_app/config/theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        title: const Text('About Valeti'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(size.width * 0.06),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withOpacity(0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Valeti Constructions', style: AppFonts.heading2),
                  const SizedBox(height: 8),
                  Text(
                    'Browse government-compliant floor plans and enquire to discuss tailored updates.',
                    style: AppFonts.secondaryText.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'How it works',
                    style: AppFonts.secondaryText.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[900],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _Bullet(text: 'Pick a plan that matches your needs.'),
                  const _Bullet(
                    text:
                        'Send an enquiry—your plan ID is included so we know exactly what you liked.',
                  ),
                  const _Bullet(
                    text:
                        'If you proceed, payment happens offline and we help with plan updates and customisations case-by-case.',
                  ),
                ],
              ),
            ),
            SizedBox(
              height: isPortrait ? size.height * 0.02 : size.height * 0.03,
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withOpacity(0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Why enquiries help', style: AppFonts.heading2),
                  const SizedBox(height: 8),
                  Text(
                    'Each floor plan is handled under local requirements in Australia, so we confirm feasibility before preparing updates.',
                    style: AppFonts.secondaryText.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Icon(
              Icons.check_circle_outline,
              size: 18,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppFonts.secondaryText.copyWith(color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }
}

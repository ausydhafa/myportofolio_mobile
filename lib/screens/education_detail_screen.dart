import 'package:material_ui/material_ui.dart';

import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({super.key, required this.education});

  final Education education;

  Widget detailItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Education Detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (education.educationImageUrl.isNotEmpty)
                  Image.network(
                    education.educationImageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Text('Image could not be loaded.');
                    },
                  ),

                detailItem('ID', education.id ?? '-'),
                detailItem('School', education.school),
                detailItem('Education Level', education.level),
                detailItem('Year', education.year.toString()),
                detailItem(
                  'Education Image URL',
                  education.educationImageUrl.isEmpty
                      ? '-'
                      : education.educationImageUrl,
                ),
                detailItem('Star Count', education.starCount.toString()),
                detailItem('Is Starred', education.isStarred ? 'Yes' : 'No'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

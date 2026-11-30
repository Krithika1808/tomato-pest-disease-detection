import 'package:flutter/material.dart';
import 'photo_upload_screen.dart';
import '../services/remedy_data_service.dart';

class ResultScreen extends StatelessWidget {
  final String diseaseName;
  final double confidence;
  final Map<String, dynamic> diseaseData;
  final Map<String, dynamic> symptomsData;

  const ResultScreen({
    super.key,
    required this.diseaseName,
    required this.confidence,
    required this.diseaseData,
    required this.symptomsData,
  });

  String get plantName => 'Tomato';
  String get severity => _calculateSeverity();
  String get description => RemedyDataService.getDescription(diseaseData);
  List<String> get symptoms => RemedyDataService.getSymptoms(symptomsData, diseaseName);
  List<Map<String, String>> get pesticides =>
      RemedyDataService.getPesticides(diseaseData);
  List<String> get preventionTips =>
      RemedyDataService.getPreventionTips(diseaseData);

  String _calculateSeverity() {
    // Default description if no data provided
    if (diseaseData.isEmpty) {
      if (confidence > 80) return 'Severe';
      if (confidence > 60) return 'Moderate';
      return 'Mild';
    }
    // Use severity from data if available
    final severity = diseaseData['severity'];
    if (severity is String) {
      return severity;
    }
    return 'Moderate';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          // ── Sliver App Bar ───────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Analysis Result',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                  ),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bug_report, size: 56, color: Colors.white70),
                      SizedBox(height: 6),
                      Text(
                        'Disease Detected',
                        style: TextStyle(color: Colors.white60, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Body ─────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Disease summary card
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEBEE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.coronavirus,
                                  color: Colors.red, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    diseaseName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2E7D32),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Plant: $plantName',
                                    style: TextStyle(
                                        color: Colors.grey[600], fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Confidence & Severity chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _chip(
                                label: 'Confidence: ${confidence.toStringAsFixed(1)}%',
                                color: const Color(0xFF2E7D32),
                                icon: Icons.verified,
                              ),
                              const SizedBox(width: 10),
                              _chip(
                                label: 'Severity: $severity',
                                color: const Color(0xFFE65100),
                                icon: Icons.warning_amber_rounded,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          description.isNotEmpty
                              ? description
                              : 'Disease analysis complete. Check the symptoms and remedies below.',
                          style: const TextStyle(
                              fontSize: 13.5,
                              color: Colors.black87,
                              height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Symptoms
                  _sectionTitle('Symptoms', Icons.sick_outlined),
                  const SizedBox(height: 8),
                  _buildCard(
                    child: symptoms.isNotEmpty
                        ? Column(
                            children: symptoms
                                .map((s) => _bulletItem(s, Colors.red.shade700))
                                .toList(),
                          )
                        : Text(
                            'No symptom data available',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                  ),
                  const SizedBox(height: 16),

                  // Pesticide Suggestions
                  _sectionTitle(
                      'Recommended Pesticides', Icons.science_outlined),
                  const SizedBox(height: 8),
                  if (pesticides.isNotEmpty)
                    ...(pesticides.map((p) => _pesticideCard(p)).toList())
                  else
                    _buildCard(
                      child: Text(
                        'No pesticide data available',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Prevention Tips
                  _sectionTitle('Prevention Tips', Icons.shield_outlined),
                  const SizedBox(height: 8),
                  _buildCard(
                    child: preventionTips.isNotEmpty
                        ? Column(
                            children: preventionTips
                                .map((t) =>
                                    _bulletItem(t, const Color(0xFF2E7D32)))
                                .toList(),
                          )
                        : Text(
                            'No prevention tips available',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                  ),
                  const SizedBox(height: 24),

                  // Scan another button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PhotoUploadScreen()),
                        );
                      },
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text(
                        'Scan Another Plant',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helper widgets ─────────────────────────────────────────

  static Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  static Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2E7D32), size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1B5E20),
          ),
        ),
      ],
    );
  }

  static Widget _chip({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }

  static Widget _bulletItem(String text, Color dotColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _pesticideCard(Map<String, String> pesticide) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name
          Row(
            children: [
              const Icon(Icons.science, color: Color(0xFF2E7D32), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pesticide['name']!,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          _pesticideRow('Type', pesticide['type']!),
          const SizedBox(height: 6),
          _pesticideRow('Water Needed', pesticide['water'] ?? '1 liter of water'),
          const SizedBox(height: 6),
          _pesticideRow('Pesticide Qty', pesticide['dosage']!),
          const SizedBox(height: 6),
          _pesticideRow('Application', pesticide['method']!),
        ],
      ),
    );
  }

  static Widget _pesticideRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 65,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ),
      ],
    );
  }
}

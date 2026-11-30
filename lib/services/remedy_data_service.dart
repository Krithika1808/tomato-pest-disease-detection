import 'dart:convert';
import 'package:flutter/services.dart';
import '../utils/logger.dart';

class RemedyDataService {
  static Future<Map<String, dynamic>> loadSymptomsData() async {
    try {
      final String jsonData =
          await rootBundle.loadString('assests/data/symptoms.json');
      final Map<String, dynamic> data = json.decode(jsonData);
      return data;
    } catch (e) {
      AppLogger.error('Error loading symptoms data', e);
      return {};
    }
  }

  static Future<Map<String, dynamic>> loadRemedyData() async {
    try {
      final String jsonData =
          await rootBundle.loadString('assests/data/remedies.json');
      final Map<String, dynamic> data = json.decode(jsonData);
      return data;
    } catch (e) {
      AppLogger.error('Error loading remedy data', e);
      return {};
    }
  }

  static Future<Map<String, dynamic>?> getDiseaseSolution(
      String diseaseName, Map<String, dynamic> remedyData) async {
    try {
      if (remedyData.isEmpty) return null;

      // Convert diseaseName to match JSON key format
      // "Tomato Late Blight" -> "Tomato___Late_blight"
      String jsonKey = diseaseName
          .replaceAll(' ', '_')
          .toLowerCase();
      
      AppLogger.debug('Looking for disease key: $jsonKey');
      
      // Try direct match
      if (remedyData.containsKey(jsonKey)) {
        return remedyData[jsonKey] as Map<String, dynamic>;
      }

      // Try fuzzy matching
      for (var key in remedyData.keys) {
        if (key.toLowerCase().contains(jsonKey.split('_').last)) {
          AppLogger.debug('Found fuzzy match: $key');
          return remedyData[key] as Map<String, dynamic>;
        }
      }

      AppLogger.debug('No match found for: $diseaseName');
      return null;
    } catch (e) {
      AppLogger.error('Error getting disease solution', e);
      return null;
    }
  }

  /// Extract symptoms list from symptoms JSON data
  static List<String> getSymptoms(Map<String, dynamic>? symptomsData, String diseaseName) {
    if (symptomsData == null || symptomsData.isEmpty) return [];
    
    try {
      // Convert disease name to JSON key format
      String jsonKey = diseaseName
          .replaceAll(' ', '_')
          .toLowerCase();
      
      // Try direct lookup
      if (symptomsData.containsKey(jsonKey)) {
        final diseaseData = symptomsData[jsonKey] as Map<String, dynamic>;
        final symptoms = diseaseData['symptoms'];
        if (symptoms is List) {
          return List<String>.from(symptoms.map((e) => e.toString()));
        }
      }
      
      // Try fuzzy matching
      for (var key in symptomsData.keys) {
        if (key.toLowerCase().contains(jsonKey.split('_').last)) {
          final diseaseData = symptomsData[key] as Map<String, dynamic>;
          final symptoms = diseaseData['symptoms'];
          if (symptoms is List) {
            return List<String>.from(symptoms.map((e) => e.toString()));
          }
        }
      }
      
      return [];
    } catch (e) {
      AppLogger.debug('Error extracting symptoms: $e');
      return [];
    }
  }

  /// Extract pesticides/chemical remedies list
  static List<Map<String, String>> getPesticides(
      Map<String, dynamic>? diseaseData) {
    if (diseaseData == null) return [];
    
    try {
      // Try chemical_remedies first
      final remediesData = diseaseData['chemical_remedies'];
      final List<dynamic> remedies = remediesData is List ? remediesData : [];
      
      // Convert to list of maps with structured info
      return remedies
          .asMap()
          .entries
          .map((entry) {
            final remedy = entry.value.toString();
            
            // Extract dosage info if present
            String dosage = 'Follow label instructions';
            String water = '1 liter of water';
            String method = 'Spray on affected areas';
            String type = 'Chemical remedy';
            
            // Parse dosage from remedy text if available
            if (remedy.contains('2') || remedy.contains('2.5')) {
              dosage = '2-2.5 grams per liter';
              water = '1 liter of water';
            }
            
            return {
              'name': remedy,
              'dosage': dosage,
              'water': water,
              'method': method,
              'type': type,
            };
          })
          .toList();
    } catch (e) {
      AppLogger.debug('Error extracting pesticides: $e');
      return [];
    }
  }

  /// Extract prevention tips from disease data
  static List<String> getPreventionTips(Map<String, dynamic>? diseaseData) {
    if (diseaseData == null) return [];
    try {
      final prevention = diseaseData['prevention'];
      if (prevention is List) {
        return List<String>.from(prevention.map((e) => e.toString()));
      }
      return [];
    } catch (e) {
      AppLogger.debug('Error extracting prevention tips: $e');
      return [];
    }
  }

  /// Extract description from disease data
  static String getDescription(Map<String, dynamic>? diseaseData) {
    if (diseaseData == null) return 'Disease detected on tomato plant.';
    
    try {
      // Try description field
      final description = diseaseData['description'];
      if (description is String) {
        return description;
      }
      
      // Try display_name field
      final displayName = diseaseData['display_name'];
      if (displayName is String) {
        return 'Tomato $displayName detected on plant.';
      }
      
      return 'Disease detected on tomato plant. Check remedies below.';
    } catch (e) {
      AppLogger.debug('Error extracting description: $e');
      return 'Disease detected on tomato plant. Check remedies below.';
    }
  }

  /// Extract organic remedies from disease data
  static List<String> getOrganicRemedies(Map<String, dynamic>? diseaseData) {
    if (diseaseData == null) return [];
    try {
      final remedies = diseaseData['organic_remedies'];
      if (remedies is List) {
        return List<String>.from(remedies.map((e) => e.toString()));
      }
      return [];
    } catch (e) {
      AppLogger.debug('Error extracting organic remedies: $e');
      return [];
    }
  }
}

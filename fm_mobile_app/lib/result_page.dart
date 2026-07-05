import 'package:flutter/material.dart';
import 'package:fm_mobile_app/gsheets/storingAndUpdating.dart';
import 'package:fm_mobile_app/customeWidgets/drug_info_card.dart';
import 'package:fm_mobile_app/modules/PIM/pim_details.dart';
import 'package:fm_mobile_app/modules/disease/disease_details.dart';
import 'package:fm_mobile_app/modules/drug/drug_details.dart';
import 'package:fm_mobile_app/modules/interDrug/inter_drug_details.dart';
import 'package:fm_mobile_app/modules/kidney/kidney_details.dart';

class ResultsPage extends StatefulWidget {
  final List<String> drugNames;
  const ResultsPage({required this.drugNames, super.key});

  @override
  _ResultsPageState createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  Map<String, List<Map<String, dynamic>>> _searchResults = {};
  bool _noResults = false;

  @override
  void initState() {
    super.initState();
    _searchDrugs(widget.drugNames);
  }

  Future<void> _searchDrugs(List<String> drugs) async {
    // Initialize sections
    Map<String, List<Map<String, dynamic>>> results = {
      'Drug Interactions': [],
      'Possible Drug Interactions': [],
      'PIM (Potentially Inappropriate Medicine)': [],
      'Drug-Disease Interactions': [],
      'Kidney Related Drugs': [],
      'General Drug Information': [],
    };

    bool hasAnyResult = false;

    for (String drug in drugs) {
      // 1. Process Standard Tables
      final List<String> tableNames = ['pim', 'disease', 'drug', 'kidney'];
      for (String table in tableNames) {
        final List<Map<String, dynamic>> queryResults = await db.query(
          table,
          where: 'drug LIKE ?',
          whereArgs: [drug],
        );
        for (var result in queryResults) {
          var mutableResult = Map<String, dynamic>.from(result);
          mutableResult['tableName'] = table;

          String sectionKey = '';
          switch (table) {
            case 'pim':
              sectionKey = 'PIM (Potentially Inappropriate Medicine)';
              break;
            case 'disease':
              sectionKey = 'Drug-Disease Interactions';
              break;
            case 'kidney':
              sectionKey = 'Kidney Related Drugs';
              break;
            case 'drug':
              sectionKey = 'General Drug Information';
              break;
          }

          if (sectionKey.isNotEmpty) {
            results[sectionKey]!.add(mutableResult);
            hasAnyResult = true;
          }
        }
      }

      // 2. Process InterDrug
      final List<Map<String, dynamic>> interDrugResults = await db.query(
        'interDrug',
        where: 'drug1 LIKE ?',
        whereArgs: [drug],
      );

      for (var result in interDrugResults) {
        final drug1 = result['drug1'] as String;
        final drug2 = result['drug2'] as String;

        final bool isPairMatch = drugs.any(
          (d) => d.toLowerCase() == drug2.toLowerCase(),
        );

        var mutableResult = Map<String, dynamic>.from(result);
        mutableResult['tableName'] = 'interDrug';
        mutableResult['drug'] = '$drug1 with $drug2';
        mutableResult['subtitle'] = 'interactions to be avoided';

        if (isPairMatch) {
          results['Drug Interactions']!.add(mutableResult);
        } else {
          results['Possible Drug Interactions']!.add(mutableResult);
        }
        hasAnyResult = true;
      }
    }

    setState(() {
      _searchResults = results;
      _noResults = !hasAnyResult;
    });
  }

  void _onItemTap(Map<String, dynamic> item) {
    final drugName = item['drug'];
    final tableName = item['tableName'];

    if (tableName == 'pim') {
      final organName = item['organ'];
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => PimDetails(organName: organName, drugName: drugName),
        ),
      );
    } else if (tableName == 'disease') {
      final organName = item['organ'];
      final syndrome = item['syndrome'];
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => DiseaseDetails(organ: organName, syndrome: syndrome),
        ),
      );
    } else if (tableName == 'drug') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DrugDetails(drugName: drugName),
        ),
      );
    } else if (tableName == 'kidney') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => KidneyDetails(drug: drugName)),
      );
    } else if (tableName == 'interDrug') {
      final drugName1 = item['drug1'];
      final drugName2 = item['drug2'];
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) =>
                  InterDrugDetails(drugName1: drugName1, drugName2: drugName2),
        ),
      );
    }
  }

  String _getSubtitle(String tableName) {
    switch (tableName) {
      case 'pim':
        return 'Potentially inappropriate medication';
      case 'disease':
        return 'Drug linked to a disease';
      case 'drug':
        return 'General drug information';
      case 'kidney':
        return 'Kidney-related drug information';
      default:
        return '';
    }
  }

  String _getIconPath(String tableName) {
    switch (tableName) {
      case 'pim':
        return 'assets/icons/PIM_image.png';
      case 'disease':
        return 'assets/icons/drug-disease_Image.png';
      case 'drug':
        return 'assets/icons/drug_image.png';
      case 'kidney':
        return 'assets/icons/kidney_image.png';
      case 'interDrug':
        return 'assets/icons/drug-drug_image.png';
      default:
        return 'assets/icons/drug_image.png';
    }
  }

  Color _getBgColor(String tableName) {
    switch (tableName) {
      case 'pim':
        return const Color(0xFFD32F2F);
      case 'disease':
        return const Color(0xFFF57C00);
      case 'drug':
        return const Color(0xFFFBC02D);
      case 'kidney':
        return const Color(0xFF1976D2);
      case 'interDrug':
        return const Color(0xFF7B1FA2);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Search Results'),
        backgroundColor: Colors.white,
      ),
      body:
          _noResults
              ? const Center(
                child: Text('No drugs found matching to the Beers Criteria.'),
              )
              : ListView(
                children:
                    _searchResults.entries.map((entry) {
                      String sectionTitle = entry.key;
                      List<Map<String, dynamic>> items = entry.value;

                      if (items.isEmpty) {
                        return SizedBox.shrink();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                            child: Text(
                              sectionTitle,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                              ),
                            ),
                          ),
                          ...items.map((item) {
                            final tableName = item['tableName'];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 8,
                              ),
                              child: DrugInfoCard(
                                heading: item['drug'],
                                subtitle:
                                    item['subtitle'] ?? _getSubtitle(tableName),
                                imagePath: _getIconPath(tableName),
                                bgColor: _getBgColor(tableName),
                                onPressed: () => _onItemTap(item),
                              ),
                            );
                          }),
                        ],
                      );
                    }).toList(),
              ),
    );
  }
}

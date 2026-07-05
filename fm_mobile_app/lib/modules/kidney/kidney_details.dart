import 'package:flutter/material.dart';
import 'package:fm_mobile_app/gsheets/storingAndUpdating.dart';

class KidneyDetails extends StatelessWidget {
  final String drug;
  const KidneyDetails({super.key, required this.drug});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'Details',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        leading: Padding(
          padding: const EdgeInsets.only(top: 0, left: 0),
          child: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Image.asset(
              'assets/icons/back_arrow.png',
              height: 24,
              width: 24,
            ),
          ),
        ),
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: gePrkfDetails(drug),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('No data found'));
            } else {
              String medicationClass =
                  snapshot.data!['medicationClass'] ??
                  'No medication class available';
              String creatine =
                  snapshot.data!['creatine'] ??
                  'No creatine level is available';
              String recommendation =
                  snapshot.data!['recommendation'] ??
                  'No recommendation available';
              String rationale =
                  snapshot.data!['rationale'] ?? 'No rationale available';
              String qe = snapshot.data!['qe'] ?? 'No quality of evidence';
              String sr =
                  snapshot.data!['sr'] ?? 'No strength of recommendation';
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Medication Class:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(medicationClass),
                      const SizedBox(height: 16.0),
                      const Text(
                        'Creatine Clearance mL/min:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(creatine),
                      const Text(
                        'Recommendation:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(recommendation),
                      const SizedBox(height: 16.0),
                      const Text(
                        'Rationale:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(rationale),
                      const Text(
                        'Quality of evidence:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(qe),
                      const SizedBox(height: 16.0),
                      const Text(
                        'Strength of recommendation',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(sr),
                    ],
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}

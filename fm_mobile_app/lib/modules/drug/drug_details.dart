import 'package:flutter/material.dart';
import 'package:fm_mobile_app/gsheets/storingAndUpdating.dart';

class DrugDetails extends StatelessWidget {
  final String drugName;
  const DrugDetails({super.key, required this.drugName});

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
        child: SingleChildScrollView(
          child: FutureBuilder<Map<String, dynamic>>(
            future: getDucDetails(drugName),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('No data found'));
              } else {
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
                        Text(
                          'Recommendation:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(recommendation),
                        SizedBox(height: 16.0),
                        Text(
                          'Rationale:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(rationale),
                        Text(
                          'Quality of evidence:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(qe),
                        SizedBox(height: 16.0),
                        Text(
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
      ),
    );
  }
}

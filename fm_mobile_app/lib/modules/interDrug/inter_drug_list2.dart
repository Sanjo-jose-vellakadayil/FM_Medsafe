import 'package:flutter/material.dart';
import 'package:fm_mobile_app/customeWidgets/drug_info_card.dart';
import 'package:fm_mobile_app/gsheets/storingAndUpdating.dart';
import 'package:fm_mobile_app/modules/interDrug/inter_drug_details.dart';

class InterDrugList2 extends StatelessWidget {
  final String drug1;
  const InterDrugList2({super.key, required this.drug1});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          drug1,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 13, right: 13),
                child: FutureBuilder<List<String>>(
                  future: getStringsOfDdiDrug2(drug1),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        heightFactor: 5,
                        child: CircularProgressIndicator(),
                      );
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No data found'));
                    } else {
                      List<String> strings = snapshot.data!;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: strings.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: DrugInfoCard(
                              heading: strings[index],
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => InterDrugDetails(
                                          drugName1: drug1,
                                          drugName2: strings[index],
                                        ),
                                  ),
                                );
                              },
                              imagePath: 'assets/icons/drug-drug_image.png',
                              bgColor: Color(0xFF7B1FA2),
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

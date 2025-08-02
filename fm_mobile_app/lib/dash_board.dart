import 'package:flutter/material.dart';
import 'package:fm_mobile_app/customeWidgets/dashboard_about_info_container.dart';
import 'package:fm_mobile_app/customeWidgets/dashboard_classification_containers.dart';

class DashBoard extends StatefulWidget {
  const DashBoard({super.key});

  @override
  State<DashBoard> createState() => _DashBoardState();
}

class _DashBoardState extends State<DashBoard> {
  // final String name = 'Sanjo';
  final TextEditingController searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 35),
                        child: InkWell(
                          onTap: () {},
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            width: 47,
                            height: 47,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black,
                                width: 0.5,
                              ),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/welcome_image.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        'Hi, Sanjo',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 30),
                  child: GestureDetector(
                    onTap: () {},
                    child: Image.asset(
                      'assets/icons/camera_1.png',
                      width: 37,
                      height: 37,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 23, right: 13, left: 13),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(15),
                child: SizedBox(
                  height: 60,
                  child: TextFormField(
                    controller: searchController,
                    cursorColor: Colors.white,
                    cursorHeight: 25,
                    style: TextStyle(color: Colors.white, fontSize: 24),
                    decoration: InputDecoration(
                      hintText: 'search',
                      hintStyle: TextStyle(color: Colors.white, fontSize: 24),
                      filled: true,
                      fillColor: Color(0xFF1976D2),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.only(
                        left: 35,
                        right: 0,
                        top: 20,
                      ),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.only(right: 30),
                        child: Image.asset(
                          'assets/icons/search_icon.png',
                          width: 21,
                          height: 21,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 40, bottom: 8, left: 17),
                child: Text(
                  'ABOUT',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
            ),
            SizedBox(
              height: 165,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.only(bottom: 10, top: 5),
                children: [
                  SizedBox(width: 13),
                  DashboardAboutInfoContainer(
                    onPressed: () {},
                    firstLine: '''Beers''',
                    secondLine: 'Criteria?',
                  ),
                  SizedBox(width: 13),
                  DashboardAboutInfoContainer(
                    onPressed: () {},
                    firstLine: '''Beers''',
                    secondLine: 'Criteria?',
                  ),
                  SizedBox(width: 13),
                  DashboardAboutInfoContainer(
                    onPressed: () {},
                    firstLine: '''Beers''',
                    secondLine: 'Criteria?',
                  ),
                  SizedBox(width: 13),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 30, bottom: 14, left: 17),
                child: Text(
                  'CLASSIFICATION',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12),
              child: Column(
                children: [
                  DashboardClassificationContainers(
                    onPressed: () {},
                    title: 'PIM',
                    subTitle: 'Potentially Inappropriate Medicine',
                    iconPath: 'assets/icons/PIM_image.png',
                    bgColor: Color(0xFFD32F2F),
                    textColor: Colors.white,
                  ),
                  SizedBox(height: 30),
                  DashboardClassificationContainers(
                    onPressed: () {},
                    title: 'Drug-Disease',
                    subTitle: 'PIM due to Drug-Disease or Syndrome ',
                    iconPath: 'assets/icons/drug-disease_Image.png',
                    bgColor: Color(0xFFF57C00),
                    textColor: Colors.white,
                  ),
                  SizedBox(height: 30),
                  DashboardClassificationContainers(
                    onPressed: () {},
                    title: 'DRUG',
                    subTitle: 'To Be Used With Caution',
                    iconPath: 'assets/icons/drug_image.png',
                    bgColor: Color(0xFFFBC02D),
                    textColor: Colors.black,
                  ),
                  SizedBox(height: 30),
                  DashboardClassificationContainers(
                    onPressed: () {},
                    title: 'DRUG - DRUG',
                    subTitle: 'Interactions to be Avoided',
                    iconPath: 'assets/icons/drug-drug_image.png',
                    bgColor: Color(0xFF7B1FA2),
                    textColor: Colors.white,
                  ),
                  SizedBox(height: 30),
                  DashboardClassificationContainers(
                    onPressed: () {},
                    title: 'KIDNEY',
                    subTitle: 'Kidney related Drugs',
                    iconPath: 'assets/icons/kidney_image.png',
                    bgColor: Color(0xFF1976D2),
                    textColor: Colors.white,
                  ),
                  SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

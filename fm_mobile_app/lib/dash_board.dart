import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fm_mobile_app/customeWidgets/dashboard_about_info_container.dart';
import 'package:fm_mobile_app/customeWidgets/dashboard_classification_containers.dart';
import 'package:fm_mobile_app/pdf_viewer_page.dart';
import 'package:fm_mobile_app/modules/PIM/pim_organ_category.dart';
import 'package:fm_mobile_app/modules/disease/disease_organ_category.dart';
import 'package:fm_mobile_app/modules/drug/drugs.dart';
import 'package:fm_mobile_app/modules/interDrug/inter_drug_list1.dart';
import 'package:fm_mobile_app/modules/kidney/kidney_medication_list.dart';
import 'package:fm_mobile_app/result_page.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fm_mobile_app/login/sign_in.dart';

class DashBoard extends StatefulWidget {
  final String userName;
  final String userEmail;
  const DashBoard({super.key, required this.userName, required this.userEmail});

  @override
  State<DashBoard> createState() => _DashBoardState();
}

class _DashBoardState extends State<DashBoard> {
  final TextEditingController searchController = TextEditingController();
  bool _isLoading = false; // Loading state

  File? pickedImage; // store picked image
  final ImagePicker _picker = ImagePicker();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.only(left: 30),
                  leading: const Icon(Icons.camera_alt, color: Colors.grey),
                  title: const Text("Camera"),
                  onTap: () async {
                    Navigator.pop(context);
                    final pickedFile = await _picker.pickImage(
                      source: ImageSource.camera,
                    );
                    if (pickedFile != null) {
                      final file = File(pickedFile.path);
                      setState(() {
                        pickedImage = file;
                        _isLoading = true; // Start loading
                      });
                      _processImage();
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.only(left: 30),
                  leading: const Icon(Icons.photo, color: Colors.grey),
                  title: const Text("Gallery"),
                  onTap: () async {
                    Navigator.pop(context);
                    final pickedFile = await _picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (pickedFile != null) {
                      final file = File(pickedFile.path);
                      setState(() {
                        pickedImage = file;
                        _isLoading = true; // Start loading
                      });
                      _processImage();
                    }
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _processImage() async {
    final inputImage = InputImage.fromFilePath(pickedImage!.path);
    final textRecognizer = TextRecognizer();
    final RecognizedText recognizedText = await textRecognizer.processImage(
      inputImage,
    );
    String extractedText = recognizedText.text;
    if (mounted) {
      setState(() {
        _isLoading = false; // Stop loading before navigation
      });
    }
    searchDrugs(extractedText);
  }

  void searchDrugs(String drugList) {
    final drugs =
        drugList.split(RegExp(r'[,\n]')).map((s) => s.trim()).toList();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ResultsPage(drugNames: drugs)),
    );
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              'Logout',
              style: TextStyle(
                color: Color(0xFF1976D2),
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              'Are you sure you want to logout?',
              style: TextStyle(fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop(); // Close dialog
                },
                child: Text('Cancel', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop(); // Close dialog
                  // Clear session or user data here if needed in future
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => SignIn()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1976D2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('Confirm', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String userName = widget.userName;
    String userEmail = widget.userEmail;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFF1976D2), // Medical Blue
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/welcome_image.png', // Fallback or user image
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.person, size: 40, color: Colors.grey);
                      },
                    ),
                  ),
                ),
              ),
              accountName: Text(
                userName,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(userEmail, style: TextStyle(fontSize: 14)),
            ),
            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: _handleLogout,
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 13),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 35),
                              child: InkWell(
                                // profile image
                                onTap: () {
                                  _scaffoldKey.currentState?.openDrawer();
                                },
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
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Hi, $userName', // Use dynamic name
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 30),
                      child: GestureDetector(
                        onTap: () async {
                          await _pickImage();
                        },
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
                    color: Color(0xFF1976D2),
                    borderRadius: BorderRadius.circular(15),
                    child: SizedBox(
                      height: 60,
                      child: TextField(
                        controller: searchController,
                        cursorColor: Colors.white,
                        cursorHeight: 25,
                        style: TextStyle(color: Colors.white, fontSize: 24),
                        decoration: InputDecoration(
                          hintText: 'search drug name separated by comma',
                          hintStyle: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: Color(0xFF1976D2),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: EdgeInsets.only(
                            left: 20,
                            right: 0,
                            top: 20,
                          ),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.only(right: 30),
                            child: IconButton(
                              icon: Image.asset(
                                'assets/icons/search_icon.png',
                                width: 21,
                                height: 21,
                              ),
                              onPressed: () {
                                if (searchController.text.isNotEmpty) {
                                  searchDrugs(searchController.text);
                                  searchController.clear();
                                } else {
                                  return;
                                }
                              },
                            ),
                          ),
                        ),
                        onSubmitted: (value) {
                          if (searchController.text.isNotEmpty) {
                            searchDrugs(searchController.text);
                            searchController.clear();
                          } else {
                            return;
                          }
                        },
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 40,
                      bottom: 8,
                      left: 17,
                    ),
                    child: Text(
                      'ABOUT',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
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
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => PdfViewerPage(
                                    assetPath: 'assets/pdf/Beers-criteria1.pdf',
                                    title: 'Beers Criteria',
                                  ),
                            ),
                          );
                        },
                        firstLine: 'Beers',
                        secondLine: 'Criteria?',
                      ),
                      SizedBox(width: 13),
                      DashboardAboutInfoContainer(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => PdfViewerPage(
                                    assetPath: 'assets/pdf/RecentUpdates.pdf',
                                    title: 'Recent Updates',
                                  ),
                            ),
                          );
                        },
                        firstLine: 'Recent',
                        secondLine: 'Updates',
                      ),
                      SizedBox(width: 13),
                      DashboardAboutInfoContainer(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => PdfViewerPage(
                                    assetPath: 'assets/pdf/ReadingGuidline.pdf',
                                    title: 'Reading Guidelines',
                                  ),
                            ),
                          );
                        },
                        firstLine: 'Reading',
                        secondLine: 'Guidelines',
                      ),
                      SizedBox(width: 13),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 30,
                      bottom: 14,
                      left: 17,
                    ),
                    child: Text(
                      'CLASSIFICATION',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12, right: 12),
                  child: Column(
                    children: [
                      DashboardClassificationContainers(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PimOrganCategory(),
                            ),
                          );
                        },
                        title: 'PIM',
                        subTitle: 'Potentially Inappropriate Medicine',
                        iconPath: 'assets/icons/PIM_image.png',
                        bgColor: Color(0xFFD32F2F),
                        textColor: Colors.white,
                      ),
                      SizedBox(height: 30),
                      DashboardClassificationContainers(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DiseaseOrganCategory(),
                            ),
                          );
                        },
                        title: 'Drug-Disease',
                        subTitle: 'PIM due to Drug-Disease or Syndrome ',
                        iconPath: 'assets/icons/drug-disease_Image.png',
                        bgColor: Color(0xFFF57C00),
                        textColor: Colors.white,
                      ),
                      SizedBox(height: 30),
                      DashboardClassificationContainers(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => Drugs()),
                          );
                        },
                        title: 'DRUG',
                        subTitle: 'To Be Used With Caution',
                        iconPath: 'assets/icons/drug_image.png',
                        bgColor: Color(0xFFFBC02D),
                        textColor: Colors.black,
                      ),
                      SizedBox(height: 30),
                      DashboardClassificationContainers(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => InterDrugList1()),
                          );
                        },
                        title: 'DRUG - DRUG',
                        subTitle: 'Interactions to be Avoided',
                        iconPath: 'assets/icons/drug-drug_image.png',
                        bgColor: Color(0xFF7B1FA2),
                        textColor: Colors.white,
                      ),
                      SizedBox(height: 30),
                      DashboardClassificationContainers(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => KidneyMedicationList(),
                            ),
                          );
                        },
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

          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      "Processing...",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

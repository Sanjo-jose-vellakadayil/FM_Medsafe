import 'package:flutter/material.dart';

class DashboardAboutInfoContainer extends StatelessWidget {
  final VoidCallback onPressed;
  final String firstLine;
  final String secondLine;
  const DashboardAboutInfoContainer({
    super.key,
    required this.onPressed,
    required this.firstLine,
    required this.secondLine,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF00ACC1),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
      ),
      child: Container(
        height: 150,
        width: 150,
        padding: EdgeInsets.only(left: 14, right: 9),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                firstLine,
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 4),
                      blurRadius: 6,
                      color: Colors.black.withAlpha(80),
                    ),
                  ],
                ),
              ),
              Text(
                secondLine,
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(1.5, 3),
                      blurRadius: 5,
                      color: Colors.black.withAlpha(80),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

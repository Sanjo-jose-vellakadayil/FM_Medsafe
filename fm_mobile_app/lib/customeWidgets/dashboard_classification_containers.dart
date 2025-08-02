import 'package:flutter/material.dart';

class DashboardClassificationContainers extends StatelessWidget {
  final VoidCallback onPressed;
  final String title;
  final String subTitle;
  final String iconPath;
  final Color bgColor;
  final Color textColor;

  const DashboardClassificationContainers({
    super.key,
    required this.onPressed,
    required this.title,
    required this.subTitle,
    required this.iconPath,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
        padding: EdgeInsets.zero,
      ),
      child: Container(
        height: 150,
        width: MediaQuery.of(context).size.width,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Image.asset(iconPath, width: 147, height: 147),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 51, bottom: 36, left: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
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
                    subTitle,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.normal,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

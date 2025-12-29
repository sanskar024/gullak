import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class TopTextIndicatorWidget extends StatelessWidget {
  const TopTextIndicatorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      shape: RoundedRectangleBorder(),
      margin: EdgeInsets.all(0),
      color: Colors.black,
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Symbols.dry_cleaning, color: Colors.white),
            SizedBox(width: 10),

            Text(
              "Designer Quality Styles",
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

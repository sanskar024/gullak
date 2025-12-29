import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class TopAppBarWidget extends StatelessWidget {
  const TopAppBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromARGB(255, 255, 255, 255),
      elevation: 0,
      shape: RoundedRectangleBorder(),
      margin: EdgeInsets.all(0),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Top AppBar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Menu Button and Title Text
                Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: const Column(
                    children: [
                      Text("K A L K I", style: TextStyle(fontSize: 26)),
                      Text("F A S H I O N", style: TextStyle(fontSize: 10)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Symbols.menu, size: 30, weight: 250),
                ),

                // Account , Cart and Favorite Buttons
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MarqueeBanner extends StatefulWidget {
  final String text;
  final Color backgroundColor;
  final double velocity;

  const MarqueeBanner({
    super.key,
    required this.text,
    this.backgroundColor = Colors.red,
    this.velocity = 50.0,
  });

  @override
  State<MarqueeBanner> createState() => _MarqueeBannerState();
}

class _MarqueeBannerState extends State<MarqueeBanner> {
  late ScrollController _scrollController;
  late double _scrollPosition;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollPosition = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScrolling();
    });
  }

  void _startScrolling() async {
    while (mounted) {
      await Future.delayed(const Duration(milliseconds: 16)); // ~60fps
      if (_scrollController.hasClients) {
        _scrollPosition += widget.velocity / 60;
        if (_scrollPosition >= _scrollController.position.maxScrollExtent) {
          _scrollPosition = 0;
        }
        _scrollController.jumpTo(_scrollPosition);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 35,
      color: widget.backgroundColor,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            child: Row(
              children: [
                Text(
                  widget.text,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 40),
                const Text(
                  "|",
                  style: TextStyle(color: Colors.white38, fontSize: 10),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

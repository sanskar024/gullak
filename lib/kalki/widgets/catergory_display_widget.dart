import 'package:HSCustomerDemo/kalki/widgets/display_carousal_widget.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CategoryDisplayWidget extends StatelessWidget {
  final List<String> styleImages;
  final List<String> styleName;
  final List<String> staticImages;
  final List<String> carousalImages;
  final List<String> displayImages;
  final List<String> collectionImages;
  final List<String> collectionText;

  const CategoryDisplayWidget({
    super.key,
    required this.styleImages,
    required this.styleName,
    required this.carousalImages,
    required this.staticImages,
    required this.displayImages,
    required this.collectionImages,
    required this.collectionText,
  });

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return CustomScrollView(
      slivers: [
        // ---------- STYLE PICKER -----------------------------------
        SliverToBoxAdapter(child: SizedBox(height: 20)),
        SliverToBoxAdapter(
          child: SizedBox(
            height: screenHeight * 0.12,
            child: StylePickerWidget(
              styleImages: styleImages,
              styleName: styleName,
            ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 20)),

        // ------------- CAROUSAL ----------------------------------
        SliverToBoxAdapter(
          child: DisplayCarousalWidget(
            screenHeight: screenHeight,
            carousalImages: carousalImages,
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 20)),

        //---------------- STATIC IMAGES ----------------------------
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox(
                height: screenHeight * 0.6,
                child: CachedNetworkImage(
                  imageUrl: staticImages[index],
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Center(child: SizedBox.shrink()),
                  errorWidget: (context, url, error) =>
                      SizedBox.expand(child: Icon(Icons.broken_image)),
                ),
              ),
            ),
            childCount: staticImages.length,
          ),
        ),

        SliverToBoxAdapter(child: SizedBox(height: 20)),

        // -------------------- DISPLAY GRID ------------------------------
        SliverPadding(
          padding: const EdgeInsets.all(10),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => CachedNetworkImage(
                imageUrl: displayImages[index],
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
                placeholder: (context, url) => SizedBox.shrink(),
                errorWidget: (context, url, error) =>
                    SizedBox.expand(child: Icon(Icons.broken_image)),
              ),
              childCount: displayImages.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
          ),
        ),

        //----------------- COLLECTION WIDGET ------------------------
        SliverToBoxAdapter(
          child: Align(
            alignment: Alignment.centerLeft,
            child: const Padding(
              padding: EdgeInsets.only(left: 20.0),
              child: Text(
                'Shop by Collection',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
    // ListView(
    //   children: [
    //     const SizedBox(height: 20),
    //     StylePickerWidget(styleImages: styleImages, styleName: styleName),
    //     const SizedBox(height: 20),
    //     DisplayCarousalWidget(
    //       screenHeight: screenHeight,
    //       carousalImages: carousalImages,
    //     ),
    //     const SizedBox(height: 20),

    //     StaticColumnWidget(
    //       screenHeight: screenHeight,
    //       staticImages: staticImages,
    //     ),
    //     const SizedBox(height: 20),

    //     DisplayWidget(screenWidth: screenWidth, displayImages: displayImages),
    //     const SizedBox(height: 20),
    //     Align(
    //       alignment: Alignment.centerLeft,
    //       child: const Padding(
    //         padding: EdgeInsets.only(left: 20.0),
    //         child: Text(
    //           'Shop by Collection',
    //           style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    //         ),
    //       ),
    //     ),
    //     const SizedBox(height: 20),
    //     CollectionWidget(
    //       collectionImages: collectionImages,
    //       collectionText: collectionText,
    //     ),
    //     const SizedBox(height: 20),
    //   ],
    // );
  }
}

class StaticColumnWidget extends StatelessWidget {
  const StaticColumnWidget({
    super.key,
    required this.screenHeight,
    required this.staticImages,
  });

  final double screenHeight;
  final List<String> staticImages;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 500,
      child: ListView.builder(
        itemCount: staticImages.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: SizedBox(
              height: screenHeight * 0.6,
              child: CachedNetworkImage(
                imageUrl: staticImages[index],
                fit: BoxFit.cover,
                placeholder: (c, s) => const Center(child: SizedBox.shrink()),
                errorWidget: (c, s, e) =>
                    const Center(child: Icon(Icons.broken_image)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class DisplayWidget extends StatelessWidget {
  const DisplayWidget({
    super.key,
    required this.screenWidth,
    required this.displayImages,
  });

  final double screenWidth;
  final List<String> displayImages;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: displayImages.length,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, index) {
        return CachedNetworkImage(
          imageUrl: displayImages[index],
          alignment: Alignment.topCenter,
          fit: BoxFit.fitWidth,
          placeholder: (c, s) => const SizedBox.shrink(),
          errorWidget: (c, s, e) => const Icon(Icons.broken_image),
        );
      },
    );
  }
}

class StylePickerWidget extends StatelessWidget {
  final List<String> styleImages;

  final List<String> styleName;
  const StylePickerWidget({
    super.key,
    required this.styleImages,
    required this.styleName,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListView.separated(
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemCount: styleImages.length,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          return Column(
            children: [
              CircleAvatar(
                maxRadius: 30,
                backgroundImage: CachedNetworkImageProvider(styleImages[index]),
              ),
              SizedBox(height: 5),
              SizedBox(
                width: 60,
                child: Text(
                  styleName[index],
                  textAlign: TextAlign.center,
                  softWrap: true,
                  maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

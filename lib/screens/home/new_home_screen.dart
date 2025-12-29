import 'dart:async';
import 'package:flutter/material.dart';

class AjioHomeScreen extends StatelessWidget {
  const AjioHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: const Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AjioHeader(),
              CategoryTabBar(),
              SizedBox(
                height: 120,
                child: TabBarView(
                  physics: NeverScrollableScrollPhysics(),
                  children: [
                    PromoStrip(tabIndex: 0),
                    PromoStrip(tabIndex: 1),
                    PromoStrip(tabIndex: 2),
                    PromoStrip(tabIndex: 3),
                    PromoStrip(tabIndex: 4),
                  ],
                ),
              ),
              Expanded(
                child: ClothingSection(), // carousel + clothing list
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- HEADER ----------------

class AjioHeader extends StatelessWidget {
  const AjioHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3F3),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: const [
                  Icon(Icons.search, color: Colors.grey, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      style: TextStyle(fontSize: 13),
                      cursorColor: Colors.black54,
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: 'Search by product,brand...',
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  Icon(Icons.photo_camera_outlined,
                      color: Colors.grey, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_outlined),
                color: Colors.black87,
                splashRadius: 20,
              ),
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '9+',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.favorite_border),
            color: Colors.black87,
            splashRadius: 20,
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.shopping_bag_outlined),
            color: Colors.black87,
            splashRadius: 20,
          ),
        ],
      ),
    );
  }
}

// --------------- CATEGORY TAB BAR ----------------

class CategoryTabBar extends StatelessWidget {
  const CategoryTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: TabBar(
        tabAlignment: TabAlignment.start,
        isScrollable: true,
        indicatorColor: Colors.black,
        indicatorWeight: 2,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        labelPadding: const EdgeInsets.only(right: 16),
        overlayColor: MaterialStateProperty.all(Colors.transparent),
        tabs: const [
          Tab(
            child: Icon(Icons.home, color: Colors.black87, size: 22),
          ),
          _AvatarTab(
            label: 'Men',
            imageUrl:
                'https://images.pexels.com/photos/220453/pexels-photo-220453.jpeg?auto=compress&w=200',
          ),
          _AvatarTab(
            label: 'Women',
            imageUrl:
                'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg?auto=compress&w=200',
          ),
          _AvatarTab(
            label: 'Kids',
            imageUrl:
                'https://images.pexels.com/photos/3661452/pexels-photo-3661452.jpeg?auto=compress&w=200',
          ),
          _AvatarTab(
            label: 'Sale',
            imageUrl:
                'https://images.pexels.com/photos/5650041/pexels-photo-5650041.jpeg?auto=compress&w=200',
          ),
        ],
      ),
    );
  }
}

class _AvatarTab extends StatelessWidget {
  final String label;
  final String imageUrl;

  const _AvatarTab({
    super.key,
    required this.label,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: const Color(0xFFEDEDED),
          backgroundImage: NetworkImage(imageUrl),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

// --------------- PROMO STRIP ----------------

final allItems = [
  [
    PromoData(
      '4 HOUR DELIVERY',
      'https://images.pexels.com/photos/4484078/pexels-photo-4484078.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'AJIO LUXE',
      'https://images.pexels.com/photos/6311579/pexels-photo-6311579.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'BEAUTY BY TIRA',
      'https://images.pexels.com/photos/3738364/pexels-photo-3738364.jpeg?auto=compress&w=600',
    ),
  ],
  [
    PromoData(
      'MEN DEALS',
      'https://images.pexels.com/photos/3755706/pexels-photo-3755706.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'TOPWEAR',
      'https://images.pexels.com/photos/7697321/pexels-photo-7697321.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'BOTTOMWEAR',
      'https://images.pexels.com/photos/7671165/pexels-photo-7671165.jpeg?auto=compress&w=600',
    ),
  ],
  [
    PromoData(
      'WOMEN DEALS',
      'https://images.pexels.com/photos/6311576/pexels-photo-6311576.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'DRESSES',
      'https://images.pexels.com/photos/7671168/pexels-photo-7671168.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'SAREES',
      'https://images.pexels.com/photos/17044684/pexels-photo-17044684.jpeg?auto=compress&w=600',
    ),
  ],
  [
    PromoData(
      'KIDS DEALS',
      'https://images.pexels.com/photos/3661450/pexels-photo-3661450.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'BOYS',
      'https://images.pexels.com/photos/3662833/pexels-photo-3662833.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'GIRLS',
      'https://images.pexels.com/photos/3661453/pexels-photo-3661453.jpeg?auto=compress&w=600',
    ),
  ],
  [
    PromoData(
      'SALE 50–90%',
      'https://images.pexels.com/photos/5632391/pexels-photo-5632391.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'CLEARANCE',
      'https://images.pexels.com/photos/5632390/pexels-photo-5632390.jpeg?auto=compress&w=600',
    ),
    PromoData(
      'LAST CHANCE',
      'https://images.pexels.com/photos/5632385/pexels-photo-5632385.jpeg?auto=compress&w=600',
    ),
  ],
];

class PromoStrip extends StatelessWidget {
  final int tabIndex;
  const PromoStrip({super.key, required this.tabIndex});

  @override
  Widget build(BuildContext context) {
    final items = allItems[tabIndex];

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      itemCount: items.length,
      itemBuilder: (context, i) => PromoTile(data: items[i]),
    );
  }
}

class PromoData {
  final String label;
  final String imageUrl;
  const PromoData(this.label, this.imageUrl);
}

class PromoTile extends StatelessWidget {
  final PromoData data;
  const PromoTile({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: 8),
      decoration: const BoxDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              data.imageUrl,
              fit: BoxFit.cover,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              color: Colors.red[700],
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                data.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------- CLOTHING SECTION (carousel + vertical list) ---------------

class ClothingSection extends StatelessWidget {
  const ClothingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: const [
        SizedBox(
          height: 250,
          child: MainCarousel(),
        ),
        SizedBox(height: 8),
        ClothingList(),
      ],
    );
  }
}

class ClothingItem {
  final String title;
  final String subtitle;
  final String imageUrl;

  const ClothingItem({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });
}

const _clothingItems = [
  ClothingItem(
    title: 'Under ₹499',
    subtitle: 'Casual shirts, tees & more',
    imageUrl:
        'https://images.pexels.com/photos/7697325/pexels-photo-7697325.jpeg?auto=compress&w=600',
  ),
  ClothingItem(
    title: 'Min. 50% Off',
    subtitle: 'Blazers & jackets',
    imageUrl:
        'https://images.pexels.com/photos/7671169/pexels-photo-7671169.jpeg?auto=compress&w=600',
  ),
  ClothingItem(
    title: 'New Arrivals',
    subtitle: 'Streetwear edit',
    imageUrl:
        'https://images.pexels.com/photos/6311575/pexels-photo-6311575.jpeg?auto=compress&w=600',
  ),
];

class ClothingList extends StatelessWidget {
  const ClothingList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _clothingItems.map((item) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(0),
            child: Container(
              height: 140,
              color: Colors.black,
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Image.network(
                      item.imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Container(
                      color: Colors.black,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.subtitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.white,
                            ),
                            child: const Text(
                              'Shop Now',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// --------------- MAIN BIG CAROUSEL (auto-play) ---------------

class MainCarousel extends StatefulWidget {
  const MainCarousel({super.key});

  @override
  State<MainCarousel> createState() => _MainCarouselState();
}

class _MainCarouselState extends State<MainCarousel> {
  final _pageController = PageController();
  int _current = 0;
  Timer? _timer;

  final _images = const [
    'https://images.pexels.com/photos/6311653/pexels-photo-6311653.jpeg?auto=compress&w=900',
    'https://images.pexels.com/photos/7671164/pexels-photo-7671164.jpeg?auto=compress&w=900',
    'https://images.pexels.com/photos/7671163/pexels-photo-7671163.jpeg?auto=compress&w=900',
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) return;
      final next = (_current + 1) % _images.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _images.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: Image.network(
                    _images[index],
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _images.length,
            (i) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _current == i ? 18 : 6,
              height: 4,
              decoration: BoxDecoration(
                color: _current == i ? Colors.black : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

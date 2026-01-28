import 'package:HSCustomerDemo/kalki/widgets/catergory_display_widget.dart';
import 'package:flutter/material.dart';

class CategoryTab extends StatefulWidget {
  const CategoryTab({super.key});
  @override
  State<CategoryTab> createState() => _CategoryTabState();
}

class _CategoryTabState extends State<CategoryTab>
    with SingleTickerProviderStateMixin {
  // Keep a single static const list of tabs to avoid rebuilding them
  static const List<Tab> _tabs = <Tab>[
    Tab(text: 'WOMEN'),
    Tab(text: 'MEN'),
    Tab(text: 'FESTIVE'),
    Tab(text: 'BRIDAL'),
    Tab(text: 'LUXE'),
  ];

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TabBar(
            tabAlignment: TabAlignment.center,
            isScrollable: true,
            controller: _tabController,
            tabs: _tabs,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              // Use const where possible to reduce rebuild work
              children: const [
                WomenSectionPage(),
                MenSectionPage(),
                Center(child: Text('Festive', style: TextStyle(fontSize: 20))),
                Center(child: Text('Bridal', style: TextStyle(fontSize: 20))),
                Center(child: Text('Luxe', style: TextStyle(fontSize: 20))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MenSectionPage extends StatelessWidget {
  const MenSectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryDisplayWidget(
      collectionImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/multicolour_silk_kurta_jacket_set_for_men_with_intricate_thread-sg327527-1-nosto_8.jpg?v=1759735667',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/blue_silk_printed_jacket_kurta_set_with_floral-sg322580-1_1.jpg?v=1752572194',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/blue_rayon_jodhpuri_suit_for_men_with_subtle-sg344521-1-nosto_7.jpg?v=1759735667',
      ],
      collectionText: const [
        'Mehandi Mastery',
        'Sangeet Soriee',
        'Groomsman Royalty',
      ],
      displayImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-380,c-at_max/cdn/shop/files/03-mens-highlight-mobile-wedding-india-27-10-25.jpg?v=1761625766',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/red-cotton-silk-kurta-set-with-nature-motif-jacket-sg309441-2.jpg?v=1749884939',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-412,c-at_max/cdn/shop/files/1-mens-highlight-mobile-ready-to-ship-india-27-10-25.jpg?v=1761625765',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-412,c-at_max/cdn/shop/files/02-mens-highlight-mobile-festive-collection-india-27-10-25.jpg?v=1761625761',
      ],
      staticImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-500,c-at_max/cdn/shop/files/1-square-banner-mobile-sherwanis-365x520-india-27-10-25-with-text.jpg?v=1761625771',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-750,c-at_max/cdn/shop/files/2-square-banner-mobile-2-jodhpuris-india-27-10-25-with-text.jpg?v=1761625802',
      ],
      carousalImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-500,c-at_max/cdn/shop/files/1-mobile-banner-menswear-under-2800x1050-27-10-25-india.jpg?v=1761625792',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-500,c-at_max/cdn/shop/files/2-mobile-banner-new-arrival-500x707-04-11-25-india.jpg?v=1762234383',
      ],
      styleImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-1-mens-mobile-see-all-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-2-mens-mobile-sherwani-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-3-mens-mobile-kurta-jacket-set-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-4-mens-mobile-kurta-set-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-5-mens-mobile-indo-western-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-6-mens-mobile-tuxedos-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-7-mens-mobile-jodhpuri-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-8-mens-mobile-new-arrivals-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-9-mens-mobile-footwear-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-10-mens-mobile-sale-all-countries-182x182-05-05-25.jpg?v=1746437553',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-11-mens-mobile-kids-all-countries-182x182-05-05-25.jpg?v=1746437553',
      ],
      styleName: const [
        'Mens Wear',
        'Shervani',
        'Kurtha Jacket',
        'Kurtha Set',
        'Indo Western',
        'Tuxedo',
        'Jodhpuri',
        'New Arrivals',
        'Foot wear',
        'Discounted Deals',
        'Kids Wear',
      ],
    );
  }
}

class WomenSectionPage extends StatelessWidget {
  const WomenSectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryDisplayWidget(
      collectionText: const [
        'Sequins Saare',
        'Anarkali Suits',
        'Organaza Saares',
      ],
      collectionImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/gold_sequins_saree_with_an_embellished_border-sg94825_15.jpg?v=1744192650',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/shimmery_black_sequins_saree_with_an_embellished_border_-sg111884_2.jpg?v=1744187459',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/brown_pre_stitched_saree_with_cowl-sg249529_2.jpg?v=1747827204',
      ],

      displayImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/mint-green-tissue-sharara-suit-with-beads-and-sequins-work-sg341402-1.jpg?v=1760521686',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/black_floral_printed_satin_saree_with_sequins-sg272119_13.jpg?v=1743157711',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/black-embroidered-chinon-saree-with-cut-dana-work-sg317718-1.jpg?v=1753678308',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/pink-net-floral-bridesmaid-lehenga-with-heavy-embroidery-sg344302-6.jpg?v=1757315980',
      ],
      staticImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-500,c-at_max/cdn/shop/files/1-mobile-banner-17-11-25-1-india.jpg?v=1763387977',
      ],
      carousalImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-500,c-at_max/cdn/shop/files/1-mobile-banner-online-exclusive-india-1640x615-25-10-25.jpg?v=1761548393',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-500,c-at_max/cdn/shop/files/2-mobile-banner-new-arrivals-india-1640x615-04-11-25.jpg?v=1762235139',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-500,c-at_max/cdn/shop/files/1-mobile-banner-glam-fest-13-11-25_2.jpg?v=1763035790',
      ],

      styleImages: const [
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-1-womens-mobile-bestseller-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-2-womens-mobile-kurta-saree-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-3-womens-mobile-salwar-kameez-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-4-womens-mobile-lehengas-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-5-womens-mobile-indo-western-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-6-womens-mobile-Blouse-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-7-womens-mobile-men-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-10-womens-mobile-wedding-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-11-womens-mobile-ready-to-ship-all-countries-182x182-05-05-25.jpg?v=1746430804',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-12-womens-mobile-collection-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-13-womens-mobile-new-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-14-womens-mobile-sale-all-countries-182x182-05-05-25.jpg?v=1746430803',
        'https://ik.imagekit.io/4sjmoqtje/tr:w-60,c-at_max/cdn/shop/files/round-banner-9-womens-mobile-bridal-all-countries-182x182-05-05-25.jpg?v=1746430803',
      ],
      styleName: const [
        'Best Seller',
        'Saare',
        'Salwar Kameez',
        'Lehenga',
        'Indo Western',
        'Blouses',
        "Men's Wear",
        'Bridal Edit',
        'Wedding Edit',
        'Ready To Ship',
        'Our Collection',
        'New This Week',
        'Discounted Deals',
      ],
    );
  }
}

class CategoryModel
{
  final int input;
  final String keywords;
  final String? parent;
  final String? shop;
  final String status;
  final String title;
  final String ?description;
  final String img;
  final String category_id;
  CategoryModel( {
    required this.input,
    required this.keywords,
    this.parent,
    this.shop,
    required this.status,
    required this.title,
    required this.description,
    required this.img,
    required this.category_id,
});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      input: json['input'] ?? 0,
      keywords: json['keywords'] ?? '',
      status: json['status'] ?? '',
      title: json['title'] ?? '',
      parent: json['parent'],
      shop: json['shop'],
      description: json['description'] ?? '',
      img: json['img']??'',
      category_id: json['uuid'] ?? ''
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'input': input,
      'keywords': keywords,
      'status': status,
      'title': title,
      'parent': parent,
      'shop': shop,
      'description': description,
      'img' :img,
      'category_id': category_id
    };
  }


}
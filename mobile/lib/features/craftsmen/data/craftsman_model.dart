/// موديل حرفي.
class Craftsman {
  const Craftsman({
    required this.id,
    required this.name,
    required this.craft,
    required this.phone,
    this.description,
    this.address,
    this.image,
    this.ratingAvg = 0,
    this.ratingsCount = 0,
    this.ratings = const <CraftsmanRating>[],
    this.myRating,
  });

  final int id;
  final String name;
  final String craft;
  final String phone;
  final String? description;
  final String? address;
  final String? image;
  final double ratingAvg;
  final int ratingsCount;
  final List<CraftsmanRating> ratings;
  final CraftsmanRating? myRating;

  factory Craftsman.fromJson(Map<String, dynamic> json) => Craftsman(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        craft: json['craft']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        description: json['description']?.toString(),
        address: json['address']?.toString(),
        image: json['image']?.toString(),
        ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0,
        ratingsCount: (json['ratings_count'] as num?)?.toInt() ?? 0,
        ratings: ((json['ratings'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(CraftsmanRating.fromJson)
            .toList(),
        myRating: json['my_rating'] == null
            ? null
            : CraftsmanRating.fromJson(json['my_rating'] as Map<String, dynamic>),
      );
}

/// تقييم حرفي.
class CraftsmanRating {
  const CraftsmanRating({
    required this.id,
    required this.stars,
    this.comment,
    this.userName = '',
  });

  final int id;
  final int stars;
  final String? comment;
  final String userName;

  factory CraftsmanRating.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? user = json['user'] as Map<String, dynamic>?;

    return CraftsmanRating(
      id: (json['id'] as num?)?.toInt() ?? 0,
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      comment: json['comment']?.toString(),
      userName: user?['name']?.toString() ?? '',
    );
  }
}

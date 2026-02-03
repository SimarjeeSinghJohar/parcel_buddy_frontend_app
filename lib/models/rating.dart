class Rating {
  final String raterId;
  final String ratedUserId;
  final int rating;
  final String? comment;

  Rating({
    required this.raterId,
    required this.ratedUserId,
    required this.rating,
    this.comment,
  });
}

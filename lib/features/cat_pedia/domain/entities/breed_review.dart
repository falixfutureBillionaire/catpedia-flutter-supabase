class BreedReview {
  final String id;
  final String breedId;
  final String authorName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const BreedReview({
    required this.id,
    required this.breedId,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}

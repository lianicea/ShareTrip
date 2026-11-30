
import 'package:flutter/material.dart';

const Color ratingPurple = Color(0xFF6935DC);
const Color ratingBackground = Color(0xFFF7F6FC);
const Color ratingGold = Color(0xFFE0A326);

// ==========================================
// REVIEW MODEL
// ==========================================

class FeedbackReview {
  final String id;
  final String reviewerName;
  final String reviewerRole;
  final String reviewedUserName;
  final String reviewedUserRole;
  final int rating;
  final String comment;
  final String date;

  bool isReported;
  bool isHidden;
  bool reportReviewed;

  final String reportReason;

  FeedbackReview({
    required this.id,
    required this.reviewerName,
    required this.reviewerRole,
    required this.reviewedUserName,
    required this.reviewedUserRole,
    required this.rating,
    required this.comment,
    required this.date,
    this.isReported = false,
    this.isHidden = false,
    this.reportReviewed = false,
    this.reportReason = '',
  });

  String get initials {
    final parts = reviewerName.trim().split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

// ==========================================
// RATINGS & FEEDBACK PAGE
// ==========================================

class RatingsFeedbackPage extends StatefulWidget {
  const RatingsFeedbackPage({super.key});

  @override
  State<RatingsFeedbackPage> createState() =>
      _RatingsFeedbackPageState();
}

class _RatingsFeedbackPageState
    extends State<RatingsFeedbackPage> {

  final TextEditingController _searchController =
      TextEditingController();

  String selectedFilter = 'All';
  String searchQuery = '';

  // ==========================================
  // DEMO REVIEW RECORDS
  // ==========================================

  final List<FeedbackReview> reviews = [
    FeedbackReview(
      id: 'REV-001',
      reviewerName: 'Juan Dela Cruz',
      reviewerRole: 'Student',
      reviewedUserName: 'Mark Santos',
      reviewedUserRole: 'Driver',
      rating: 5,
      comment:
          'Very friendly driver and arrived on time. Smooth ride!',
      date: 'November 18, 2026',
    ),

    FeedbackReview(
      id: 'REV-002',
      reviewerName: 'Mark Santos',
      reviewerRole: 'Driver',
      reviewedUserName: 'Juan Dela Cruz',
      reviewedUserRole: 'Student',
      rating: 4,
      comment:
          'Passenger was respectful and ready at the pickup location.',
      date: 'November 18, 2026',
    ),

    FeedbackReview(
      id: 'REV-003',
      reviewerName: 'Maria Reyes',
      reviewerRole: 'Student',
      reviewedUserName: 'Carlo Mendoza',
      reviewedUserRole: 'Driver',
      rating: 5,
      comment:
          'Safe driving and excellent communication throughout the trip.',
      date: 'November 17, 2026',
    ),

    FeedbackReview(
      id: 'REV-004',
      reviewerName: 'Carlo Mendoza',
      reviewerRole: 'Driver',
      reviewedUserName: 'Maria Reyes',
      reviewedUserRole: 'Student',
      rating: 3,
      comment:
          'Passenger arrived a little late but the trip was completed.',
      date: 'November 17, 2026',
    ),

    FeedbackReview(
      id: 'REV-005',
      reviewerName: 'Ana Santos',
      reviewerRole: 'Student',
      reviewedUserName: 'James Garcia',
      reviewedUserRole: 'Driver',
      rating: 2,
      comment:
          'Driver was not very responsive during the pickup.',
      date: 'November 16, 2026',
      isReported: true,
      reportReason: 'Review was reported as misleading.',
    ),

    FeedbackReview(
      id: 'REV-006',
      reviewerName: 'James Garcia',
      reviewerRole: 'Driver',
      reviewedUserName: 'Ana Santos',
      reviewedUserRole: 'Student',
      rating: 5,
      comment:
          'Good passenger and polite during the ride.',
      date: 'November 16, 2026',
    ),

    FeedbackReview(
      id: 'REV-007',
      reviewerName: 'Peter Cruz',
      reviewerRole: 'Student',
      reviewedUserName: 'Mark Santos',
      reviewedUserRole: 'Driver',
      rating: 1,
      comment:
          'This review needs further moderation.',
      date: 'November 15, 2026',
      isReported: true,
      reportReason: 'Inappropriate language in feedback.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // SUMMARY COUNTS
  // ==========================================

  int get totalReviews => reviews.length;

  int get positiveReviews =>
      reviews.where((r) => r.rating >= 4).length;

  int get reportedReviews =>
      reviews.where(
        (r) => r.isReported && !r.reportReviewed,
      ).length;

  int get hiddenReviews =>
      reviews.where((r) => r.isHidden).length;

  double get averageRating {
    if (reviews.isEmpty) return 0;

    final total = reviews.fold<int>(
      0,
      (sum, review) => sum + review.rating,
    );

    return total / reviews.length;
  }

  // ==========================================
  // FILTER REVIEWS
  // ==========================================

  List<FeedbackReview> get filteredReviews {
    return reviews.where((review) {
      bool matchesFilter = true;

      switch (selectedFilter) {
        case 'Student Reviews':
          matchesFilter = review.reviewerRole == 'Student';
          break;

        case 'Driver Reviews':
          matchesFilter = review.reviewerRole == 'Driver';
          break;

        case 'Reported':
          matchesFilter =
              review.isReported && !review.reportReviewed;
          break;

        case 'Hidden':
          matchesFilter = review.isHidden;
          break;

        default:
          matchesFilter = true;
      }

      final query = searchQuery.toLowerCase();

      final matchesSearch =
          review.reviewerName.toLowerCase().contains(query) ||
          review.reviewedUserName.toLowerCase().contains(query) ||
          review.id.toLowerCase().contains(query) ||
          review.comment.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  // ==========================================
  // REVIEW DETAILS
  // ==========================================

  void showReviewDetails(FeedbackReview review) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Text(
            'Review Details',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          content: SizedBox(
            width: 420,

            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // REVIEW ID

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        review.id,
                        style: const TextStyle(
                          color: ratingPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      if (review.isHidden)
                        const _ReviewBadge(
                          label: 'Hidden',
                          color: Colors.orange,
                        )
                      else if (review.isReported &&
                          !review.reportReviewed)
                        const _ReviewBadge(
                          label: 'Reported',
                          color: Colors.red,
                        )
                      else
                        const _ReviewBadge(
                          label: 'Visible',
                          color: Colors.green,
                        ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  const Divider(),

                  // REVIEWER INFORMATION

                  const Text(
                    'Reviewer Information',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _RatingDetailRow(
                    label: 'Reviewer',
                    value: review.reviewerName,
                  ),

                  _RatingDetailRow(
                    label: 'Reviewer Type',
                    value: review.reviewerRole,
                  ),

                  const SizedBox(height: 14),

                  const Divider(),

                  // REVIEWED USER

                  const Text(
                    'Reviewed User',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _RatingDetailRow(
                    label: 'Name',
                    value: review.reviewedUserName,
                  ),

                  _RatingDetailRow(
                    label: 'Account Type',
                    value: review.reviewedUserRole,
                  ),

                  const SizedBox(height: 14),

                  const Divider(),

                  // RATING

                  const Text(
                    'Rating Given',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      _StarRating(rating: review.rating),

                      const SizedBox(width: 8),

                      Text(
                        '${review.rating}/5',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // COMMENT

                  const Text(
                    'Written Feedback',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: ratingBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      review.comment.isEmpty
                          ? 'No written feedback provided.'
                          : review.comment,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  _RatingDetailRow(
                    label: 'Date Submitted',
                    value: review.date,
                  ),

                  // REPORT INFORMATION

                  if (review.isReported) ...[
                    const SizedBox(height: 14),

                    const Divider(),

                    const Text(
                      'Report Information',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      review.reportReason.isEmpty
                          ? 'No report reason provided.'
                          : review.reportReason,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      review.reportReviewed
                          ? 'Report reviewed by Admin.'
                          : 'Report requires Admin review.',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),

            if (review.isReported && !review.reportReviewed)
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  setState(() {
                    review.reportReviewed = true;
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Report marked as reviewed.',
                      ),
                    ),
                  );
                },
                child: const Text('Mark Reviewed'),
              ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                setState(() {
                  review.isHidden = !review.isHidden;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      review.isHidden
                          ? 'Review hidden successfully.'
                          : 'Review restored successfully.',
                    ),
                  ),
                );
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: review.isHidden
                    ? Colors.green
                    : Colors.red,
                foregroundColor: Colors.white,
              ),

              child: Text(
                review.isHidden
                    ? 'Restore Review'
                    : 'Hide Review',
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // BUILD PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ratingBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,

        title: const Text(
          'Ratings & Feedback',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1100,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Manage Ratings & Feedback',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Monitor user ratings, reviews, and reported feedback.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 22),

                // SUMMARY CARDS

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _RatingSummaryCard(
                      title: 'Total Reviews',
                      value: totalReviews.toString(),
                      icon: Icons.rate_review_outlined,
                      color: ratingPurple,
                    ),

                    _RatingSummaryCard(
                      title: 'Average Rating',
                      value: averageRating.toStringAsFixed(1),
                      icon: Icons.star,
                      color: ratingGold,
                    ),

                    _RatingSummaryCard(
                      title: 'Positive Reviews',
                      value: positiveReviews.toString(),
                      icon: Icons.thumb_up_outlined,
                      color: Colors.green,
                    ),

                    _RatingSummaryCard(
                      title: 'Reported Reviews',
                      value: reportedReviews.toString(),
                      icon: Icons.flag_outlined,
                      color: Colors.red,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // SEARCH FIELD

                TextField(
                  controller: _searchController,

                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },

                  decoration: InputDecoration(
                    hintText:
                        'Search reviewer, user, review ID or feedback...',

                    prefixIcon: const Icon(
                      Icons.search,
                      color: ratingPurple,
                    ),

                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();

                              setState(() {
                                searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFECEAF2),
                      ),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFECEAF2),
                      ),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: ratingPurple,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // FILTER SECTION

                const Text(
                  'Review Categories',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _filterChip('All'),
                    _filterChip('Student Reviews'),
                    _filterChip('Driver Reviews'),
                    _filterChip('Reported'),
                    _filterChip('Hidden'),
                  ],
                ),

                const SizedBox(height: 22),

                // REVIEW LIST HEADER

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'User Reviews',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      '${filteredReviews.length} reviews found',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                // REVIEW LIST

                if (filteredReviews.isEmpty)
                  _emptyState()
                else
                  ...filteredReviews.map(
                    (review) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: 11,
                      ),

                      child: _ReviewCard(
                        review: review,
                        onTap: () {
                          showReviewDetails(review);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // FILTER CHIP
  // ==========================================

  Widget _filterChip(String filter) {
    final selected = selectedFilter == filter;

    return ChoiceChip(
      label: Text(filter),
      selected: selected,

      selectedColor: const Color(0xFFECE4FF),
      backgroundColor: Colors.white,

      labelStyle: TextStyle(
        color: selected ? ratingPurple : Colors.black54,
        fontSize: 11,
        fontWeight:
            selected ? FontWeight.bold : FontWeight.normal,
      ),

      onSelected: (_) {
        setState(() {
          selectedFilter = filter;
        });
      },
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFECEAF2),
        ),
      ),

      child: const Column(
        children: [
          Icon(
            Icons.rate_review_outlined,
            size: 48,
            color: Colors.grey,
          ),

          SizedBox(height: 12),

          Text(
            'No reviews found',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          SizedBox(height: 5),

          Text(
            'Try changing your search or filter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// SUMMARY CARD
// ==========================================

class _RatingSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _RatingSummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 165,

      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFECEAF2),
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,

            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),

            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// REVIEW CARD
// ==========================================

class _ReviewCard extends StatelessWidget {
  final FeedbackReview review;
  final VoidCallback onTap;

  const _ReviewCard({
    required this.review,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),

        child: Container(
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: const Color(0xFFECEAF2),
            ),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // REVIEWER HEADER

              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: const Color(0xFFF0EAFF),

                    child: Text(
                      review.initials,
                      style: const TextStyle(
                        color: ratingPurple,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  const SizedBox(width: 11),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.reviewerName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          '${review.reviewerRole} · ${review.id}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (review.isHidden)
                    const _ReviewBadge(
                      label: 'Hidden',
                      color: Colors.orange,
                    )
                  else if (review.isReported &&
                      !review.reportReviewed)
                    const _ReviewBadge(
                      label: 'Reported',
                      color: Colors.red,
                    )
                  else
                    const _ReviewBadge(
                      label: 'Visible',
                      color: Colors.green,
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // STAR RATING

              Row(
                children: [
                  _StarRating(rating: review.rating),

                  const SizedBox(width: 7),

                  Text(
                    '${review.rating}.0 / 5',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // REVIEWED USER

              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),

                  children: [
                    const TextSpan(text: 'Rated '),

                    TextSpan(
                      text: '${review.reviewedUserRole}: ',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ratingPurple,
                      ),
                    ),

                    TextSpan(text: review.reviewedUserName),
                  ],
                ),
              ),

              const SizedBox(height: 9),

              // REVIEW COMMENT

              Text(
                review.comment,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 11),

              const Divider(height: 1),

              const SizedBox(height: 10),

              // DATE AND ACTION

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      review.date,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ),

                  const Text(
                    'View Details',
                    style: TextStyle(
                      color: ratingPurple,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: ratingPurple,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// STAR RATING
// ==========================================

class _StarRating extends StatelessWidget {
  final int rating;

  const _StarRating({
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating
              ? Icons.star
              : Icons.star_border,
          color: ratingGold,
          size: 17,
        );
      }),
    );
  }
}

// ==========================================
// REVIEW STATUS BADGE
// ==========================================

class _ReviewBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _ReviewBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ==========================================
// REVIEW DETAIL ROW
// ==========================================

class _RatingDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _RatingDetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

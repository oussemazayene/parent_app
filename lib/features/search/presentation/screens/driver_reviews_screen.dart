import 'package:flutter/material.dart';
import 'package:parent_app/core/network/api_client.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/home/data/drivers_repository.dart';
import 'package:parent_app/features/home/data/models/driver_model.dart';
import 'package:parent_app/features/search/data/models/review_model.dart';

class DriverReviewsScreen extends StatefulWidget {
  const DriverReviewsScreen({super.key});

  @override
  State<DriverReviewsScreen> createState() => _DriverReviewsScreenState();
}

class _DriverReviewsScreenState extends State<DriverReviewsScreen> {
  final driversRepository = DriversRepository();

  DriverModel? driver;
  Future<List<ReviewModel>>? reviewsFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (driver == null) {
      driver = ModalRoute.of(context)?.settings.arguments as DriverModel?;
      if (driver != null) {
        reviewsFuture = driversRepository.getReviews(driver!.id);
      }
    }
  }

  void loadReviews() {
    setState(() {
      reviewsFuture = driversRepository.getReviews(driver!.id);
    });
  }

  Future<void> writeReview() async {
    final commentController = TextEditingController();
    int rating = 5;

    final sent = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text("Rate this driver"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (index) => IconButton(
                    icon: Icon(
                      index < rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () => setDialogState(() => rating = index + 1),
                  ),
                ),
              ),
              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: "Your comment (optional)",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffBFA58A),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                "Send",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );

    final comment = commentController.text;
    commentController.dispose();
    if (sent != true || !mounted) return;

    try {
      await driversRepository.addReview(
        driver!.id,
        rating: rating,
        comment: comment,
      );
      if (!mounted) return;
      showMessage(context, "Thank you for your review!");
      loadReviews();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final driver = this.driver;

    if (driver == null) {
      return const Scaffold(
        body: Center(child: Text("Driver information not found")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Driver Reviews",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xffBFA58A),
        onPressed: writeReview,
        icon: const Icon(Icons.rate_review, color: Colors.white),
        label: const Text(
          "Write a review",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: FutureBuilder<List<ReviewModel>>(
        future: reviewsFuture,
        builder: (context, snapshot) {
          return AsyncView<List<ReviewModel>>(
            snapshot: snapshot,
            onRetry: loadReviews,
            builder: (reviews) {
              final average = reviews.isEmpty
                  ? driver.rating
                  : (reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                          reviews.length)
                      .toStringAsFixed(1);

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 40,
                          backgroundColor: Color(0xffE9DDCF),
                          child: Icon(
                            Icons.person,
                            size: 45,
                            color: Color(0xff8B7565),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          driver.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "⭐ $average (${reviews.length} Reviews)",
                          style: const TextStyle(
                            fontSize: 17,
                            color: Color(0xff8B7565),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    "Parents Reviews",
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff6F5848),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (reviews.isEmpty)
                    const Text(
                      "No reviews yet. Be the first!",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ...reviews.map(
                    (review) => reviewCard(
                      review.authorName,
                      review.rating,
                      review.comment,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  static Widget reviewCard(
    String name,
    int rating,
    String comment,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xffE9DDCF),
                child: Icon(
                  Icons.person,
                  color: Color(0xff8B7565),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  rating,
                  (index) => const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              comment,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

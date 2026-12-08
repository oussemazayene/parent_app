import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/core/network/api_client.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/booking/data/bookings_repository.dart';
import 'package:parent_app/features/booking/data/models/booking_model.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final bookingsRepository = BookingsRepository();

  late Future<List<BookingModel>> bookingsFuture;

  @override
  void initState() {
    super.initState();
    bookingsFuture = bookingsRepository.getBookings();
  }

  void reload() {
    setState(() {
      bookingsFuture = bookingsRepository.getBookings();
    });
  }

  Future<void> cancelBooking(BookingModel booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Cancel booking?"),
        content: Text(
          "Cancel the trip with ${booking.driverName} on ${booking.date} at ${booking.time}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              "Yes, cancel",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    try {
      await bookingsRepository.cancelBooking(booking.id);
      if (!mounted) return;
      showMessage(context, "Booking cancelled");
      reload();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xff6F5848),
        ),
        title: const Text(
          "My Bookings",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<BookingModel>>(
        future: bookingsFuture,
        builder: (context, snapshot) {
          return AsyncView<List<BookingModel>>(
            snapshot: snapshot,
            onRetry: reload,
            builder: (bookings) {
              return RefreshIndicator(
                color: const Color(0xffBFA58A),
                onRefresh: () async {
                  reload();
                  await bookingsFuture.catchError((_) => <BookingModel>[]);
                },
                child: bookings.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(
                            child: Text(
                              "No bookings yet.\nFind a driver from the home screen.",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: bookings.length,
                        itemBuilder: (context, index) {
                          return bookingCard(
                            context,
                            bookings[index],
                          );
                        },
                      ),
              );
            },
          );
        },
      ),
    );
  }

  Widget bookingCard(
    BuildContext context,
    BookingModel booking,
  ) {
    Color statusColor;

    switch (booking.status) {
      case "Confirmed":
        statusColor = Colors.green;
        break;
      case "Pending":
        statusColor = Colors.orange;
        break;
      case "Cancelled":
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.blue;
    }

    return GestureDetector(
      onTap: () {
        // Pending and confirmed trips can be followed on the map.
        if (booking.canBeCancelled) {
          Navigator.pushNamed(
            context,
            AppRoutes.tracking,
            arguments: booking,
          ).then((_) {
            if (mounted) reload();
          });
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xffE9DDCF),
                  child: Icon(
                    Icons.person,
                    color: Color(0xff8B7565),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.driverName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        booking.car,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                if (booking.canBeCancelled)
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 18,
                    color: Color(0xffBFA58A),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            infoRow(Icons.child_care, booking.childName),
            const SizedBox(height: 10),
            infoRow(Icons.calendar_today, booking.date),
            const SizedBox(height: 10),
            infoRow(Icons.access_time, booking.time),
            const SizedBox(height: 10),
            infoRow(Icons.school, booking.destination),
            const SizedBox(height: 15),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    booking.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                if (booking.canBeCancelled)
                  TextButton(
                    onPressed: () => cancelBooking(booking),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: const Color(0xff8B7565),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    );
  }
}

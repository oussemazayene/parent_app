import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/features/home/data/models/driver_model.dart';
import 'package:parent_app/core/network/api_client.dart';
import 'package:parent_app/core/utils/date_format.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/booking/data/bookings_repository.dart';
import 'package:parent_app/features/children/data/children_repository.dart';
import 'package:parent_app/features/children/data/models/child_model.dart';

class BookingDetailsScreen extends StatefulWidget {
  const BookingDetailsScreen({super.key});

  @override
  State<BookingDetailsScreen> createState() =>
      _BookingDetailsScreenState();
}

class _BookingDetailsScreenState
    extends State<BookingDetailsScreen> {
  final TextEditingController pickupController =
      TextEditingController();

  final TextEditingController destinationController =
      TextEditingController();

  final TextEditingController notesController =
      TextEditingController();

  final bookingsRepository = BookingsRepository();

  final childrenRepository = ChildrenRepository();

  late Future<List<ChildModel>> childrenFuture;

  String? selectedChildId;

  DateTime? pickedDate;

  TimeOfDay? pickedTime;

  bool loading = false;


  @override
  void initState() {
    super.initState();
    childrenFuture = childrenRepository.getChildren();
  }
  String selectedDate = "Choose Date";
  String selectedTime = "Choose Time";

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> confirmBooking(DriverModel driver) async {

    if (selectedChildId == null ||
        pickupController.text.trim().isEmpty ||
        destinationController.text.trim().isEmpty ||
        pickedDate == null ||
        pickedTime == null) {
      showMessage(context, "Please complete all required fields.");
      return;
    }

    final time =
        "${pickedTime!.hour.toString().padLeft(2, '0')}:${pickedTime!.minute.toString().padLeft(2, '0')}";

    setState(() => loading = true);

    try {

      final booking = await bookingsRepository.createBooking(
        driverId: driver.id,
        childId: selectedChildId!,
        pickupAddress: pickupController.text,
        destination: destinationController.text,
        date: toApiDate(pickedDate!),
        time: time,
        notes: notesController.text,
      );

      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        AppRoutes.bookingSuccess,
        arguments: booking,
      );

    } on ApiException catch (e) {

      if (mounted) showMessage(context, e.message);

    } finally {

      if (mounted) setState(() => loading = false);

    }

  }


  @override
  Widget build(BuildContext context) {
    final driver =
        ModalRoute.of(context)!.settings.arguments as DriverModel;

    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xff6F5848),
        ),
        title: const Text(
          "Booking Details",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Selected Driver",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xff6F5848),
              ),
            ),

            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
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
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [

                        Text(
                          driver.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),

                        Text(driver.car),

                        Text(
                          driver.price,
                          style: const TextStyle(
                            color: Color(0xff8B7565),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Select Child",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            FutureBuilder<List<ChildModel>>(
              future: childrenFuture,
              builder: (context, snapshot) {
                return AsyncView<List<ChildModel>>(
                  snapshot: snapshot,
                  onRetry: () => setState(() {
                    childrenFuture = childrenRepository.getChildren();
                  }),
                  builder: (children) {
                    if (children.isEmpty) {
                      return const Text(
                        "Add a child first (Children tab).",
                        style: TextStyle(color: Colors.red),
                      );
                    }
                    selectedChildId ??= children.first.id;
                    return DropdownButtonFormField<String>(
                      initialValue: selectedChildId,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      items: children
                          .map(
                            (child) => DropdownMenuItem(
                              value: child.id,
                              child: Text(child.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedChildId = value;
                        });
                      },
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            TextField(
              controller: pickupController,
              decoration: InputDecoration(
                labelText: "Pickup Location",
                prefixIcon: const Icon(Icons.home),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: destinationController,
              decoration: InputDecoration(
                labelText: "Destination School",
                prefixIcon:
                    const Icon(Icons.school),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [

                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xffBFA58A),
                    ),
                    icon: const Icon(
                      Icons.calendar_today,
                      color: Colors.white,
                    ),
                    label: Text(
                      selectedDate,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                    onPressed: () async {

                      final date =
                          await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                      );

                      if (date != null) {
                        setState(() {
                          pickedDate = date;
                          selectedDate =
                              "${date.day}/${date.month}/${date.year}";
                        });
                      }
                    },
                  ),
                ),

              ],
            ),

            const SizedBox(height: 15),

            Row(
              children: [

                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xffBFA58A),
                    ),
                    icon: const Icon(
                      Icons.access_time,
                      color: Colors.white,
                    ),
                    label: Text(
                      selectedTime,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                    onPressed: () async {

                      final time =
                          await showTimePicker(
                        context: context,
                        initialTime:
                            TimeOfDay.now(),
                      );

                      if (time != null) {
                        setState(() {
                          pickedTime = time;
                          selectedTime =
                              time.format(context);
                        });
                      }
                    },
                  ),
                ),

              ],
            ),

            const SizedBox(height: 20),

            TextField(
              controller: notesController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: "Additional Notes",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 35),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xffBFA58A),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(15),
                  ),
                ),
                onPressed: loading ? null : () => confirmBooking(driver),
                child: Text(
                  loading ? "Sending..." : "Confirm Booking",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

          ],
        ),
      ),
    );
  }
}
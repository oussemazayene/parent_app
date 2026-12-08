import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/home/data/drivers_repository.dart';
import 'package:parent_app/features/home/data/models/driver_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final driversRepository = DriversRepository();

  final queryController = TextEditingController();
  final cityController = TextEditingController();

  /// "HH:mm" or null for any time.
  String? selectedTime;

  late Future<List<DriverModel>> driversFuture;

  @override
  void initState() {
    super.initState();
    driversFuture = driversRepository.getDrivers();
  }

  @override
  void dispose() {
    queryController.dispose();
    cityController.dispose();
    super.dispose();
  }

  void search() {
    FocusScope.of(context).unfocus();
    setState(() {
      driversFuture = driversRepository.getDrivers(
        query: queryController.text,
        city: cityController.text,
        time: selectedTime,
      );
    });
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 7, minute: 30),
    );
    if (time == null) return;
    selectedTime =
        "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
    search();
  }

  void clearFilters() {
    queryController.clear();
    cityController.clear();
    selectedTime = null;
    search();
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
          "Find a Driver",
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
              "Who will drive your child?",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xff6F5848),
              ),
            ),
            const SizedBox(height: 20),
            searchField(
              controller: queryController,
              icon: Icons.search,
              hint: "Driver name or car",
            ),
            const SizedBox(height: 15),
            searchField(
              controller: cityController,
              icon: Icons.location_city,
              hint: "City (e.g. Tunis, Ariana)",
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: pickTime,
                    child: filterBox(
                      icon: Icons.access_time,
                      text: selectedTime ?? "Any time",
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: GestureDetector(
                    onTap: clearFilters,
                    child: filterBox(
                      icon: Icons.filter_alt_off,
                      text: "Clear filters",
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              "Available Drivers",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xff6F5848),
              ),
            ),
            const SizedBox(height: 15),
            FutureBuilder<List<DriverModel>>(
              future: driversFuture,
              builder: (context, snapshot) {
                return AsyncView<List<DriverModel>>(
                  snapshot: snapshot,
                  onRetry: search,
                  builder: (drivers) {
                    if (drivers.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(10),
                        child: Text(
                          "No driver matches these filters.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }
                    return Column(
                      children: drivers
                          .map((driver) => driverCard(context, driver))
                          .toList(),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget searchField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => search(),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: const Color(0xffBFA58A),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget filterBox({
    required IconData icon,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xffBFA58A),
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(text)),
        ],
      ),
    );
  }

  Widget driverCard(
    BuildContext context,
    DriverModel driver,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 30,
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
                      driver.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    Text("${driver.car} • ${driver.city}"),
                    Text(
                      "⭐ ${driver.rating}   Available ${driver.availableTime}",
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    )
                  ],
                ),
              ),
              Text(
                driver.price,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xff8B7565),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffBFA58A),
              ),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.driverDetails,
                  arguments: driver,
                );
              },
              child: const Text(
                "View Details",
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

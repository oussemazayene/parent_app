import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/home/data/drivers_repository.dart';
import 'package:parent_app/features/home/data/models/driver_model.dart';
import 'package:parent_app/features/profile/data/models/user_model.dart';
import 'package:parent_app/features/profile/data/profile_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final driversRepository = DriversRepository();
  final profileRepository = ProfileRepository();

  late Future<List<DriverModel>> driversFuture;
  UserModel? user;

  @override
  void initState() {
    super.initState();
    driversFuture = driversRepository.getDrivers();
    loadUser();
  }

  void loadData() {
    setState(() {
      driversFuture = driversRepository.getDrivers();
    });
    loadUser();
  }

  void loadUser() {
    profileRepository.getMe().then((value) {
      if (mounted) setState(() => user = value);
    }).catchError((_) {
      // The drivers list already shows connection errors.
    });
  }

  /// Opens a page and refreshes the home data when coming back.
  void openPage(String route) {
    Navigator.pushNamed(context, route).then((_) {
      if (mounted) loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "EduRide",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: Color(0xff8B7565),
            ),
            onPressed: () => openPage(AppRoutes.notifications),
          )
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xffBFA58A),
        onRefresh: () async {
          loadData();
          await driversFuture.catchError((_) => <DriverModel>[]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hello ${user?.firstName ?? 'Parent'} 👋",
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff6F5848),
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                "Find a safe driver for your child",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 25),
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xffE9DDCF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.search,
                      size: 45,
                      color: Color(0xff8B7565),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xffBFA58A),
                      ),
                      onPressed: () => openPage(AppRoutes.search),
                      child: const Text(
                        "Search Available Drivers",
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    )
                  ],
                ),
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
                    onRetry: loadData,
                    builder: (drivers) {
                      if (drivers.isEmpty) {
                        return const Text("No drivers available right now.");
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...drivers.map((driver) => driverCard(context, driver)),
                          const SizedBox(height: 30),
                          const Text(
                            "Driver Location",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xff6F5848),
                            ),
                          ),
                          const SizedBox(height: 15),
                          driversMap(drivers),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xffBFA58A),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) openPage(AppRoutes.booking);
          if (index == 2) openPage(AppRoutes.children);
          if (index == 3) openPage(AppRoutes.profile);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Bookings",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.child_care),
            label: "Children",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }

  /// Google Map with one marker per online driver.
  Widget driversMap(List<DriverModel> drivers) {
    final online = drivers.where((d) => d.isOnline).toList();
    final center = online.isNotEmpty
        ? LatLng(online.first.latitude, online.first.longitude)
        : const LatLng(36.8065, 10.1815); // Tunis

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 220,
        width: double.infinity,
        child: GoogleMap(
          initialCameraPosition: CameraPosition(target: center, zoom: 11),
          zoomControlsEnabled: false,
          myLocationButtonEnabled: false,
          markers: online
              .map(
                (driver) => Marker(
                  markerId: MarkerId(driver.id),
                  position: LatLng(driver.latitude, driver.longitude),
                  infoWindow: InfoWindow(
                    title: driver.name,
                    snippet: "${driver.car} • ${driver.price}",
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.driverDetails,
                      arguments: driver,
                    ),
                  ),
                ),
              )
              .toSet(),
        ),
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
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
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
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(driver.car),
                Text(
                  "Available: ${driver.availableTime}",
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                )
              ],
            ),
          ),
          ElevatedButton(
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
              "Book",
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          )
        ],
      ),
    );
  }
}

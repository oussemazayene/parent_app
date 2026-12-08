import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:parent_app/core/network/api_client.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/booking/data/bookings_repository.dart';
import 'package:parent_app/features/booking/data/models/booking_model.dart';
import 'package:parent_app/features/tracking/data/models/tracking_model.dart';
import 'package:url_launcher/url_launcher.dart';

/// Live position of the driver for one booking, refreshed every few seconds.
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  static const refreshEvery = Duration(seconds: 5);

  final bookingsRepository = BookingsRepository();

  BookingModel? booking;
  TrackingModel? tracking;
  String? error;
  Timer? timer;
  GoogleMapController? mapController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (booking == null) {
      booking = ModalRoute.of(context)?.settings.arguments as BookingModel?;
      if (booking != null) {
        refresh();
        timer = Timer.periodic(refreshEvery, (_) => refresh());
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    mapController?.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    try {
      final data = await bookingsRepository.getTracking(booking!.id);
      if (!mounted) return;
      setState(() {
        tracking = data;
        error = null;
      });
      mapController?.animateCamera(
        CameraUpdate.newLatLng(LatLng(data.driverLat, data.driverLng)),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => error = e.message);
    }
  }

  Future<void> callDriver(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    if (!await launchUrl(uri) && mounted) {
      showMessage(context, "Cannot open the phone app");
    }
  }

  @override
  Widget build(BuildContext context) {
    final tracking = this.tracking;

    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xff6F5848),
        ),
        title: const Text(
          "Live Tracking",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: booking == null
          ? const Center(child: Text("Open a booking to track its driver."))
          : tracking == null
              ? (error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(25),
                        child: Text(error!, textAlign: TextAlign.center),
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xffBFA58A),
                      ),
                    ))
              : Stack(
                  children: [
                    map(tracking),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: infoPanel(tracking),
                    ),
                  ],
                ),
    );
  }

  Widget map(TrackingModel tracking) {
    final driverPosition = LatLng(tracking.driverLat, tracking.driverLng);
    final pickupPosition = LatLng(tracking.pickupLat, tracking.pickupLng);

    return GoogleMap(
      initialCameraPosition: CameraPosition(target: driverPosition, zoom: 14),
      onMapCreated: (controller) => mapController = controller,
      zoomControlsEnabled: false,
      myLocationButtonEnabled: false,
      // Leave room for the panel at the bottom.
      padding: const EdgeInsets.only(bottom: 260),
      markers: {
        Marker(
          markerId: const MarkerId('driver'),
          position: driverPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(title: tracking.driverName, snippet: tracking.car),
        ),
        Marker(
          markerId: const MarkerId('pickup'),
          position: pickupPosition,
          infoWindow: InfoWindow(title: "Pickup", snippet: tracking.pickupAddress),
        ),
      },
      polylines: {
        Polyline(
          polylineId: const PolylineId('route'),
          points: [driverPosition, pickupPosition],
          color: const Color(0xff8B7565),
          width: 4,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      },
    );
  }

  Widget infoPanel(TrackingModel tracking) {
    final statusText = switch (tracking.status) {
      'Pending' => "Waiting for the driver to accept",
      'Cancelled' => "This booking was cancelled",
      'Completed' => "This trip is completed",
      _ => tracking.arrived
          ? "The driver has arrived"
          : "Driver is ${tracking.distanceKm} km away",
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
                      tracking.driverName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(tracking.car),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: tracking.isOnline
                      ? Colors.green.shade100
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tracking.isOnline ? "Online" : "Offline",
                  style: TextStyle(
                    color: tracking.isOnline ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.location_on, color: Color(0xff8B7565)),
              const SizedBox(width: 10),
              Expanded(child: Text(statusText)),
            ],
          ),
          if (tracking.status == 'Confirmed' && !tracking.arrived) ...[
            const SizedBox(height: 15),
            Row(
              children: [
                const Icon(Icons.timer, color: Color(0xff8B7565)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Estimated arrival: ${tracking.etaMinutes} minutes",
                  ),
                ),
              ],
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(
              "Connection lost, retrying...",
              style: TextStyle(color: Colors.red.shade300, fontSize: 12),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffBFA58A),
              ),
              onPressed: () => callDriver(tracking.driverPhone),
              icon: const Icon(
                Icons.phone,
                color: Colors.white,
              ),
              label: const Text(
                "Call Driver",
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

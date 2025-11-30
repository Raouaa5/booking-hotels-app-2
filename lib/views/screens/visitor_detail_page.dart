// lib/views/screens/visitor/visitor_detail_page.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../models/hotel.dart';
import '../screens/login_screen.dart';

class VisitorDetailPage extends StatefulWidget {
  final String hotelId;

  const VisitorDetailPage({super.key, required this.hotelId});

  @override
  State<VisitorDetailPage> createState() => _VisitorDetailPageState();
}

class _VisitorDetailPageState extends State<VisitorDetailPage> {
  Hotel? hotel;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHotelDetail();
  }

  Future<void> _fetchHotelDetail() async {
    try {
      final url = Uri.parse('http://192.168.1.13:3000/api/hotels/${widget.hotelId}');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        setState(() {
          hotel = Hotel.fromJson(jsonData);
          isLoading = false;
        });
      } else {
        debugPrint('❌ Error fetching hotel: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint('🔥 Exception: $e');
      setState(() => isLoading = false);
    }
  }

  Widget _buildStars(int stars) {
    return Row(
      children: List.generate(
        5,
            (index) => Icon(
          index < stars ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildFacilities(List<String> facilities) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: facilities
          .map((f) => Chip(
        label: Text(f),
        backgroundColor: Colors.blue.shade100,
      ))
          .toList(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildReviewPlaceholder() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Reviews"),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            "No reviews yet. Be the first to review!",
            style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (hotel == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hotel not found')),
        body: const Center(child: Text('Aucun détail disponible')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(hotel!.name)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // MAIN IMAGE
            if (hotel!.imageUrl.isNotEmpty)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    child: hotel!.imageUrl.startsWith('http')
                        ? Image.network(
                      hotel!.imageUrl,
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                        : Image.asset(
                      hotel!.imageUrl,
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    right: 16,
                    top: 16,
                    child: CircleAvatar(
                      backgroundColor: Colors.black45,
                      child: IconButton(
                        icon: const Icon(Icons.favorite_border,
                            color: Colors.white),
                        onPressed: () {},
                      ),
                    ),
                  ),
                ],
              ),

            // DETAILS
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotel!.name,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hotel!.location,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStars(hotel!.stars),
                      Text(
                        "${hotel!.pricePerMonth.toStringAsFixed(2)} DT/night",
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  // Description
                  _buildSectionTitle("Description"),
                  Text(
                    hotel!.description,
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),

                  // Facilities
                  _buildSectionTitle("Facilities"),
                  _buildFacilities(hotel!.facilities),

                  const SizedBox(height: 24),

                  // MAKE RESERVATION -> LOGIN SCREEN
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Make Reservation',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Reviews Placeholder
                  _buildReviewPlaceholder(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// lib/screens/user/hotel_detail_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import '../../models/hotel.dart';

class HotelDetailPage extends StatefulWidget {
  final String hotelId;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int guests;

  const HotelDetailPage({
    Key? key,
    required this.hotelId,
    this.checkIn,
    this.checkOut,
    this.guests = 2,
  }) : super(key: key);

  @override
  State<HotelDetailPage> createState() => _HotelDetailPageState();
}

class _HotelDetailPageState extends State<HotelDetailPage> {
  Hotel? _hotel;
  bool _isLoading = true;
  String? _error;

  final String _baseUrl = 'http://192.168.1.13:3000/api/hotels';

  @override
  void initState() {
    super.initState();
    _loadHotel();
  }

  Future<void> _loadHotel() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/${widget.hotelId}'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _hotel = Hotel.fromJson(data);
          _isLoading = false;
        });
      } else {
        throw Exception('Hôtel non trouvé');
      }
    } on SocketException {
      setState(() {
        _error = 'Pas de connexion internet';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Widget _buildImage(String imageUrl) {
    if (imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: 220,
          color: Colors.grey[300],
          child: Center(child: Icon(Icons.broken_image, color: Colors.grey)),
        ),
      );
    } else {
      return Image.asset(
        imageUrl,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: 220,
          color: Colors.grey[300],
          child: Center(
            child: Text("Image non trouvée",
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ),
        ),
      );
    }
  }

  Widget _buildFacilityTag(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyle(fontSize: 14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0, leading: BackButton()),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0, leading: BackButton()),
        body: Center(child: Text(_error!)),
      );
    }

    final hotel = _hotel!;
    final nights = widget.checkIn != null && widget.checkOut != null
        ? widget.checkOut!.difference(widget.checkIn!).inDays
        : 0;

    final estimatedPrice = hotel.calculateEstimatedPrice(
      checkIn: widget.checkIn,
      checkOut: widget.checkOut,
      guests: widget.guests,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        actions: [
          IconButton(
            icon: Icon(Icons.chat_bubble_outline, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),

      // 🔥 FIX: bottom bar detached → NO OVERFLOW EVER
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Total TND ${(estimatedPrice ?? 0.0).toStringAsFixed(0)}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  if (nights > 0)
                    Text(
                      'for $nights night${nights > 1 ? 's' : ''}',
                      style: TextStyle(color: Colors.grey),
                    )
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (widget.checkIn == null || widget.checkOut == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Veuillez sélectionner des dates.'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }
                Navigator.pushNamed(
                  context,
                  '/hotel-rooms',
                  arguments: {
                    'hotel': hotel,
                    'checkIn': widget.checkIn,
                    'checkOut': widget.checkOut,
                    'guests': widget.guests,
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF00AEEF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              ),
              child: Text("Select rooms", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),

      // 🔥 SAFE SCROLL VIEW FOR ALL CONTENT
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildImage(hotel.imageUrl),
              ),

              SizedBox(height: 16),

              Text(hotel.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text(hotel.location, style: TextStyle(color: Colors.grey[600])),

              SizedBox(height: 12),

              if (widget.checkIn != null && widget.checkOut != null)
                Container(
                  padding: EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "${widget.checkIn!.day}/${widget.checkIn!.month} → "
                        "${widget.checkOut!.day}/${widget.checkOut!.month} • ${widget.guests} guest${widget.guests > 1 ? 's' : ''}",
                    style: TextStyle(color: Colors.blue, fontSize: 12),
                  ),
                ),

              SizedBox(height: 22),

              Text(
                hotel.description,
                style: TextStyle(fontSize: 16, height: 1.5),
              ),

              SizedBox(height: 26),

              Text("HOTEL FACILITIES",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: hotel.facilities.map(_buildFacilityTag).toList(),
              ),

              SizedBox(height: 80), // space before bottom bar
            ],
          ),
        ),
      ),
    );
  }
}

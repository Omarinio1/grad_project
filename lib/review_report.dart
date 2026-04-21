import 'dart:io';
import 'package:flutter/material.dart';
import 'package:grad_project/api_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../success.dart';
import 'failed_screen.dart';

class ReviewSubmitScreen extends StatefulWidget {
  static const String routeName = "review_report";

  const ReviewSubmitScreen({super.key});

  @override
  State<ReviewSubmitScreen> createState() => _ReviewSubmitScreenState();
}

class _ReviewSubmitScreenState extends State<ReviewSubmitScreen> {
  bool _isLoading = false;

  Future<void> _submitReport(Map<String, dynamic> data) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiService.baseUrl}/complaints/'),
      );

      final headers = await ApiService.getHeaders();
      request.headers.addAll(headers);

      String desc = data['description'] ?? '';

      request.fields['title'] =
      desc.length > 20 ? desc.substring(0, 20) : desc;
      request.fields['description'] = data['description'];
      request.fields['date'] = data['date'];
      request.fields['location_address'] = data['location'];
      request.fields['priority'] = data['priority'].toLowerCase();

      int categoryId = 1;
      List types = data['types'] ?? [];
      String selectedType = types.isNotEmpty ? types.first : 'Roads';

      switch (selectedType) {
        case 'Roads':
          categoryId = 1;
          break;
        case 'Lights':
          categoryId = 2;
          break;
        case 'Clean':
          categoryId = 3;
          break;
        case 'Other':
          categoryId = 4;
          break;
      }

      request.fields['category'] = categoryId.toString();

      request.fields['latitude'] =
          double.parse(data['latitude'].toString()).toStringAsFixed(6);
      request.fields['longitude'] =
          double.parse(data['longitude'].toString()).toStringAsFixed(6);

      List<File> images = data['images'] ?? [];
      for (var img in images) {
        request.files.add(
          await http.MultipartFile.fromPath('media', img.path),
        );
      }

      var streamed = await request.send();
      var response = await http.Response.fromStream(streamed);
      var body = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          (body['code'] == 200 || body['code'] == 201)) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          ReportsubmittedScreen.routeName,
              (route) => false,
        );
      } else {
        // ❌ فشل من السيرفر
        Navigator.pushNamed(
          context,
          ReportUnsubmittedScreen.routeName,
        );
      }
    } catch (e) {
      // ❌ مفيش نت
      Navigator.pushNamed(
        context,
        ReportUnsubmittedScreen.routeName,
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final data =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
            {};

    if (data.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No Data Passed")),
      );
    }

    final images = data['images'] as List<File>;
    final types = data['types'] as List<String>;

    const double designWidth = 375.0;
    final double scale = MediaQuery.of(context).size.width / designWidth;

    final List<BoxShadow> cardShadows = [
      const BoxShadow(
        color: Color(0x26000000),
        offset: Offset(0, 2),
        blurRadius: 6,
        spreadRadius: 2,
      ),
      const BoxShadow(
        color: Color(0x4D000000),
        offset: Offset(0, 1),
        blurRadius: 2,
        spreadRadius: 0,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Review & Submit Report',
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding:
        EdgeInsets.symmetric(horizontal: 20 * scale, vertical: 10 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// PHOTO
            _buildSectionTitle('Photo', scale),
            _buildCard(
              shadows: cardShadows,
              scale: scale,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12 * scale),
                child: images.isNotEmpty
                    ? Image.file(images[0], fit: BoxFit.cover)
                    : const Center(child: Text("No Image")),
              ),
            ),

            SizedBox(height: 20 * scale),

            /// DESCRIPTION
            _buildSectionTitle('Describe Problem', scale),
            _buildCard(
              shadows: cardShadows,
              scale: scale,
              child: Text(
                data['description'],
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14 * scale,
                  height: 1.5,
                ),
              ),
            ),

            SizedBox(height: 20 * scale),

            /// TYPES
            _buildSectionTitle('Type', scale),
            _buildCard(
              shadows: cardShadows,
              scale: scale,
              child: Wrap(
                spacing: 10,
                children: types
                    .map((t) =>
                    _buildPill(t, isSelected: true, scale: scale))
                    .toList(),
              ),
            ),

            SizedBox(height: 20 * scale),

            /// DATE
            _buildLabel('Date', scale),
            _buildDisabledInput(data['date'], scale),

            SizedBox(height: 20 * scale),

            /// LOCATION
            _buildLabel('Location', scale),
            _buildDisabledInput(data['location'], scale),

            SizedBox(height: 20 * scale),

            /// PRIORITY
            _buildSectionTitle('Priority', scale),
            _buildCard(
              shadows: cardShadows,
              scale: scale,
              child: _buildPill(data['priority'],
                  isSelected: true, scale: scale),
            ),

            SizedBox(height: 30 * scale),


            /// BUTTONS
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white, // 👈 ده المهم
                      padding: EdgeInsets.symmetric(vertical: 16 * scale),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12 * scale),
                      ),
                    ),
                    child: const Text("Edit"),
                  ),
                ),
                SizedBox(width: 15 * scale),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF245FF6), Color(0xFF5EC4FA)],
                      ),
                      borderRadius: BorderRadius.circular(12 * scale),
                    ),
                    child: ElevatedButton(
                      onPressed:
                      _isLoading ? null : () => _submitReport(data),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white, // 👈 هنا كمان
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(vertical: 16 * scale),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Submit"),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, double scale) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8 * scale, left: 4 * scale),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16 * scale,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildLabel(String label, double scale) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8 * scale, left: 4 * scale),
      child: Text(
        label,
        style: TextStyle(fontSize: 14 * scale),
      ),
    );
  }

  Widget _buildCard(
      {required Widget child,
        required List<BoxShadow> shadows,
        required double scale}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16 * scale),
        boxShadow: shadows,
      ),
      child: child,
    );
  }

  Widget _buildPill(String text,
      {required bool isSelected, required double scale}) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: 20 * scale, vertical: 8 * scale),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFFD9F3FF)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(
          color: isSelected
              ? Colors.transparent
              : Colors.grey.shade300,
        ),
      ),
      child: Text(text),
    );
  }

  Widget _buildDisabledInput(String text, double scale) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
          horizontal: 16 * scale, vertical: 14 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(12 * scale),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        text,
        style: TextStyle(color: Colors.grey.shade400),
      ),
    );
  }
}
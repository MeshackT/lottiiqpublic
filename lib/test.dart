import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LottoPage extends StatefulWidget {
  const LottoPage({super.key});

  @override
  _LottoPageState createState() => _LottoPageState();
}

class _LottoPageState extends State<LottoPage> {
  bool isLoading = false;
  String message = '';

  Future<void> uploadLottoData() async {
    try {
      // Load the JSON file from assets
      final String response = await rootBundle.loadString('assets/lotto_numbers.json');
      final List<dynamic> data = json.decode(response);

      // Loop through each entry and upload to Firestore
      for (var entry in data) {
        await FirebaseFirestore.instance.collection('lotto').add({
          'documentId': entry['documentId'],
          'selectedNumbers': List<int>.from(entry['selectedNumbers']),
          'timestamp': Timestamp.fromDate(DateTime.parse(entry['timestamp'])),
          'userId': entry['userId'],
        });
      }

      print('✅ Lotto data uploaded successfully.');
    } catch (e) {
      print('❌ Error uploading lotto data: $e');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lotto Fetch & Store')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: isLoading
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text('Fetching latest Lotto numbers...'),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        uploadLottoData();
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('Fetch & Store Lotto Numbers'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (message.isNotEmpty)
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: message.startsWith('Error')
                              ? Colors.red
                              : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

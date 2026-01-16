import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:easy_localization/easy_localization.dart';
import 'package:rent_rest/data/base_url.dart';
import 'package:rent_rest/utils/token_loader.dart';
import 'package:rent_rest/views/widgets/landlord_edit_request_card.dart';

class LandlordEditRequestPage extends StatefulWidget {
  const LandlordEditRequestPage({super.key});

  @override
  State<LandlordEditRequestPage> createState() =>
      _LandlordEditRequestPageState();
}

class _LandlordEditRequestPageState extends State<LandlordEditRequestPage> {
  bool loading = true;
  List<Map<String, dynamic>> editRequests = [];
  String? error;

  @override
  void initState() {
    super.initState();
    _loadEditRequests();
  }

  Future<void> _loadEditRequests() async {
    final token = await loadToken();
    if (token == null) {
      setState(() {
        error = "Token not found".tr();
        loading = false;
      });
      return;
    }

    final url = Uri.parse(
      "${BaseUrl.base_url}api/indexLandLordApartmentsBooks",
    );

    try {
      final res = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        final List<Map<String, dynamic>> requests = [];
        for (var apartment in data) {
          for (var book in apartment['books']) {
            if (book['wantedToBeEdited'] == 1) {
              requests.add({"apartment": apartment, "book": book});
            }
          }
        }

        setState(() {
          editRequests = requests;
          loading = false;
        });
      } else {
        setState(() {
          error = "Failed to load edit requests".tr();
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(child: Text(error!));
    }

    if (editRequests.isEmpty) {
      return Center(child: Text("No edit requests found".tr()));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: editRequests.length,
      itemBuilder: (context, index) {
        final item = editRequests[index];
        return LandlordEditRequestCard(
          apartment: item['apartment'],
          book: item['book'],
          onReload: _loadEditRequests,
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import '../../data/apartment.dart';
import 'package:rent_rest/views/pages/apartment_details_page.dart';

class ApartmentCardWidget extends StatefulWidget {
  final Apartment apt;
  final bool showDelete;
  final VoidCallback? onDeleteTap;
  const ApartmentCardWidget({super.key, required this.apt, this.showDelete = false, this.onDeleteTap});

  @override
  State<ApartmentCardWidget> createState() => _ApartmentCardWidgetState();
}

class _ApartmentCardWidgetState extends State<ApartmentCardWidget> {

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ApartmentDetailPage(apartmentId: widget.apt.id,),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Image.network(
                widget.apt.image,
                width: double.infinity,
                height: 150,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.apt.description,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text("${widget.apt.city} • \$${(double.parse(widget.apt.price) * 30).toStringAsFixed(2)}"),
                      ],
                    ),
                  ),
                  if(widget.showDelete) IconButton(
                    onPressed: widget.onDeleteTap,
                    icon:Icon(Icons.delete, color: Colors.red,),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

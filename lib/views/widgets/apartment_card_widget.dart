import 'package:flutter/material.dart';
import '../../data/apartment.dart';

class ApartmentCardWidget extends StatefulWidget {
  final Apartment apt;
  final VoidCallback onTap;

  const ApartmentCardWidget({super.key, required this.apt, required this.onTap});

  @override
  State<ApartmentCardWidget> createState() => _ApartmentCardWidgetState();
}

class _ApartmentCardWidgetState extends State<ApartmentCardWidget> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),

      child: Card(
        color: isHovered ? Colors.black : Colors.white,
        elevation: isHovered ? 8 : 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(12)),
                /*child: Image.asset(
                  widget.apt.image,
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                ),*/
              ),

              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.apt.description,
                      style:
                      const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text("${widget.apt.city} • \$${widget.apt.price}"),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

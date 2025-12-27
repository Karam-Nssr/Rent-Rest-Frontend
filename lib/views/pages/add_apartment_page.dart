import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddApartmentPage extends StatefulWidget {
  const AddApartmentPage({super.key});

  @override
  State<AddApartmentPage> createState() => _AddApartmentPageState();
}

class _AddApartmentPageState extends State<AddApartmentPage> {

  final ImagePicker _picker = ImagePicker();

  Uint8List? apartmentImage;
  bool isAvailable = true;

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image =
    await _picker.pickImage(source: source, imageQuality: 80);
    if (image != null) {
      apartmentImage = await image.readAsBytes();
      setState(() {});
    }
  }

  void _removeImage() {
    apartmentImage = null;
    setState(() {});
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _optionTile(
              icon: Icons.camera_alt,
              title: 'Take Photo',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            _optionTile(
              icon: Icons.photo_library,
              title: 'Choose from Gallery',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (apartmentImage != null)
              _optionTile(
                icon: Icons.delete,
                title: 'Remove Photo',
                color: Colors.red,
                onTap: () {
                  Navigator.pop(context);
                  _removeImage();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F8FA),
      appBar: AppBar(
        title: const Text('Add Apartment'),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 9),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: apartmentImage != null
                        ? Image.memory(
                      apartmentImage!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                        : Image.network(
                      'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.teal,
                  child: IconButton(
                    icon: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 20),
                    onPressed: _showImageOptions,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            _buildCard(
              title: "Apartment Info",
              children: [
                _textField(label: "Description:",icon: Icons.description),
                _textField(
                  label: "Monthly Price:",
                  keyboardType: TextInputType.number,
                  icon: Icons.attach_money,
                ),
                _textField(label: "Location:", icon: Icons.location_on),
                _textField(
                  label: "Area (m²):",
                  keyboardType: TextInputType.number,
                  icon: Icons.square_foot,
                ),
              ],
            ),

            _buildCard(
              title: "Rooms Details",
              children: [
                _textField(
                  label: "Rooms Count:",
                  keyboardType: TextInputType.number,
                  icon: Icons.meeting_room,
                ),
                _textField(
                  label: "Beds Count:",
                  keyboardType: TextInputType.number,
                  icon: Icons.bed,
                ),
                _textField(
                  label: "Bathrooms Count:",
                  keyboardType: TextInputType.number,
                  icon: Icons.bathtub,
                ),
              ],
            ),

            // _buildCard(
            //   title: 'Owner Info',
            //   children: [
                // _textField(
                //     label: 'Owner Phone:',
                //     keyboardType: TextInputType.phone,
                //     icon: Icons.phone, iconColor: Colors.blue,
                // ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Availability',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle:
                  Text(isAvailable ? 'Available' : 'Not Available'),
                  activeColor: Colors.teal,
                  value: isAvailable,
                  onChanged: (value) {
                    setState(() => isAvailable = value);
                  },
                ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: const Text('Save Apartment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required String label,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    IconData? icon,
    Color? iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: label,
          prefixIcon: icon != null ? Icon(icon, color: Colors.blueGrey) : null,
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _optionTile({
    required IconData icon,
    required String title,
    Color color = Colors.teal,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      onTap: onTap,
    );
  }
}

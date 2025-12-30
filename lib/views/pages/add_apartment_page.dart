import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../manager/owner_create_appartment_cubit/owner_create_appartment_cubit.dart';

class AddApartmentPage extends StatelessWidget {
  const AddApartmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OwnerCreateAppartmentCubit(),
      child: Scaffold(
        backgroundColor: const Color(0xffF6F8FA),
        appBar: AppBar(
          title: const Text('Add Apartment'),
          backgroundColor: Colors.teal,
          elevation: 0,
        ),
        body: BlocBuilder<OwnerCreateAppartmentCubit, OwnerCreateAppartmentState>(
          builder: (context, state) {
            final cubit = context.watch<OwnerCreateAppartmentCubit>();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: cubit.apartmentImage != null
                            ? Image.memory(
                                cubit.apartmentImage!,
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
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.teal,
                        child: IconButton(
                          icon: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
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
                                        cubit.pickImage(ImageSource.camera);
                                      },
                                    ),
                                    _optionTile(
                                      icon: Icons.photo_library,
                                      title: 'Choose from Gallery',
                                      onTap: () {
                                        Navigator.pop(context);
                                        cubit.pickImage(ImageSource.gallery);
                                      },
                                    ),
                                    if (cubit.apartmentImage != null)
                                      _optionTile(
                                        icon: Icons.delete,
                                        title: 'Remove Photo',
                                        color: Colors.red,
                                        onTap: () {
                                          Navigator.pop(context);
                                          cubit.removeImage();
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildCard(
                    title: "Apartment Info",
                    children: [
                      _field(
                        "Description",
                        cubit.descriptionController,
                        Icons.description,
                      ),
                      _field(
                        "Monthly Price",
                        cubit.priceController,
                        Icons.attach_money,
                        TextInputType.number,
                      ),
                      _field(
                        "Area (m²)",
                        cubit.sizeController,
                        Icons.square_foot,
                        TextInputType.number,
                      ),
                    ],
                  ),
                  _buildCard(
                    title: "Rooms Details",
                    children: [
                      _field(
                        "Rooms Count",
                        cubit.roomNumberController,
                        Icons.meeting_room,
                        TextInputType.number,
                      ),
                      _field(
                        "Beds Count",
                        cubit.bedNumberController,
                        Icons.bed,
                        TextInputType.number,
                      ),
                      _field(
                        "Bathrooms Count",
                        cubit.bathNumberController,
                        Icons.bathtub,
                        TextInputType.number,
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Availability',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      cubit.isAvailable ? 'Available' : 'Not Available',
                    ),
                    activeColor: Colors.teal,
                    value: cubit.isAvailable,
                    onChanged: cubit.changeAvailability,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Furnished',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      cubit.isAvailable ? 'Furnished' : 'Not Furnished',
                    ),
                    activeColor: Colors.teal,
                    value: cubit.isAvailable,
                    onChanged: cubit.changeFurnished,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: cubit.createAppartment,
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
                      child: state is CreateAppartmentLoadingState
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Save Apartment'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required List<Widget> children}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    IconData icon, [
    TextInputType type = TextInputType.text,
  ]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          hintText: label,
          prefixIcon: Icon(icon, color: Colors.blueGrey),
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

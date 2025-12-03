import 'dart:typed_data' show Uint8List;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../manager/profile_cubit/profile_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({super.key});

  void _showImageOptions(BuildContext context) {
    final cubit = context.read<ProfileCubit>();

    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Take Photo'),
            onTap: () {
              Navigator.pop(context);
              cubit.pickProfileImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from Gallery'),
            onTap: () {
              Navigator.pop(context);
              cubit.pickProfileImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text('Remove Photo'),
            onTap: () {
              Navigator.pop(context);
              cubit.removeProfileImage();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.teal,
      ),

      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          Uint8List? profileImage;

          if (state is ProfileImageUpdated) profileImage = state.image;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children:
              [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 65,
                      backgroundImage: profileImage != null
                          ? MemoryImage(profileImage!)
                          : const NetworkImage(
                                  'https://i.pinimg.com/474x/15/0f/a8/150fa8800b0a0d5633abc1d1c4db3d87.jpg',
                                )
                                as ImageProvider,
                    ),

                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.teal,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () => _showImageOptions(context),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Text(
                  "User Name",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 35),

                // Row(
                //   children: [
                //     Expanded(
                //       child: Column(
                //         children: [
                //           const Text(
                //             'Front Side of ID',
                //             style: TextStyle(
                //               fontSize: 15,
                //               fontWeight: FontWeight.bold,
                //             ),
                //           ),
                //           const SizedBox(height: 5),
                //           GestureDetector(
                //             onTap: () {
                //               Navigator.push(
                //                 context,
                //                 MaterialPageRoute(
                //                   builder: (_) => const FullImagePage(
                //                     imagePath:
                //                         'https://i.imgur.com/5QFQ5Yk.png',
                //                   ),
                //                 ),
                //               );
                //             },
                //             child: Container(
                //               width: 280,
                //               height: 130,
                //               decoration: BoxDecoration(
                //                 color: Colors.grey[300],
                //                 borderRadius: BorderRadius.circular(4),
                //               ),
                //               child: Center(
                //                 child: Image.network(
                //                   'https://i.imgur.com/5QFQ5Yk.png',
                //                   width: 280,
                //                   height: 130,
                //                 ),
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ),
                //
                //     const SizedBox(width: 15),
                //
                //     // Expanded(
                //     //   child: Column(
                //     //     children: [
                //     //       const Text(
                //     //         'Back Side of ID',
                //     //         style: TextStyle(
                //     //           fontSize: 15,
                //     //           fontWeight: FontWeight.bold,
                //     //         ),
                //     //       ),
                //     //       const SizedBox(height: 5),
                //     //       GestureDetector(
                //     //         onTap: () {
                //     //           Navigator.push(
                //     //             context,
                //     //             MaterialPageRoute(
                //     //               builder: (_) => const FullImagePage(
                //     //                 imagePath:
                //     //                     'https://i.imgur.com/7cW6G3V.png',
                //     //               ),
                //     //             ),
                //     //           );
                //     //         },
                //     //         child: Container(
                //     //           width: 280,
                //     //           height: 130,
                //     //           decoration: BoxDecoration(
                //     //             color: Colors.grey[300],
                //     //             borderRadius: BorderRadius.circular(4),
                //     //           ),
                //     //           child: Center(
                //     //             child: Image.network(
                //     //               'https://i.imgur.com/7cW6G3V.png',
                //     //               width: 280,
                //     //               height: 130,
                //     //             ),
                //     //           ),
                //     //         ),
                //     //       ),
                //     //     ],
                //     //   ),
                //     // ),
                //   ],
                // ),

                const SizedBox(height: 50),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Date of birth:  15/7/2004",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 100),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Phone number:  0934577",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 160),

                ElevatedButton(
                  onPressed: () {

                    //Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 140, vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Logout",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rent_rest/data/notifiers.dart';
import 'package:rent_rest/views/pages/welcome_page.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../manager/profile_cubit/profile_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit()..getProfile(),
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
              onTap: () async {
                Navigator.pop(context);
                await cubit.pickProfileImage(ImageSource.camera);
                cubit.changeImage();
              },
            ),
            _optionTile(
              icon: Icons.photo_library,
              title: 'Choose from Gallery',
              onTap: () async {
                Navigator.pop(context);
                await cubit.pickProfileImage(ImageSource.gallery);
                cubit.changeImage();
              },
            ),
          ],
        ),
      ),
    );
  }

  static Widget _optionTile({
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Profile'),
      // ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          final cubit = context.read<ProfileCubit>();
          final profile = cubit.profileModel;

          Uint8List? profileImage;
          if (state is ProfileImageUpdated) profileImage = state.image;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 70,
                        backgroundImage: profileImage != null
                            ? MemoryImage(profileImage)
                            : NetworkImage(
                          profile?.personal_image_url ??
                              'https://i.pinimg.com/474x/15/0f/a8/150fa8800b0a0d5633abc1d1c4db3d87.jpg',
                        ) as ImageProvider,
                      ),
                    ),
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.teal,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 18),
                        onPressed: () => _showImageOptions(context),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  "${profile?.firstName ?? ''} ${profile?.lastName ?? ''}",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),
                Container(
                  width: 80,
                  decoration: BoxDecoration(
                    color: cubit.colors[cubit.profileModel?.status]?.withOpacity(.1),
                    // color: cubit.colors['inactive']?.withOpacity(.1),
                    borderRadius: BorderRadius.circular(30)
                  ),
                  child: Center(
                    child: Text(
                      cubit.profileModel?.status ?? '',
                      style: TextStyle(
                        color: cubit.colors[cubit.profileModel?.status],
                        // color: cubit.colors['inactive'],
                        fontWeight: FontWeight.w400,
                        fontSize: 15
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                _infoCard(
                  icon: Icons.phone,
                  label: "Phone Number".tr(),
                  value: profile?.phone ?? '--',
                ),
                _infoCard(
                  icon: Icons.email,
                  label: "Email".tr(),
                  value: profile?.email ?? '--',
                ),
                _infoCard(
                  icon: Icons.cake,
                  label: "Date of Birth".tr(),
                  value: profile?.birthDate ?? '--',
                ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: Text("Logout".tr()),
                    onPressed: () {
                      context.read<AuthBloc>().add(AuthLogoutRequested());
                      selectedPageNotifier.value = 0;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const WelcomePage()),
                            (route) => false,
                      );

                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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

  static Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal.withOpacity(0.1),
          child: Icon(icon, color: Colors.teal),
        ),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(value),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../manager/owner_apartment_cubit/owner_apartment_cubit.dart';
import '../manager/owner_create_appartment_cubit/owner_create_appartment_cubit.dart';

class AddApartmentPage extends StatelessWidget {
  const AddApartmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => OwnerCreateAppartmentCubit()),
        BlocProvider(create: (_) => OwnerApartmentCubit()..getCities()),
      ],
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(title: Text('Add Apartment'.tr())),
        body:
            BlocConsumer<
              OwnerCreateAppartmentCubit,
              OwnerCreateAppartmentState
            >(
              listener: (context, state) {
                if (state is OwnerCreateAppartmentValidationErrorState) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
                }
                if (state is CreateAppartmentFailureState) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              builder: (context, state) {
                final createCubit = context.watch<OwnerCreateAppartmentCubit>();
                final citiesCubit = context.watch<OwnerApartmentCubit>();

                final coverImage = createCubit.apartmentImages.isNotEmpty
                    ? createCubit.apartmentImages.first
                    : null;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: coverImage != null
                                ? Image.memory(
                                    coverImage,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    height: 200,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.06),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: theme.dividerColor.withValues(
                                          alpha: 0.18,
                                        ),
                                        width: 1,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.add_a_photo_outlined,
                                          size: 56,
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.45),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'Add at least one photo'.tr(),
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurface
                                                    .withValues(alpha: 0.60),
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: theme.colorScheme.primary,
                            child: IconButton(
                              icon: Icon(
                                Icons.camera_alt,
                                color: theme.colorScheme.onPrimary,
                              ),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                  builder: (_) => Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _optionTile(
                                        icon: Icons.camera_alt,
                                        title: 'Take Photo'.tr(),
                                        onTap: () {
                                          Navigator.pop(context);
                                          createCubit.pickImages(
                                            ImageSource.camera,
                                          );
                                        },
                                      ),
                                      _optionTile(
                                        icon: Icons.photo_library,
                                        title: 'Choose from Gallery'.tr(),
                                        onTap: () {
                                          Navigator.pop(context);
                                          createCubit.pickImages(
                                            ImageSource.gallery,
                                          );
                                        },
                                      ),
                                      if (createCubit
                                          .apartmentImages
                                          .isNotEmpty)
                                        _optionTile(
                                          icon: Icons.delete,
                                          title: 'Remove All Photos'.tr(),
                                          color: Colors.red,
                                          onTap: () {
                                            Navigator.pop(context);
                                            createCubit.clearImages();
                                          },
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      if (createCubit.apartmentImages.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 88,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: createCubit.apartmentImages.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.memory(
                                      createCubit.apartmentImages[index],
                                      width: 88,
                                      height: 88,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: InkWell(
                                      onTap: () =>
                                          createCubit.removeImageAt(index),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(
                                            alpha: 0.55,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      _buildCard(
                        theme,
                        title: "Apartment Info".tr(),
                        children: [
                          _cityDropdownFromApi(theme, createCubit, citiesCubit),
                          _typeDropdown(theme, createCubit),
                          _field(
                            theme,
                            "Description".tr(),
                            createCubit.descriptionController,
                            Icons.description,
                          ),
                          _field(
                            theme,
                            "Monthly Price".tr(),
                            createCubit.priceController,
                            Icons.attach_money,
                            TextInputType.number,
                          ),
                          _field(
                            theme,
                            "Area (m²)".tr(),
                            createCubit.sizeController,
                            Icons.square_foot,
                            TextInputType.number,
                          ),
                        ],
                      ),
                      _buildCard(
                        theme,
                        title: "Rooms Details".tr(),
                        children: [
                          _field(
                            theme,
                            "Rooms Count".tr(),
                            createCubit.roomNumberController,
                            Icons.meeting_room,
                            TextInputType.number,
                          ),
                          _field(
                            theme,
                            "Beds Count".tr(),
                            createCubit.bedNumberController,
                            Icons.bed,
                            TextInputType.number,
                          ),
                          _field(
                            theme,
                            "Bathrooms Count".tr(),
                            createCubit.bathNumberController,
                            Icons.bathtub,
                            TextInputType.number,
                          ),
                        ],
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Availability'.tr()),
                        subtitle: Text(
                          createCubit.isAvailable
                              ? 'Available'.tr()
                              : 'Not Available'.tr(),
                        ),
                        value: createCubit.isAvailable,
                        activeColor: theme.colorScheme.primary,
                        onChanged: createCubit.changeAvailability,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Furnished'.tr()),
                        subtitle: Text(
                          createCubit.isFurnished
                              ? 'Furnished'.tr()
                              : 'Not Furnished'.tr(),
                        ),
                        value: createCubit.isFurnished,
                        activeColor: theme.colorScheme.primary,
                        onChanged: createCubit.changeFurnished,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: state is CreateAppartmentLoadingState
                              ? null
                              : () => createCubit.createAppartment(
                                  context: context,
                                ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: state is CreateAppartmentLoadingState
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.6,
                                  ),
                                )
                              : Text(
                                  'Save Apartment'.tr(),
                                  style: TextStyle(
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
      ),
    );
  }

  Widget _cityDropdownFromApi(
    ThemeData theme,
    OwnerCreateAppartmentCubit createCubit,
    OwnerApartmentCubit citiesCubit,
  ) {
    final borderRadius = BorderRadius.circular(14);
    final baseBorderColor = theme.dividerColor.withValues(alpha: 0.22);
    final focusedBorderColor = theme.colorScheme.primary.withValues(
      alpha: 0.85,
    );

    final cities = citiesCubit.citiesModel;
    final isLoading = citiesCubit.state is GetCitiesLoadingState;
    final isFailed = citiesCubit.state is GetCitiesFailureState;

    if (createCubit.selectedCityId == null && cities.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (createCubit.selectedCityId == null) {
          createCubit.changeCity(cities.first.id ?? 0);
        }
      });
    }

    final selected = createCubit.selectedCityId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<int>(
        value: (cities.isNotEmpty && selected != null) ? selected : null,
        items: cities
            .map(
              (c) => DropdownMenuItem<int>(
                value: c.id,
                child: Text(
                  (c.name ?? '').toString().isEmpty ? 'City ${c.id}' : c.name!,
                ),
              ),
            )
            .toList(),
        onChanged: (v) {
          if (v != null) createCubit.changeCity(v);
        },
        decoration: InputDecoration(
          hintText: isLoading
              ? 'Loading cities...'.tr()
              : isFailed
              ? 'Failed to load cities'.tr()
              : 'City'.tr(),
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
          ),
          prefixIcon: Icon(
            Icons.location_city,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.70),
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceVariant.withValues(alpha: 0.35),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: baseBorderColor, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: baseBorderColor, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: focusedBorderColor, width: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _typeDropdown(ThemeData theme, OwnerCreateAppartmentCubit cubit) {
    final borderRadius = BorderRadius.circular(14);
    final baseBorderColor = theme.dividerColor.withValues(alpha: 0.22);
    final focusedBorderColor = theme.colorScheme.primary.withValues(
      alpha: 0.85,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        value: cubit.typeOptions.contains(cubit.selectedType)
            ? cubit.selectedType
            : cubit.typeOptions.first,
        items: cubit.typeOptions
            .map((t) => DropdownMenuItem<String>(value: t, child: Text(t)))
            .toList(),
        onChanged: (v) {
          if (v != null) cubit.changeType(v);
        },
        decoration: InputDecoration(
          hintText: 'Type'.tr(),
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
          ),
          prefixIcon: Icon(
            Icons.apartment,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.70),
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceVariant.withValues(alpha: 0.35),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: baseBorderColor, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: baseBorderColor, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: focusedBorderColor, width: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
    ThemeData theme, {
    required String title,
    required List<Widget> children,
  }) {
    final borderColor = theme.dividerColor.withValues(alpha: 0.18);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _field(
    ThemeData theme,
    String label,
    TextEditingController controller,
    IconData icon, [
    TextInputType type = TextInputType.text,
  ]) {
    final borderRadius = BorderRadius.circular(14);
    final baseBorderColor = theme.dividerColor.withValues(alpha: 0.22);
    final focusedBorderColor = theme.colorScheme.primary.withValues(
      alpha: 0.85,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          hintText: label,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
          ),
          prefixIcon: Icon(
            icon,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.70),
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceVariant.withValues(alpha: 0.35),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: baseBorderColor, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: baseBorderColor, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: focusedBorderColor, width: 1.4),
          ),
        ),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface,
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

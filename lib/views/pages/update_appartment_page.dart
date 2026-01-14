import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/models/apartment_details_model.dart';
import 'package:rent_rest/models/my_apartment_model.dart';
import 'package:rent_rest/views/manager/appartment_details_cubit/appartment_details_cubit.dart';
import 'package:rent_rest/views/manager/owner_apartment_cubit/owner_apartment_cubit.dart';
import 'package:rent_rest/views/manager/update_appartment_cubit/update_appartment_cubit.dart';
import '../landlord_widget_tree.dart';

class UpdateAppartmentPage extends StatelessWidget {
  const UpdateAppartmentPage({super.key, required this.appartmentModel});

  final MyAppartmentModel appartmentModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final descriptionController = TextEditingController(text: appartmentModel.description);
    final priceController = TextEditingController(text: appartmentModel.price);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => UpdateAppartmentCubit()
            ..isFurnished = appartmentModel.isFurnished == 1
            ..setInitialCity(appartmentModel.cityId),
        ),
        BlocProvider(create: (_) => OwnerApartmentCubit()..getCities()),
        BlocProvider(create: (_) => AppartmentDetailsCubit()..getApartmentDetails(id: appartmentModel.id ?? 0)),
      ],
      child: BlocConsumer<UpdateAppartmentCubit, UpdateAppartmentState>(
        listener: (context, state) {
          if (state is UpdateAppartmentSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Apartment updated successfully!'.tr())),
            );
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => LandlordWidgetTree()),
                  (Route<dynamic> route) => false,
            );
          } else if (state is UpdateAppartmentFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is DeleteMediaSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Image deleted'.tr())),
            );
            context.read<AppartmentDetailsCubit>().getApartmentDetails(id: appartmentModel.id ?? 0);
          } else if (state is DeleteMediaFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final updateCubit = context.watch<UpdateAppartmentCubit>();
          final citiesCubit = context.watch<OwnerApartmentCubit>();
          final detailsState = context.watch<AppartmentDetailsCubit>().state;


          final details = detailsState is AppartmentDetailsSuccessState
              ? detailsState.details
              : null;
          if (details?.cityId != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              updateCubit.setInitialCity(details!.cityId);
            });
          } else {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              updateCubit.setInitialCity(appartmentModel.cityId);
            });
          }

          final mediaList = (details?.media ?? [])
              .where((m) => (m.path ?? '').toString().isNotEmpty)
              .toList();

          final mainMedia = mediaList.firstWhere(
                (m) => (m.isMain ?? 0) == 1,
            orElse: () => mediaList.isNotEmpty ? mediaList.first : (details?.media?.isNotEmpty == true ? details!.media!.first : Media()),
          );

          final mainUrl = mainMedia.path?.toString() ?? '';

          return Scaffold(
            appBar: AppBar(
              title: Text('Update Apartment'.tr()),
            ),
            body: Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _imagesSection(theme, mainUrl, mediaList, updateCubit, state),
                    const SizedBox(height: 18),
                    // _cityDropdownFromApi(theme, updateCubit, citiesCubit),
                    _field(theme, 'Description'.tr(), descriptionController, Icons.description),
                    _field(theme, 'Price'.tr(), priceController, Icons.attach_money, TextInputType.number),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Furnished'.tr()),
                      subtitle: Text(updateCubit.isFurnished == true ? 'Furnished'.tr() : 'Not Furnished'.tr()),
                      value: updateCubit.isFurnished ?? false,
                      activeColor: theme.colorScheme.primary,
                      onChanged: updateCubit.changeFurnished,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: state is UpdateAppartmentLoadingState
                            ? null
                            : () {
                          if (descriptionController.text.isEmpty || priceController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Please fill all fields.'.tr())),
                            );
                            return;
                          }
                          if (updateCubit.selectedCityId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Please choose a city.'.tr())),
                            );
                            return;
                          }
                          updateCubit.updateAppartment(
                            appartmentID: appartmentModel.id ?? 0,
                            description: descriptionController.text,
                            price: priceController.text,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: state is UpdateAppartmentLoadingState
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                          'Update Apartment'.tr(),
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _imagesSection(
      ThemeData theme,
      String mainUrl,
      List<Media> mediaList,
      UpdateAppartmentCubit updateCubit,
      UpdateAppartmentState state,
      ) {
    final deletingId = state is DeleteMediaLoadingState ? state.mediaId : null;
    final canDelete = mediaList.length > 1;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: mainUrl.isNotEmpty
              ? Image.network(
            mainUrl,
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
          )
              : Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: theme.dividerColor.withOpacity(0.18)),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 52,
              color: theme.colorScheme.onSurface.withOpacity(0.45),
            ),
          ),
        ),
        if (mediaList.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: mediaList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final m = mediaList[index];
                final id = (m.id ?? 0) as int;
                final url = (m.path ?? '').toString();

                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        url,
                        width: 92,
                        height: 92,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (mediaList[index].isMain != 1)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: InkWell(
                          onTap: deletingId != null
                              ? null
                              : () => _confirmDelete(context, updateCubit, id),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.55),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: deletingId == id
                                ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(
                              Icons.delete,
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
      ],
    );
  }

  void _confirmDelete(BuildContext context, UpdateAppartmentCubit cubit, int mediaId) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text('Delete image'.tr()),
          content: Text('Are you sure you want to delete this image?'.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'.tr()),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context);
                cubit.deleteMedia(mediaId: mediaId, context: context, apartmentID: appartmentModel.id ?? 0);
              },
              child: Text('Delete'.tr()),
            ),
          ],
        );
      },
    );
  }
  Widget _cityDropdownFromApi(
      ThemeData theme,
      UpdateAppartmentCubit updateCubit,
      OwnerApartmentCubit citiesCubit,
      ) {
    final borderRadius = BorderRadius.circular(14);
    final baseBorderColor = theme.dividerColor.withOpacity(0.22);
    final focusedBorderColor = theme.colorScheme.primary.withOpacity(0.85);

    final cities = citiesCubit.citiesModel.where((c) => c.id != null).toList();
    final isLoading = citiesCubit.state is GetCitiesLoadingState;
    final isFailed = citiesCubit.state is GetCitiesFailureState;

    final ids = cities
        .map((c) => int.tryParse(c.id.toString()))
        .whereType<int>()
        .toSet();

    final selected = (updateCubit.selectedCityId != null && ids.contains(updateCubit.selectedCityId))
        ? updateCubit.selectedCityId
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<int>(
        value: selected,
        items: cities
            .map((c) {
          final id = int.tryParse(c.id.toString());
          if (id == null) return null;
          final name = (c.name ?? '').toString();
          return DropdownMenuItem<int>(
            value: id,
            child: Text(name.isEmpty ? 'City $id' : name),
          );
        })
            .whereType<DropdownMenuItem<int>>()
            .toList(),
        onChanged: (v) {
          if (v != null) updateCubit.changeCity(v);
        },
        decoration: InputDecoration(
          hintText: isLoading
              ? 'Loading cities...'.tr()
              : isFailed
              ? 'Failed to load cities'.tr()
              : 'City'.tr(),
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.55),
          ),
          prefixIcon: Icon(
            Icons.location_city,
            color: theme.colorScheme.onSurface.withOpacity(0.70),
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.35),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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


  Widget _field(
      ThemeData theme,
      String label,
      TextEditingController controller,
      IconData icon, [
        TextInputType type = TextInputType.text,
      ]) {
    final borderRadius = BorderRadius.circular(14);
    final baseBorderColor = theme.dividerColor.withOpacity(0.22);
    final focusedBorderColor = theme.colorScheme.primary.withOpacity(0.85);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          hintText: label,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.55),
          ),
          prefixIcon: Icon(
            icon,
            color: theme.colorScheme.onSurface.withOpacity(0.70),
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.35),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
}

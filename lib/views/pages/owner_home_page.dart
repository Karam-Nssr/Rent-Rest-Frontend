import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/models/my_apartment_model.dart';
import 'package:rent_rest/views/pages/add_apartment_page.dart';
import 'package:rent_rest/views/widgets/appartment_widget.dart';
import '../manager/owner_apartment_cubit/owner_apartment_cubit.dart';

class OwnerHomePage extends StatelessWidget {
  const OwnerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider<OwnerApartmentCubit>(
      create: (context) => OwnerApartmentCubit()..getApartment(),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: Colors.teal,
          icon: const Icon(Icons.add),
          label: Text('Add Apartment'.tr()),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddApartmentPage(),
              ),
            );
          },
        ),
        body: _apartmentsList(),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apartment,
              size: 90,
              color: theme.colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            Text(
              'No apartments yet'.tr(),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Start by adding your first apartment'.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _apartmentsList() {
    return BlocBuilder<OwnerApartmentCubit, OwnerApartmentState>(
      builder: (context, state) {
        final cubit = context.read<OwnerApartmentCubit>();

        if (state is GetAppartmentLoadingState) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is GetAppartmentFailureState) {
          return Center(
            child: Text(
              'Error loading apartments'.tr(),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          );
        }

        if (cubit.myAppartmentModel.isEmpty) {
          return _emptyState(context);
        }

        return ListView.builder(
          padding: const EdgeInsets.only(
            bottom: 90,
            left: 16,
            right: 16,
            top: 16,
          ),
          itemCount: cubit.myAppartmentModel.length,
          itemBuilder: (context, index) {
            final apt = cubit.myAppartmentModel[index];

            return AppartmentWidget(
              showDelete: true,
              onDeleteTap: () => cubit.deleteApartment(id: apt.id ?? 0),
              apt: MyAppartmentModel(
                mainImage: apt.mainImage,
                city: apt.city ?? '',
                bathNum: apt.bathNum,
                bedNum: apt.bedNum,
                size: apt.size,
                isAvailable: apt.isAvailable,
                isFurnished: apt.isFurnished,
                roomNum: apt.roomNum,
                description: apt.description ?? '',
                price: apt.price?.toString() ?? '',
                id: apt.id ?? 0,
              ),
            );
          },
        );
      },
    );
  }
}

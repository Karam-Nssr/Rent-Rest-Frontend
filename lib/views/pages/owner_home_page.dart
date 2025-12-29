import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/data/apartment.dart';
import 'package:rent_rest/views/manager/owner_apartment_cubit/owner_apartment_cubit.dart';
import 'package:rent_rest/views/pages/add_apartment_page.dart';
import 'package:rent_rest/views/widgets/apartment_card_widget.dart';

class OwnerHomePage extends StatelessWidget {
  const OwnerHomePage({super.key});

  // final bool hasApartments = true;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OwnerApartmentCubit>(
      create: (context) => OwnerApartmentCubit()..getApartment(),
      child: Scaffold(
        backgroundColor: const Color(0xffF6F8FA),
        appBar: AppBar(
          title: const Text('My Apartments'),
          backgroundColor: Colors.teal,
          elevation: 0,
        ),

        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: Colors.teal,
          icon: const Icon(Icons.add),
          label: const Text('Add Apartment'),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apartment,
              size: 90,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 20),
            const Text(
              'No apartments yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Start by adding your first apartment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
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
        if(state is GetAppartmentLoadingState){
          return Center(child: CircularProgressIndicator());
        }
        if(state is GetAppartmentFailureState){
          return Center(
            child: Text(
              'Error'
            ),
          );
        }

        if(context.read<OwnerApartmentCubit>().myAppartmentModel.isEmpty == true){
          return _emptyState(context);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: context.read<OwnerApartmentCubit>().myAppartmentModel.length ?? 0,
          itemBuilder: (context, index) {
            return ApartmentCardWidget(
              showDelete: true,
              onDeleteTap: () => context.read<OwnerApartmentCubit>().deleteApartment(id: context.read<OwnerApartmentCubit>().myAppartmentModel[index].id ?? 0),
              apt: Apartment(
                image: context.read<OwnerApartmentCubit>().myAppartmentModel[index].mainImage?.path ?? '',
                city: context.read<OwnerApartmentCubit>().myAppartmentModel[index].city ?? '',
                description: context.read<OwnerApartmentCubit>().myAppartmentModel[index].description ?? '',
                price: context.read<OwnerApartmentCubit>().myAppartmentModel[index].price.toString() ?? '',
                id: context.read<OwnerApartmentCubit>().myAppartmentModel[index].id ?? 0,
              ),
            );
          },
        );
      },
    );
  }
}

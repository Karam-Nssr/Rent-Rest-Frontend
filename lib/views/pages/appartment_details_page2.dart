import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/bloc/book/booking_state.dart';
import 'package:rent_rest/models/my_apartment_model.dart';
import 'package:rent_rest/views/pages/update_appartment_page.dart';
import 'package:rent_rest/views/widgets/apartment_header.dart';
import 'package:rent_rest/views/widgets/apartment_info.dart';
import 'package:rent_rest/views/manager/appartment_details_cubit/appartment_details_cubit.dart';
import 'package:easy_localization/easy_localization.dart';

class ApartmentDetailPage2 extends StatefulWidget {
  final MyAppartmentModel apartment;

  const ApartmentDetailPage2({super.key, required this.apartment});

  @override
  State<ApartmentDetailPage2> createState() => _ApartmentDetailPage2State();
}

class _ApartmentDetailPage2State extends State<ApartmentDetailPage2> {
  @override
  Widget build(BuildContext context) {
    final apt = widget.apartment;

    return BlocProvider(
      create: (_) => AppartmentDetailsCubit()..getApartmentDetails(id: apt.id ?? 0),
      child: BlocBuilder<AppartmentDetailsCubit, AppartmentDetailsState>(
        builder: (context, detailsState) {
          final details = detailsState is AppartmentDetailsSuccessState ? detailsState.details : null;
          final title = details?.description ?? apt.description ?? 'Apartment Details'.tr();

          if (detailsState is AddAppartmentSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Image added successfully'.tr())),
            );
          }

          if (detailsState is AddAppartmentFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(detailsState.message)),
            );
          }

          final images = (details?.media ?? [])
              .map((m) => (m.path ?? '').toString())
              .where((p) => p.isNotEmpty)
              .toList();

          final List<String> headerImages = (details?.media ?? [])
              .map((m) => (m.path ?? '').toString())
              .where((p) => p.isNotEmpty)
              .toList()
              .cast<String>();

          final List<String> fallbackImages = (apt.mainImage?.path ?? '').toString().isNotEmpty
              ? <String>[(apt.mainImage?.path ?? '').toString()]
              : <String>[];

          final List<String> imagesForHeader = headerImages.isNotEmpty ? headerImages : fallbackImages;

          final basePrice = (details?.price?.toDouble()) ?? (double.tryParse(apt.price ?? '0') ?? 0);
          final monthly = (basePrice * 30);

          final type = (details?.type ?? apt.type ?? '').toString();
          final ownerNumber = ( apt.ownerNumber ?? '').toString();
          final city = (details?.city ?? apt.city ?? '').toString();

          final bedNum = details?.bedNum ?? apt.bedNum ?? 0;
          final bathNum = details?.bathNum ?? apt.bathNum ?? 0;
          final roomNum = details?.roomNum ?? apt.roomNum ?? 0;
          final size = details?.size ?? apt.size ?? 0;

          final isAvailable = ((details?.isAvailable ?? apt.isAvailable ?? 0) == 1);
          final starsAvgRating = (details?.starsAvgStars ?? 0).toDouble();

          return Scaffold(
            appBar: AppBar(
              title: Text(title),
            ),
            body: detailsState is AppartmentDetailsLoadingState
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ApartmentHeader(
                    images: imagesForHeader,
                    isFavorite: false,
                    apartmentId: apt.id ?? 0,
                    isOwner: true,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "\$${monthly.toStringAsFixed(2)} / ${'Month'.tr()}",
                        style: const TextStyle(
                          fontSize: 22,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: (() {
                              switch (type.toLowerCase()) {
                                case 'villa':
                                  return Colors.deepPurple.shade300;
                                case 'suite':
                                  return Colors.teal.shade300;
                                case 'apartment':
                                  return Colors.blue.shade300;
                                default:
                                  return Colors.grey.shade400;
                              }
                            })(),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.home_work_rounded,
                              size: 21,
                              color: (() {
                                switch (type.toLowerCase()) {
                                  case 'villa':
                                    return Colors.deepPurple.shade400;
                                  case 'suite':
                                    return Colors.teal.shade400;
                                  case 'apartment':
                                    return Colors.blue.shade400;
                                  default:
                                    return Colors.grey.shade600;
                                }
                              })(),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              type.toUpperCase(),
                              style: TextStyle(
                                color: (() {
                                  switch (type.toLowerCase()) {
                                    case 'villa':
                                      return Colors.deepPurple.shade700;
                                    case 'suite':
                                      return Colors.teal.shade700;
                                    case 'apartment':
                                      return Colors.blue.shade700;
                                    default:
                                      return Colors.grey.shade700;
                                  }
                                })(),
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      context.read<BookingBloc>().add(
                        LoadApartmentBookings(apt.id ?? 0),
                      );
                      _showBookingsBottomSheet(context, type);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8EEF5),
                      foregroundColor: const Color(0xFF1F2A44),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                    ),
                    child: Text(
                      'View Existing Bookings'.tr(),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                  ApartmentInfo(
                    ownerNumber: ownerNumber,
                    city: city,
                    bedNum: bedNum,
                    bathNum: bathNum,
                    roomNum: roomNum,
                    size: size,
                    description: details?.description ?? apt.description ?? '',
                    isAvailable: isAvailable,
                    starsAvgRating: starsAvgRating,
                    isOwner: true,
                  ),
                ],
              ),
            ),
            bottomNavigationBar: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UpdateAppartmentPage(
                              appartmentModel: apt,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.teal),
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Update'.tr(),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final cubit = context.read<AppartmentDetailsCubit>();
                        await cubit.pickImage(ImageSource.gallery);
                        await cubit.addApartmentImage(context: context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.teal),
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Add Image'.tr(),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showBookingsBottomSheet(BuildContext context, String type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.4,
          minChildSize: 0.2,
          maxChildSize: 0.85,
          builder: (context, scrollController) {
            return BlocBuilder<BookingBloc, BookingState>(
              builder: (context, state) {
                if (state is BookingLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is BookingFailure) {
                  return Center(child: Text('Error: ${state.error}'));
                }
                if (state is BookingLoaded) {
                  final bookings = state.bookings.where((b) => b['status'] == 'booked').toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Bookings on this ${type.toLowerCase()}'.tr(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: bookings.isEmpty
                            ? Center(
                          child: Text(
                            'No booked dates yet.'.tr(),
                            style: const TextStyle(fontSize: 16),
                          ),
                        )
                            : ListView.builder(
                          controller: scrollController,
                          itemCount: bookings.length,
                          itemBuilder: (context, index) {
                            final b = bookings[index];
                            return ListTile(
                              leading: const Icon(Icons.event_busy),
                              title: Text(
                                '${b['startDate']} → ${b['endDate']}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text('Status: booked'.tr()),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox();
              },
            );
          },
        );
      },
    );
  }
}

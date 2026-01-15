import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:rent_rest/views/widgets/hero_widget.dart';
import 'package:rent_rest/views/widgets/apartment_card_widget.dart';
import '../../data/apartment.dart';
import '../../data/base_url.dart';
import '../../data/locations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _token;

  static const double MIN_PRICE = 0;
  static const double MAX_PRICE = 500;
  static const double MIN_SIZE = 20;
  static const double MAX_SIZE = 500;

  String selectedType = 'All';

  RangeValues priceRange = const RangeValues(MIN_PRICE, MAX_PRICE);
  RangeValues sizeRange = const RangeValues(MIN_SIZE, MAX_SIZE);

  int roomNum = 0;
  int stars = 0;

  bool isFurnished = false;
  bool isAvailable = false;

  List<String> selectedGovernorates = [];
  List<String> selectedCities = [];

  int _currentPage = 1;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  List<Apartment> _apartments = [];

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadToken();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        fetchApartments(loadMore: true);
      }
    });
  }


  void _loadToken() async {
    final storage = FlutterSecureStorage();
    final token = await storage.read(key: "Token");

    setState(() {
      _token = token;
      _currentPage = 1;
      _hasMore = true;
    });

    fetchApartments();
  }


  Future<void> _refreshApartments() async {
    _currentPage = 1;
    _hasMore = true;
    await fetchApartments();
  }


  Future<void> fetchApartments({bool loadMore = false}) async {
    if (_token == null || _isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    final Map<String, List<String>> query = {
      'page': [_currentPage.toString()],
    };

    if (selectedType != 'All') query['type'] = [selectedType.toLowerCase()];
    if (priceRange.start > MIN_PRICE) query['min_price'] = [priceRange.start.toInt().toString()];
    if (priceRange.end < MAX_PRICE) query['max_price'] = [priceRange.end.toInt().toString()];
    if (sizeRange.start > MIN_SIZE) query['min_size'] = [sizeRange.start.toInt().toString()];
    if (sizeRange.end < MAX_SIZE) query['max_size'] = [sizeRange.end.toInt().toString()];
    if (roomNum > 0) query['roomNum'] = [roomNum.toString()];
    if (stars > 0) query['stars'] = [stars.toString()];
    if (isFurnished) query['is_furnished'] = ['1'];
    if (isAvailable) query['is_available'] = ['1'];
    if (selectedGovernorates.isNotEmpty) query['governorate[]'] = selectedGovernorates;
    if (selectedCities.isNotEmpty) query['city[]'] = selectedCities;

    final uri = Uri.parse("${BaseUrl.base_url}api/apartment")
        .replace(queryParameters: query);

    final response = await http.get(
      uri,
      headers: {
        "Authorization": "Bearer $_token",
        "Accept": "application/json",
      },
    );

    print("Fetching page $_currentPage");

    print(response.body);
    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final List data = jsonData['data'];
      final int currentPage = jsonData['current_page'];
      final int lastPage = jsonData['last_page'];

      print(lastPage);
      final newApartments =
      data.map((e) => Apartment.fromJson(e)).toList();

      setState(() {
        if (!loadMore) _apartments.clear();

        _apartments.addAll(newApartments);
        _currentPage = currentPage + 1;
        _hasMore = currentPage < lastPage;
        _isLoadingMore = false;
      });

    } else {
      _isLoadingMore = false;
      throw Exception("Failed to load apartments");
    }
  }


  Widget _topTypeChip(String label) {
    return ChoiceChip(
      label: Text(label),
      selected: selectedType == label,
      onSelected: (_) {
        setState(() {
          selectedType = label;

          if (label == 'All') {
            priceRange = const RangeValues(MIN_PRICE, MAX_PRICE);
            sizeRange = const RangeValues(MIN_SIZE, MAX_SIZE);
            roomNum = 0;
            stars = 0;
            isFurnished = false;
            isAvailable = false;
          }
          _currentPage = 1;
          _hasMore = true;
          fetchApartments();

        });
      },
    );
  }


  void _openFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final availableCities = selectedGovernorates
                .expand((gov) => syrianGovernorates[gov] ?? [])
                .toSet()
                .toList();
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const Center(
                      child: Text(
                        "Filter Apartments",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text("Governorate"),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: syrianGovernorates.keys.map((gov) {
                        final selected = selectedGovernorates.contains(gov);

                        return FilterChip(
                          label: Text(gov),
                          selected: selected,
                          onSelected: (value) {
                            setModalState(() {
                              if (value) {
                                selectedGovernorates.add(gov);
                              } else {
                                selectedGovernorates.remove(gov);
                                selectedCities.removeWhere(
                                      (c) => syrianGovernorates[gov]!.contains(c),
                                );
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),

                    if (selectedGovernorates.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Text("City"),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: availableCities.map((city) {
                          final selected = selectedCities.contains(city);

                          return FilterChip(
                            label: Text(city),
                            selected: selected,
                            onSelected: (value) {
                              setModalState(() {
                                if (value) {
                                  selectedCities.add(city);
                                } else {
                                  selectedCities.remove(city);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],

                    const Text("Price Range"),
                    RangeSlider(
                      values: priceRange,
                      min: MIN_PRICE,
                      max: MAX_PRICE,
                      divisions: 50,
                      labels: RangeLabels(
                        "\$${priceRange.start.toInt()}",
                        "\$${priceRange.end.toInt()}",
                      ),
                      onChanged: (value) {
                        setModalState(() => priceRange = value);
                      },
                    ),

                    const Text("Size (m²)"),
                    RangeSlider(
                      values: sizeRange,
                      min: MIN_SIZE,
                      max: MAX_SIZE,
                      divisions: 48,
                      labels: RangeLabels(
                        "${sizeRange.start.toInt()}",
                        "${sizeRange.end.toInt()}",
                      ),
                      onChanged: (value) {
                        setModalState(() => sizeRange = value);
                      },
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Rooms"),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                if (roomNum > 0) {
                                  setModalState(() => roomNum--);
                                }
                              },
                              icon: const Icon(Icons.remove),
                            ),
                            Text(roomNum.toString()),
                            IconButton(
                              onPressed: () {
                                setModalState(() => roomNum++);
                              },
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        )
                      ],
                    ),

                    const Text("Rating"),
                    Wrap(
                      children: List.generate(5, (index) {
                        return IconButton(
                          onPressed: () {
                            setModalState(() => stars = index + 1);
                          },
                          icon: Icon(
                            Icons.star,
                            color: index < stars ? Colors.amber : Colors.grey,
                          ),
                        );
                      }),
                    ),

                    SwitchListTile(
                      title: const Text("Furnished only"),
                      value: isFurnished,
                      onChanged: (val) {
                        setModalState(() => isFurnished = val);
                      },
                    ),

                    SwitchListTile(
                      title: const Text("Available only"),
                      value: isAvailable,
                      onChanged: (val) {
                        setModalState(() => isAvailable = val);
                      },
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _currentPage = 1;
                            _hasMore = true;
                            fetchApartments();

                          });
                          Navigator.pop(context);
                        },

                        child: const Text("Apply Filters"),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    if (_token == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: RefreshIndicator(
        onRefresh: _refreshApartments,
        child: ListView(
          controller: _scrollController,
          children: [
            const SizedBox(height: 10),
            const HeroWidget(title: 'Apartments'),
            const SizedBox(height: 10),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.filter_list, size: 28),
                    onPressed: () => _openFilterSheet(context),
                  ),

                  const SizedBox(width: 8),

                  Wrap(
                    spacing: 8,
                    children: [
                      _topTypeChip('All'),
                      _topTypeChip('Apartment'),
                      _topTypeChip('Villa'),
                      _topTypeChip('Suite'),
                    ],
                  ),
                ],
              ),
            ),


            if (_apartments.isEmpty && _isLoadingMore)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_apartments.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: Text("No apartments found")),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _apartments.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _apartments.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  return ApartmentCardWidget(
                    apt: _apartments[index],
                  );
                },
              ),

          ],
        ),
      ),
    );
  }

}

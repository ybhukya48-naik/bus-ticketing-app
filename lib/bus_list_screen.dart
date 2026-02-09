import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:bus_ticketing_app/seat_selection_screen.dart';
import 'package:bus_ticketing_app/services/bus_service.dart';
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:bus_ticketing_app/services/weather_service.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';

class BusListScreen extends StatefulWidget {
  final String? origin;
  final String? destination;
  final String? date;
  final String? busType;
  final double? minPrice;
  final double? maxPrice;

  const BusListScreen({
    super.key, 
    this.origin, 
    this.destination, 
    this.date,
    this.busType,
    this.minPrice,
    this.maxPrice,
  });

  @override
  State<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends State<BusListScreen> {
  late Future<List<Bus>> futureBuses;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _activeFilter = 'All';
  String _sortBy = 'Price'; // New: Price, Time, Rating
  String _selectedFilterTab = '';
  Map<String, dynamic>? _weatherData;

  void _fetchWeather() async {
    try {
      final weather = await WeatherService().getDestinationWeather(widget.origin ?? 'Bangalore');
      if (mounted) {
        setState(() {
          _weatherData = weather;
        });
      }
    } catch (e) {
      debugPrint('Error fetching weather in BusListScreen: $e');
    }
  }

  Future<List<Bus>> fetchBuses() async {
    final from = widget.origin ?? '';
    final to = widget.destination ?? '';
    
    // Show a message if it takes too long (server waking up)
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        // We can't easily check if the future is still pending without a custom wrapper,
        // but showing the message after 10s is generally safe for cold starts.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.serverWakingUp),
            duration: const Duration(seconds: 15),
          ),
        );
      }
    });

    try {
      // Use the BusService with origin and destination for backend filtering
      final buses = await BusService().fetchBuses(
        city: from.isNotEmpty ? from : null,
        origin: from.isNotEmpty ? from : null,
        destination: to.isNotEmpty ? to : null,
      );

      // Apply client-side filters
      return buses.where((bus) {
        bool typeMatch = true;
        if (widget.busType != null && widget.busType != 'All') {
          typeMatch = bus.busType.toLowerCase().contains(widget.busType!.toLowerCase());
        }

        bool priceMatch = true;
        double busPrice = double.tryParse(bus.price) ?? 0.0;
        if (widget.minPrice != null && widget.maxPrice != null) {
          priceMatch = busPrice >= widget.minPrice! && busPrice <= widget.maxPrice!;
        }

        return typeMatch && priceMatch;
      }).toList();
    } catch (e) {
      debugPrint('Error fetching buses in BusListScreen: $e');
      rethrow;
    }
  }

  void _selectSeats(Bus bus) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SeatSelectionScreen(bus: bus, date: widget.date ?? ''),
      ),
    );
  }

  void _showReviewsModal(BuildContext context, Bus bus) {
    final reviews = [
      {'user': 'Rahul K.', 'rating': 5, 'comment': 'Very punctual and clean bus. Highly recommended!', 'date': '2 days ago'},
      {'user': 'Sneha M.', 'rating': 4, 'comment': 'Good driving, but AC could have been better.', 'date': '1 week ago'},
      {'user': 'Vikram S.', 'rating': 5, 'comment': 'Smooth ride, reached destination on time.', 'date': '2 weeks ago'},
    ];

    Widget buildRatingProgress(int star, double progress) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Text('$star', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(width: 4),
            const Icon(Icons.star_rounded, size: 10, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
                  minHeight: 4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLocalizations.of(context)!.reviewsForBus(bus.busNumber), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                          const SizedBox(width: 4),
                          Text(AppLocalizations.of(context)!.ratingSummary(bus.rating, 124), style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 24),
              // Rating Summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Text(
                          bus.rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                        const Row(
                          children: [
                            Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                            Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                            Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                            Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                            Icon(Icons.star_half_rounded, color: Colors.orange, size: 16),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(AppLocalizations.of(context)!.reviewsCount(124), style: TextStyle(color: Colors.grey[500], fontSize: 10)),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        children: [
                          buildRatingProgress(5, 0.8),
                          buildRatingProgress(4, 0.15),
                          buildRatingProgress(3, 0.03),
                          buildRatingProgress(2, 0.01),
                          buildRatingProgress(1, 0.01),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 40),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    final review = reviews[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: const Color(0xFF6200EE).withValues(alpha: 0.1),
                                    child: Text(
                                      (review['user'] as String)[0],
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6200EE)),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(review['user'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Text(review['date'] as String, style: TextStyle(color: Colors.grey[400], fontSize: 10)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(5, (i) => Icon(
                              Icons.star_rounded, 
                              size: 14, 
                              color: i < (review['rating'] as int) ? Colors.orange : Colors.grey[300]
                            )),
                          ),
                          const SizedBox(height: 8),
                          Text(review['comment'] as String, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.feedbackSuccess)));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6200EE),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(AppLocalizations.of(context)!.writeReview),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    futureBuses = fetchBuses();
    _fetchWeather();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _selectedFilterTab = AppLocalizations.of(context)!.boardingPoints;
        });
      }
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  void _startVoiceSearch() {
    // Show a modern voice search overlay
    showModalBottomSheet(context:
      context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 300,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(AppLocalizations.of(context)!.listening, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54)),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF6200EE).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic_rounded, size: 48, color: Color(0xFF6200EE)),
            ),
            const SizedBox(height: 30),
            Text(AppLocalizations.of(context)!.voiceSearchHint, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
          ],
        ),
      ),
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.sortBy, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildSortItem('Price', Icons.payments_outlined),
            _buildSortItem('Rating', Icons.star_outline_rounded),
          ],
        ),
      ),
    );
  }

  Widget _buildSortItem(String type, IconData icon) {
    bool isSelected = _sortBy == type;
    String label = type;
    if (type == 'Price') label = AppLocalizations.of(context)!.priceSort;
    if (type == 'Rating') label = AppLocalizations.of(context)!.ratingSort;
    if (type == 'Time') label = AppLocalizations.of(context)!.timeSort;

    return ListTile(
      leading: Icon(icon, color: isSelected ? const Color(0xFF6200EE) : Colors.grey),
      title: Text(label, style: TextStyle(
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? const Color(0xFF6200EE) : Colors.black87,
      )),
      trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: Color(0xFF6200EE)) : null,
      onTap: () {
        setState(() => _sortBy = type);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${widget.origin ?? AppLocalizations.of(context)!.anywhere} to ${widget.destination ?? AppLocalizations.of(context)!.anywhere}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.edit_outlined, size: 14, color: Colors.grey),
              ],
            ),
            Text(
              '${widget.date ?? AppLocalizations.of(context)!.selectDate} | zingbus plus',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 20),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterTabs(),
          _buildSmartFilters(),
          if (_weatherData != null) _buildWeatherBanner(),
          Expanded(
            child: FutureBuilder<List<Bus>>(
              future: futureBuses,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildShimmerLoading();
                } else if (snapshot.hasError) {
                  return _buildErrorState(snapshot.error.toString());
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                var buses = snapshot.data!;
                
                // Apply Search and Filter
                if (_searchQuery.isNotEmpty) {
                  buses = buses.where((b) => 
                    b.busNumber.toLowerCase().contains(_searchQuery) || 
                    b.busType.toLowerCase().contains(_searchQuery)
                  ).toList();
                }

                if (_activeFilter != 'All') {
                  buses = buses.where((b) => 
                    b.busType.toLowerCase().contains(_activeFilter.toLowerCase())
                  ).toList();
                }

                // Apply Sort
                buses.sort((a, b) {
                  switch (_sortBy) {
                    case 'Price':
                      return (double.tryParse(a.price) ?? 0).compareTo(double.tryParse(b.price) ?? 0);
                    case 'Rating':
                      return b.rating.compareTo(a.rating);
                    default:
                      return 0;
                  }
                });

                if (buses.isEmpty) return _buildEmptyState();

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: buses.length,
                  itemBuilder: (context, index) {
                    final bus = buses[index];
                    String? label;
                    if (_sortBy == 'Price' && index == 0) label = AppLocalizations.of(context)!.cheapest;
                    if (_sortBy == 'Rating' && index == 0) label = AppLocalizations.of(context)!.bestRated;
                    if (_sortBy == 'Time' && index == 0) label = AppLocalizations.of(context)!.earliest;
                    
                    return _buildBusCard(bus, label: label);
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomFilterBar(),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = [
      AppLocalizations.of(context)!.boardingPoints,
      AppLocalizations.of(context)!.droppingPoints,
      AppLocalizations.of(context)!.operators
    ];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: tabs.map((tab) {
              final isSelected = _selectedFilterTab == tab;
              return GestureDetector(
                onTap: () => setState(() => _selectedFilterTab = tab),
                child: Column(
                  children: [
                    Text(
                      tab,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? const Color(0xFFE54D42) : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (isSelected)
                      Container(height: 2, width: 40, color: const Color(0xFFE54D42)),
                  ],
                ),
              );
            }).toList(),
          ),
          const Divider(height: 16),
          _buildSubFilterChips(),
        ],
      ),
    );
  }

  Widget _buildSubFilterChips() {
    List<String> chips = [];
    final boardingPoints = AppLocalizations.of(context)!.boardingPoints;
    final droppingPoints = AppLocalizations.of(context)!.droppingPoints;

    if (_selectedFilterTab == boardingPoints) {
      chips = ['Gachibowli', 'Lb Nagar', 'Lakdikapul', 'Miyapur', 'Mgbs'];
    } else if (_selectedFilterTab == droppingPoints) {
      chips = ['Silk Board', 'Majestic', 'Electronic City', 'Hebbal'];
    } else {
      chips = ['KSRTC', 'Zingbus', 'Orange Travels', 'VRL Travels'];
    }

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: chips.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(chips[index], style: const TextStyle(fontSize: 12)),
              onSelected: (val) {},
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomFilterBar() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFF424242),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -2)),
        ],
      ),
      child: Row(
        children: [
          _buildBottomFilterItem(Icons.ac_unit, l10n.ac),
          _buildBottomFilterItem(Icons.bed_rounded, l10n.sleeper),
          _buildBottomFilterItem(Icons.percent_rounded, l10n.offers_label),
          _buildBottomFilterItem(Icons.directions_bus_filled_rounded, l10n.newBuses),
          Expanded(
            child: GestureDetector(
              onTap: _showSortOptions,
              child: Container(
                color: const Color(0xFFE54D42),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
                    Text(l10n.sortFilters, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomFilterItem(IconData icon, String label) {
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _activeFilter = label);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF6200EE).withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF6200EE).withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: Color(0xFF6200EE), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.searchHint,
                  border: InputBorder.none,
                  hintStyle: const TextStyle(fontSize: 14),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.mic_none_rounded, color: Color(0xFF6200EE)),
              onPressed: _startVoiceSearch,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherBanner() {
    final temp = _weatherData!['temp'];
    final condition = _weatherData!['condition'];
    final isRainy = condition.toString().toLowerCase().contains('rain');
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isRainy ? Colors.blue.shade50 : Colors.orange.shade50,
        border: Border(
          bottom: BorderSide(color: isRainy ? Colors.blue.shade100 : Colors.orange.shade100),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isRainy ? Icons.umbrella_rounded : Icons.wb_sunny_rounded,
            size: 16,
            color: isRainy ? Colors.blue.shade700 : Colors.orange.shade700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.weatherBanner(
                widget.origin ?? "Bangalore",
                temp is int ? temp.toDouble() : temp,
                condition.toString(),
                isRainy ? AppLocalizations.of(context)!.rainyMessage : AppLocalizations.of(context)!.sunnyMessage,
              ),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isRainy ? Colors.blue.shade900 : Colors.orange.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartFilters() {
    final l10n = AppLocalizations.of(context)!;
    final filters = [
      l10n.all,
      l10n.ac,
      l10n.nonAc,
      l10n.sleeper,
      l10n.seater,
      l10n.morning,
      l10n.evening
    ];
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filterLabel = filters[index];
          final isSelected = _activeFilter == filterLabel;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filterLabel),
              selected: isSelected,
              onSelected: (val) {
                setState(() => _activeFilter = filterLabel);
              },
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFF6200EE).withValues(alpha: 0.1),
              labelStyle: TextStyle(
                color: isSelected ? const Color(0xFF6200EE) : Colors.black54,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
              side: BorderSide(
                color: isSelected ? const Color(0xFF6200EE) : Colors.grey.shade300,
                width: 1,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildBusCard(Bus bus, {String? label}) {
    final originalPrice = (double.parse(bus.price) * 1.15).toStringAsFixed(0);
    final savings = (double.parse(originalPrice) - double.parse(bus.price)).toStringAsFixed(0);
    final cheapest = AppLocalizations.of(context)!.cheapest;
    final bestRated = AppLocalizations.of(context)!.bestRated;

    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            _selectSeats(bus);
          },
          behavior: HitTestBehavior.opaque,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (bus.rating >= 4.0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F2FD),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified_user_rounded, color: Color(0xFF1976D2), size: 14),
                                  const SizedBox(width: 4),
                                  Text(AppLocalizations.of(context)!.abhiAssured, style: const TextStyle(color: Color(0xFF1976D2), fontSize: 10, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              bus.busNumber,
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bus.busType,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppLocalizations.of(context)!.busDescription,
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showReviewsModal(context, bus),
                            behavior: HitTestBehavior.opaque,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.star_rounded, color: Colors.white, size: 12),
                                          const SizedBox(width: 2),
                                          Text(bus.rating.toString(), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.person_outline_rounded, size: 14, color: Colors.grey),
                                    const Text(' 128', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Text(
                            '23:45',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('11h 40m', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '11:25',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => _showPriceTrend(context, bus),
                            behavior: HitTestBehavior.opaque,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.saveAmount(savings),
                                      style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '₹$originalPrice',
                                      style: TextStyle(color: Colors.grey.shade400, fontSize: 11, decoration: TextDecoration.lineThrough),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Text(AppLocalizations.of(context)!.fromLabel, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    Text(
                                      '₹${double.parse(bus.price).toStringAsFixed(0)}',
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    const Icon(Icons.trending_up_rounded, color: Colors.green, size: 16),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.airline_seat_recline_extra_rounded, size: 14, color: Color(0xFFE54D42)),
                          const SizedBox(width: 4),
                          Text(AppLocalizations.of(context)!.seatsAvailable(bus.availableSeats), style: const TextStyle(color: Color(0xFFE54D42), fontSize: 12, fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3E0),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.flashOffer(145),
                              style: TextStyle(color: Colors.orange.shade800, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      _buildQuickAmenity(Icons.directions_bus_filled_rounded, AppLocalizations.of(context)!.brandNewBus),
                      const SizedBox(width: 16),
                      _buildQuickAmenity(Icons.check_circle_outline_rounded, AppLocalizations.of(context)!.busSafetyCheck),
                      const Spacer(),
                      const Icon(Icons.keyboard_arrow_right_rounded, color: Colors.grey),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (label != null)
          Positioned(
            top: 0,
            left: 40,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: label == cheapest ? Colors.green : (label == bestRated ? Colors.orange : const Color(0xFF6200EE)),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildQuickAmenity(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.blue.shade700),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: Colors.blue.shade700, fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 24),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        );
      },
    );
  }

  void _showPriceTrend(BuildContext context, Bus bus) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.aiPriceAnalysis,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.pricePrediction(15, 3),
              style: const TextStyle(color: Colors.black87, fontSize: 14),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTrendBar('6 AM', 0.4, Colors.grey.shade300),
                  _buildTrendBar('9 AM', 0.8, Colors.blue),
                  _buildTrendBar('12 PM', 0.6, Colors.grey.shade300),
                  _buildTrendBar('3 PM', 0.7, Colors.grey.shade300),
                  _buildTrendBar('6 PM', 0.9, Colors.orange),
                  _buildTrendBar('9 PM', 0.5, Colors.grey.shade300),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: Colors.green.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.bestTimeToBook,
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendBar(String label, double heightFactor, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 30,
          height: 100 * heightFactor,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline_rounded, size: 48, color: Colors.red.shade400),
            ),
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(context)!.somethingWentWrong,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              child: ElevatedButton.icon(
                onPressed: () => setState(() { futureBuses = fetchBuses(); }),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(AppLocalizations.of(context)!.tryAgain),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6200EE),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.directions_bus_outlined, size: 48, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(context)!.noBusesFound,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.noBusesMessage,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

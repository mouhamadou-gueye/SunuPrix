import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  final List<Map<String, dynamic>> _addresses = [
    {
      'label': 'Domicile',
      'address': 'SICAP Liberté 6, Villa 12, Dakar',
      'lat': 14.7167,
      'lng': -17.4677,
    },
  ];

  final MapController _mapController = MapController();
  Map<String, dynamic>? _selectedAddress;
  List<LatLng> _routePoints = [];
  bool _loadingRoute = false;

  // Position de SunuPrix (point de départ)
  final LatLng _sunuPrixLocation = const LatLng(14.6937, -17.4441);

  Future<void> _getRoute(LatLng destination) async {
    setState(() => _loadingRoute = true);
    try {
      final url =
          'https://router.project-osrm.org/route/v1/driving/${_sunuPrixLocation.longitude},${_sunuPrixLocation.latitude};${destination.longitude},${destination.latitude}?overview=full&geometries=geojson';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final coords = data['routes'][0]['geometry']['coordinates'] as List;
        setState(() {
          _routePoints =
              coords.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
        });
      }
    } catch (e) {
      // ignore
    }
    setState(() => _loadingRoute = false);
  }

  Future<LatLng?> _geocodeAddress(String address) async {
    try {
      final url =
          'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(address)}&format=json&limit=1';
      final response = await http.get(Uri.parse(url),
          headers: {'User-Agent': 'SunuPrix/1.0'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        if (data.isNotEmpty) {
          return LatLng(
            double.parse(data[0]['lat']),
            double.parse(data[0]['lon']),
          );
        }
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  void _showAddForm() {
    final labelController = TextEditingController();
    final addressController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ajouter une adresse',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: labelController,
              decoration: _inputDecoration('Label (ex: Domicile, Bureau)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addressController,
              decoration: _inputDecoration('Adresse complète (Dakar)'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (addressController.text.isNotEmpty) {
                    final coords =
                        await _geocodeAddress(addressController.text);
                    setState(() {
                      _addresses.add({
                        'label': labelController.text.isEmpty
                            ? 'Adresse'
                            : labelController.text,
                        'address': addressController.text,
                        'lat': coords?.latitude ?? 14.7167,
                        'lng': coords?.longitude ?? -17.4677,
                      });
                    });
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE86A10),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Ajouter',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE86A10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Mes Adresses',
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddForm,
        backgroundColor: const Color(0xFFE86A10),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // Carte
          SizedBox(
            height: 300,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _sunuPrixLocation,
                initialZoom: 13,
              ),
              children: [
                // Tuiles OpenStreetMap
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.sunuprix.app',
                ),

                // Tracé du trajet
                if (_routePoints.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routePoints,
                        color: const Color(0xFFE86A10),
                        strokeWidth: 4,
                      ),
                    ],
                  ),

                // Marqueurs
                MarkerLayer(
                  markers: [
                    // SunuPrix (point de départ)
                    Marker(
                      point: _sunuPrixLocation,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.store,
                          color: Color(0xFFE86A10), size: 36),
                    ),
                    // Adresses
                    ..._addresses.map((addr) => Marker(
                          point: LatLng(
                            addr['lat'] as double,
                            addr['lng'] as double,
                          ),
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () async {
                              setState(() => _selectedAddress = addr);
                              final dest = LatLng(
                                addr['lat'] as double,
                                addr['lng'] as double,
                              );
                              _mapController.move(dest, 14);
                              await _getRoute(dest);
                            },
                            child: const Icon(Icons.location_on,
                                color: Colors.red, size: 36),
                          ),
                        )),
                  ],
                ),
              ],
            ),
          ),

          // Indicateur de chargement trajet
          if (_loadingRoute)
            Container(
              padding: const EdgeInsets.all(8),
              color: const Color(0xFFFFF3E0),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFE86A10))),
                  SizedBox(width: 8),
                  Text('Calcul du trajet...',
                      style: TextStyle(color: Color(0xFFE86A10))),
                ],
              ),
            ),

          // Info trajet sélectionné
          if (_selectedAddress != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: const Color(0xFFFFF3E0),
              child: Row(
                children: [
                  const Icon(Icons.route, color: Color(0xFFE86A10)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Trajet vers: ${_selectedAddress!['label']} - ${_selectedAddress!['address']}',
                      style: const TextStyle(
                          color: Color(0xFFE86A10), fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() {
                      _selectedAddress = null;
                      _routePoints = [];
                    }),
                    child: const Icon(Icons.close,
                        color: Color(0xFFE86A10), size: 18),
                  ),
                ],
              ),
            ),

          // Liste des adresses
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _addresses.length,
              itemBuilder: (context, index) {
                final addr = _addresses[index];
                final isSelected = _selectedAddress == addr;
                return GestureDetector(
                  onTap: () async {
                    setState(() => _selectedAddress = addr);
                    final dest = LatLng(
                      addr['lat'] as double,
                      addr['lng'] as double,
                    );
                    _mapController.move(dest, 14);
                    await _getRoute(dest);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFFFF3E0)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(color: const Color(0xFFE86A10))
                          : null,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6)
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.location_on,
                              color: Color(0xFFE86A10)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(addr['label'] as String,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                              Text(addr['address'] as String,
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red),
                          onPressed: () => setState(() {
                            _addresses.removeAt(index);
                            if (_selectedAddress == addr) {
                              _selectedAddress = null;
                              _routePoints = [];
                            }
                          }),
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
    );
  }
}
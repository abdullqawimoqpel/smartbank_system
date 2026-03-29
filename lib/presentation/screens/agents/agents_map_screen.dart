import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../widgets/glass_card.dart';
import '../../../domain/entities/agent.dart';

class AgentsMapScreen extends StatefulWidget {
  const AgentsMapScreen({super.key});

  @override
  State<AgentsMapScreen> createState() => _AgentsMapScreenState();
}

class _AgentsMapScreenState extends State<AgentsMapScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  LatLng _currentPosition = const LatLng(15.5527, 48.5164);
  List<Agent> _agents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _loadAgents();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  void _loadAgents() {
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _agents = [
          Agent(
            id: '1',
            name: 'Al-Amana Exchange',
            arabicName: 'صرافة الأمانة',
            address: 'شارع حدة, صنعاء',
            latitude: 15.3527,
            longitude: 44.2164,
            phone: '0123456789',
            workingHours: '9:00 AM - 9:00 PM',
            isOpenNow: true,
            distance: 1.5,
          ),
          Agent(
            id: '2',
            name: 'Yemen Exchange',
            arabicName: 'صرافة اليمنية',
            address: 'شارع الزبيري, صنعاء',
            latitude: 15.3627,
            longitude: 44.2264,
            phone: '0987654321',
            workingHours: '8:00 AM - 10:00 PM',
            isOpenNow: true,
            distance: 2.3,
          ),
        ];
        _isLoading = false;
        _addMarkers();
      });
    });
  }

  void _addMarkers() {
    setState(() {
      _markers = _agents.map((agent) {
        return Marker(
          markerId: MarkerId(agent.id),
          position: LatLng(agent.latitude, agent.longitude),
          infoWindow:
              InfoWindow(title: agent.arabicName, snippet: agent.address),
          onTap: () => _showAgentDetails(agent),
        );
      }).toSet();
    });
  }

  void _showAgentDetails(Agent agent) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text(agent.arabicName,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(agent.name),
            const SizedBox(height: 16),
            _buildDetailRow(Icons.location_on, agent.address),
            _buildDetailRow(Icons.phone, agent.phone),
            _buildDetailRow(Icons.access_time, agent.workingHours),
            _buildDetailRow(Icons.info, agent.isOpenNow ? 'Open Now' : 'Closed',
                color: agent.isOpenNow ? Colors.green : Colors.red),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.directions),
                    label: const Text('Directions'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.call),
                    label: const Text('Call'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color ?? Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agent Locations')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition:
                      CameraPosition(target: _currentPosition, zoom: 12),
                  markers: _markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  onMapCreated: (controller) => _mapController = controller,
                ),
                Positioned(
                  bottom: 20,
                  left: 16,
                  right: 16,
                  child: GlassCard(
                    height: 120,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Nearby Agents',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 70,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _agents.length,
                            itemBuilder: (context, index) {
                              final agent = _agents[index];
                              return Container(
                                width: 200,
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                    color: Colors.grey.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8)),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                          color: agent.isOpenNow
                                              ? Colors.green
                                              : Colors.red,
                                          shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(agent.arabicName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                              maxLines: 1),
                                          Text(
                                              '${agent.distance.toStringAsFixed(1)} km',
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

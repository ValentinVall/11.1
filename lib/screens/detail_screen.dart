import 'package:flutter/material.dart';
import 'package:user_manager/models/user.dart';
import 'package:user_manager/widgets/map_widget.dart';

class DetailScreen extends StatelessWidget {
  final User user;

  const DetailScreen({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Детальна інформація'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Colors.blue,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: Text(
                          user.name[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '@${user.username}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Контактна інформація'),
                  _buildInfoCard(Icons.email, 'Email', user.email),
                  _buildInfoCard(Icons.phone, 'Телефон', user.phone),
                  _buildInfoCard(Icons.language, 'Веб-сайт', user.website),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Адреса'),
                  _buildInfoCard(Icons.location_on, 'Вулиця', user.address.street),
                  _buildInfoCard(Icons.location_on, 'Квартира', user.address.suite),
                  _buildInfoCard(Icons.location_on, 'Місто', user.address.city),
                  _buildInfoCard(Icons.location_on, 'Поштовий індекс', user.address.zipcode),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Географічні координати'),
                  MapWidget(
                    lat: user.address.geo.lat,
                    lng: user.address.geo.lng,
                    title: 'Розташування користувача',
                  ),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Компанія'),
                  _buildInfoCard(Icons.business, 'Назва', user.company.name),
                  _buildInfoCard(Icons.business, 'Девіз', user.company.catchPhrase),
                  _buildInfoCard(Icons.business, 'BS', user.company.bs),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

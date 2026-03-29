import 'package:flutter/material.dart';

class PurchaseHistoryScreen extends StatelessWidget {
  const PurchaseHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Purchase History')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.green.withOpacity(0.1),
                child: Icon(index % 2 == 0 ? Icons.games : Icons.tv,
                    color: Colors.green),
              ),
              title: Text(index % 2 == 0 ? 'PUBG UC 1000' : 'Netflix 1 Month'),
              subtitle: Text(
                  'Purchased on ${DateTime.now().subtract(Duration(days: index)).toString().substring(0, 10)}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${index % 2 == 0 ? 15 : 12} USD',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Text('Completed',
                      style: TextStyle(color: Colors.green, fontSize: 12)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

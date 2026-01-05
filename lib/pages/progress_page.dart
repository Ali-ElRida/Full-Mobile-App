import 'package:flutter/material.dart';

List<Map<String, String>> products = [
  {
    'name': 'Whey Protein',
    'description': 'High-quality protein for muscle recovery.',
    'price': '25.99',
    'image_url': 'http://mkah.atwebpages.com/assets/whey_protein.png',
  },
  {
    'name': 'Creatine Monohydrate',
    'description': 'Boost your strength and power.',
    'price': '19.99',
    'image_url': 'http://mkah.atwebpages.com/assets/creatine.png',
  },
  {
    'name': 'Shaker Bottle',
    'description': 'Perfect for mixing your protein shakes.',
    'price': '9.99',
    'image_url': 'http://mkah.atwebpages.com/assets/shaker.png',
  },
  {
    'name': 'Protein Shake',
    'description': 'Ready-to-drink shake for post-workout recovery.',
    'price': '12.99',
    'image_url': 'http://mkah.atwebpages.com/assets/protein_shake.png',
  },
];

class MarketPage extends StatefulWidget {
  const MarketPage({Key? key}) : super(key: key);

  @override
  _MarketPageState createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  void _purchaseProduct(String productName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Purchased $productName')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Market',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepOrange,
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          var product = products[index];

          return Card(
            margin: const EdgeInsets.all(16.0),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16.0),
              leading: Image.network(
                product['image_url']!,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.error),
              ),
              title: Text(product['name']!),
              subtitle:
                  Text('\$${product['price']} - ${product['description']}'),
              trailing: ElevatedButton(
                onPressed: () => _purchaseProduct(product['name']!),
                child: const Text('Buy'),
                style: ElevatedButton.styleFrom(),
              ),
            ),
          );
        },
      ),
    );
  }
}

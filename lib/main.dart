import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://hpkeqxwyqfftobkwqbqy.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imhwa2VxeHd5cWZmdG9ia3dxYnF5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE5OTkzNTksImV4cCI6MjA4NzU3NTM1OX0.UL0Juums1AhcyGqX9rfMb1jZ_az6cC0HZhbPnTlgV2g',
  );
  runApp(const MyApp());
}

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF8CC63F),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF8CC63F), surface: Color(0xFF4D4D4D)),
      ),
      home: const AuthScreen(),
    );
  }
}

// --- 1. AUTH SCREEN ---
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _name = TextEditingController();
  bool _isSignUp = false;

  void _showTopNotif(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: isError ? Colors.redAccent : const Color(0xFF8CC63F),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 100, left: 20, right: 20),
      duration: const Duration(seconds: 2),
    ));
  }

  Future<void> _handleAuth() async {
    try {
      if (_isSignUp) {
        await supabase.auth.signUp(
          email: _email.text.trim(),
          password: _pass.text.trim(),
          data: {'display_name': _name.text.trim()},
        );
        _showTopNotif("Account Created! Sign In Now.");
        setState(() => _isSignUp = false);
      } else {
        await supabase.auth.signInWithPassword(email: _email.text.trim(), password: _pass.text.trim());
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const MainNav()));
      }
    } catch (e) {
      _showTopNotif("Error: Invalid details", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            const SizedBox(height: 80),
            Image.asset('assets/images/logo.png', height: 100, 
                errorBuilder: (c, e, s) => const Icon(Icons.fitness_center, size: 80, color: Color(0xFF8CC63F))),
            const SizedBox(height: 20),
            Text(_isSignUp ? "CREATE ACCOUNT" : "WELCOME BACK", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            if (_isSignUp) ...[
              TextField(controller: _name, decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder())),
              const SizedBox(height: 15),
            ],
            TextField(controller: _email, decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _pass, decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()), obscureText: true),
            const SizedBox(height: 30),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _handleAuth, child: Text(_isSignUp ? "REGISTER" : "LOGIN"))),
            TextButton(onPressed: () => setState(() => _isSignUp = !_isSignUp), child: Text(_isSignUp ? "Have an account? Login" : "New? Create Account")),
          ],
        ),
      ),
    );
  }
}

// --- 2. MAIN NAVIGATION ---
class MainNav extends StatefulWidget {
  const MainNav({super.key});
  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _idx = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: [const HomeScreen(), const CartScreen(), const ProfileScreen()][_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx, onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.store), label: "Store"), 
          NavigationDestination(icon: Icon(Icons.shopping_cart), label: "Cart"), 
          NavigationDestination(icon: Icon(Icons.person), label: "Profile")
        ],
      ),
    );
  }
}

// --- 3. HOME SCREEN & DETAIL PAGE ---
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showTopSuccess(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg), backgroundColor: const Color(0xFF8CC63F),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 100, left: 20, right: 20),
      duration: const Duration(milliseconds: 800),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("NATURE GYM STORE")),
      body: StreamBuilder(
        stream: supabase.from('products').stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final products = snapshot.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(15),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.7, crossAxisSpacing: 15, mainAxisSpacing: 15),
            itemCount: products.length,
            itemBuilder: (context, i) => InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => DetailScreen(product: products[i]))),
              child: Card(
                child: Column(
                  children: [
                    Expanded(
                      child: Image.asset(
                        products[i]['image_url'] ?? '', 
                        fit: BoxFit.cover, 
                        errorBuilder: (c,e,s) => const Icon(Icons.broken_image, size: 50)
                      )
                    ),
                    Padding(padding: const EdgeInsets.all(8.0), child: Text(products[i]['name'] ?? 'Item', style: const TextStyle(fontWeight: FontWeight.bold))),
                    Text("\$${products[i]['price']}"),
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart, color: Color(0xFF8CC63F)),
                      onPressed: () async {
                        await supabase.from('cart').insert({
                          'product_name': products[i]['name'], 
                          'price': products[i]['price'], 
                          'user_id': supabase.auth.currentUser!.id
                        });
                        _showTopSuccess(context, "Added to Cart!");
                      },
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class DetailScreen extends StatelessWidget {
  final Map product;
  const DetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product['name'] ?? 'Details')),
      body: Column(
        children: [
          Image.asset(product['image_url'] ?? '', height: 300, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.broken_image, size: 100)),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product['name'] ?? '', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                Text("\$${product['price']}", style: const TextStyle(fontSize: 22, color: Color(0xFF8CC63F))),
                const SizedBox(height: 20),
                Text(product['description'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
              onPressed: () async {
                await supabase.from('cart').insert({'product_name': product['name'], 'price': product['price'], 'user_id': supabase.auth.currentUser!.id});
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Added to Cart!"), backgroundColor: Color(0xFF8CC63F), behavior: SnackBarBehavior.floating));
              },
              child: const Text("ADD TO CART"),
            )),
          )
        ],
      ),
    );
  }
}

// --- 4. CART SCREEN ---
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _address = TextEditingController();
  late final Stream<List<Map<String, dynamic>>> _cartStream;

  @override
  void initState() {
    super.initState();
    _cartStream = supabase.from('cart').stream(primaryKey: ['id']).eq('user_id', supabase.auth.currentUser!.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("MY CART")),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _cartStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final items = snapshot.data!;
          double total = items.fold(0, (sum, item) => sum + (item['price'] ?? 0.0));
          
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (c, i) => Card(
                    key: ValueKey(items[i]['id']),
                    margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    child: ListTile(
                      title: Text(items[i]['product_name'] ?? 'Product'),
                      subtitle: Text("\$${items[i]['price']}"),
                      trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async => await supabase.from('cart').delete().match({'id': items[i]['id']})),
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(color: Color(0xFF4D4D4D), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                child: Column(
                  children: [
                    TextField(controller: _address, decoration: const InputDecoration(labelText: "Delivery Address", prefixIcon: Icon(Icons.map))),
                    const SizedBox(height: 15),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("TOTAL:"), Text("\$${total.toStringAsFixed(2)}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))]),
                    const SizedBox(height: 15),
                    SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {
                      if (_address.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter an address first!")));
                        return;
                      }
                      showDialog(context: context, builder: (c) => AlertDialog(
                        title: const Center(child: Text("SCAN TO PAY")), 
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset("assets/images/qr.png", height: 200, errorBuilder: (c, e, s) => const Icon(Icons.qr_code, size: 100)),
                            const SizedBox(height: 10),
                            Text("Total: \$${total.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, color: Color(0xFF8CC63F), fontWeight: FontWeight.bold)),
                          ],
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(c), child: const Text("CLOSE")),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8CC63F)),
                            onPressed: () async {
                              // CRUD 10.3: Delete items from cart after payment
                              await supabase.from('cart').delete().match({'user_id': supabase.auth.currentUser!.id});
                              Navigator.pop(c);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment Successful!"), backgroundColor: Color(0xFF8CC63F)));
                            }, 
                            child: const Text("I HAVE PAID", style: TextStyle(color: Colors.white))
                          ),
                        ]
                      ));
                    }, child: const Text("PAY NOW"))),
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }
}

// --- 5. PROFILE SCREEN ---
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final String name = user?.userMetadata?['display_name'] ?? "Nature Gym Member";

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(radius: 60, backgroundColor: Color(0xFF8CC63F), child: Icon(Icons.person, size: 60, color: Colors.white)),
          const SizedBox(height: 20),
          Text(name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          Text(user?.email ?? "", style: const TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 40),
          ElevatedButton.icon(
            onPressed: () async {
              await supabase.auth.signOut();
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (c) => const AuthScreen()), (route) => false);
            },
            icon: const Icon(Icons.logout),
            label: const Text("LOGOUT"),
          ),
        ],
      ),
    );
  }
}
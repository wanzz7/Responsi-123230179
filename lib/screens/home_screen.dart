import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/meal_service.dart';
import 'login_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _username = '';
  int _selectedIndex = 0;

  final List<String> categories = [
    'Beef',
    'Chicken',
    'Pork',
  ];

  String selectedCategory = 'Beef';

  List<dynamic> meals = [];
  List<String> favorites = [];

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _loadMeals();
  }

  Future<void> _loadUsername() async {
    final name = await AuthService.getLoggedUsername();
    setState(() {
      _username = name;
    });
  }

  Future<void> _loadMeals() async {
    final data = await MealService.getMeals(selectedCategory);

    List<Map<String, dynamic>> temp = [];

    for (var meal in data) {
      final detail =
          await MealService.getMealDetail(meal['idMeal']);

      temp.add({
        "idMeal": meal["idMeal"],
        "strMeal": meal["strMeal"],
        "strMealThumb": meal["strMealThumb"],
        "strCountry": detail["strArea"] ?? "Unknown",
      });
    }

    setState(() {
      meals = temp;
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  void toggleFavorite(String id) {
    setState(() {
      if (favorites.contains(id)) {
        favorites.remove(id);
      } else {
        favorites.add(id);
      }
    });
  }

  void goToDetail(String idMeal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          mealId: idMeal, 
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),

      appBar: AppBar(
        backgroundColor: const Color(0xFF1C2233),
        title: Text(
          'Hai, $_username',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          )
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 16),

          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                        meals = [];
                      });
                      _loadMeals();
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: meals.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : ListView.builder(
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];
                      final isFav =
                          favorites.contains(meal['idMeal']);

                      return Card(
                        color: const Color(0xFF1C2233),
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          onTap: () {
                            goToDetail(meal['idMeal']);
                          }, // tambah ini
                          leading: Image.network(
                            meal['strMealThumb'],
                            width: 60,
                            fit: BoxFit.cover,
                          ),
                          title: Text(
                            meal['strMeal'],
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Text(
                            meal['strCountry'],
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              isFav
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              toggleFavorite(
                                  meal['idMeal']);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1C2233),
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: "Meals",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Favorite",
          ),
        ],
      ),
    );
  }
}
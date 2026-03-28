import 'package:flutter/material.dart';
import 'package:user_manager/models/user.dart';
import 'package:user_manager/services/api_service.dart';
import 'package:user_manager/services/exceptions.dart';
import 'package:user_manager/widgets/user_card.dart';
import 'package:user_manager/widgets/error_widget.dart' as err_widgets;
import 'detail_screen.dart';
import 'create_edit_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({Key? key}) : super(key: key);

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  late Future<List<User>> _usersFuture;
  List<User> _allUsers = [];
  List<User> _filteredUsers = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _searchController.addListener(_filterUsers);
  }

  void _loadUsers() {
    _usersFuture = ApiService().getUsers().then((users) {
      setState(() {
        _allUsers = users;
        _filteredUsers = users;
      });
      return users;
    });
  }

  void _filterUsers() {
    final query = _searchController.text;
    setState(() {
      _filteredUsers = ApiService.filterUsers(_allUsers, query);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Підтвердження видалення'),
        content: Text('Ви впевнені, що хочете видалити ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              _deleteUser(user.id);
            },
            child: const Text('Видалити', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _deleteUser(int id) async {
    try {
      await ApiService().deleteUser(id);
      setState(() {
        _allUsers.removeWhere((user) => user.id == id);
        _filteredUsers.removeWhere((user) => user.id == id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Користувач видалений успішно'),
          duration: Duration(seconds: 2),
        ),
      );
    } on NetworkException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.getDisplayMessage()),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Помилка видалення: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Менеджер користувачів'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Пошук за ім\'ям...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (_) {
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<User>>(
              future: _usersFuture,
              builder: (context, snapshot) {
                // Debug: Show connection state
                debugPrint('FutureBuilder state: ${snapshot.connectionState}');
                debugPrint('Has error: ${snapshot.hasError}');
                debugPrint('Has data: ${snapshot.hasData}');
                if (snapshot.hasError) {
                  debugPrint('Error: ${snapshot.error}');
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        CircularProgressIndicator(strokeWidth: 3),
                        SizedBox(height: 16),
                        Text(
                          'Завантаження користувачів...',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  );
                } else if (snapshot.hasError) {
                  return err_widgets.AppErrorWidget(
                    errorObject: snapshot.error,
                    onRetry: () {
                      setState(() {
                        _loadUsers();
                      });
                    },
                  );
                } else if (_filteredUsers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.person_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          _allUsers.isEmpty
                              ? 'Немає користувачів'
                              : 'Немає результатів пошуку',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  );
                } else {
                  return RefreshIndicator(
                    onRefresh: () async {
                      setState(() {
                        _loadUsers();
                      });
                      await _usersFuture;
                    },
                    child: ListView.builder(
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        return UserCard(
                          user: user,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DetailScreen(user: user),
                              ),
                            );
                          },
                          onEdit: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CreateEditScreen(user: user),
                              ),
                            ).then((updatedUser) {
                              if (updatedUser != null) {
                                setState(() {
                                  final index = _allUsers.indexWhere((u) => u.id == updatedUser.id);
                                  if (index >= 0) {
                                    _allUsers[index] = updatedUser;
                                    _filterUsers();
                                  }
                                });
                              }
                            });
                          },
                          onDelete: () {
                            _showDeleteDialog(user);
                          },
                        );
                      },
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateEditScreen(),
            ),
          ).then((newUser) {
            if (newUser != null) {
              setState(() {
                _allUsers.add(newUser);
                _filterUsers();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Користувач створений успішно')),
              );
            }
          });
        },
        tooltip: 'Додати користувача',
        child: const Icon(Icons.add),
      ),
    );
  }
}

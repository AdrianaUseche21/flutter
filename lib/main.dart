import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Interfaz de Botones',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MainMenu(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainMenu extends StatelessWidget {
  final List<Map<String, dynamic>> menuItems = [
    {'title': 'Post', 'icon': Icons.post_add, 'url': 'https://jsonplaceholder.typicode.com/posts', 'key': 'title'},
    {'title': 'Comentarios', 'icon': Icons.comment, 'url': 'https://jsonplaceholder.typicode.com/comments', 'key': 'name'},
    {'title': 'Albums', 'icon': Icons.album, 'url': 'https://jsonplaceholder.typicode.com/albums', 'key': 'title'},
    {'title': 'Fotos', 'icon': Icons.photo, 'url': 'https://jsonplaceholder.typicode.com/photos', 'key': 'title'},
    {'title': 'Todo', 'icon': Icons.list, 'url': 'https://jsonplaceholder.typicode.com/todos', 'key': 'title'},
    {'title': 'User', 'icon': Icons.person, 'url': 'https://jsonplaceholder.typicode.com/users', 'key': 'name'},
    {'title': 'Aprendices', 'icon': Icons.people, 'url': 'https://rogercorp.vip/adso/ListaUsuarios.php', 'key': 'NOMBRES'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Interfaz de Botones')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: menuItems.map((item) => MenuButton(
            title: item['title'],
            icon: item['icon'],
            url: item['url'],
            keyField: item['key'],
          )).toList(),
        ),
      ),
    );
  }
}

class MenuButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final String url;
  final String keyField;

  const MenuButton({
    required this.title,
    required this.icon,
    required this.url,
    required this.keyField,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shadowColor: Colors.black,
      elevation: 10,
      margin: EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        trailing: Icon(Icons.arrow_forward),
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => BottomSheetPage(title: title, url: url, keyField: keyField),
          );
        },
      ),
    );
  }
}

class BottomSheetPage extends StatefulWidget {
  final String title;
  final String url;
  final String keyField;

  const BottomSheetPage({required this.title, required this.url, required this.keyField});

  @override
  _BottomSheetPageState createState() => _BottomSheetPageState();
}

class _BottomSheetPageState extends State<BottomSheetPage> {
  List<dynamic> data = [];
  List<dynamic> filtered = [];
  String query = '';
  int completedTrue = 0;
  int completedFalse = 0;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    final response = await http.get(Uri.parse(widget.url));
    if (response.statusCode == 200) {
      List jsonData = json.decode(response.body);
      setState(() {
        if (widget.title == 'Aprendices') {
          data = jsonData;
        } else {
          data = jsonData;
        }
        filtered = data;
        calculateCompleted();
      });
    }
  }

  void calculateCompleted() {
    if (data.isEmpty || !data[0].containsKey('completed')) return;
    completedTrue = data.where((item) => item['completed'] == true).length;
    completedFalse = data.where((item) => item['completed'] == false).length;
  }

  void filterData(String text) {
    setState(() {
      query = text.toLowerCase();
      filtered = data.where((item) {
        final value = item[widget.keyField]?.toString().toLowerCase() ?? '';
        return value.contains(query);
      }).toList();
    });
  }

  void showEstadisticasModal() {
    showDialog(
      context: context,
      builder: (context) {
        final total = completedTrue + completedFalse;
        final truePercent = total > 0 ? (completedTrue * 100 ~/ total) : 0;
        final falsePercent = total > 0 ? (completedFalse * 100 ~/ total) : 0;

        return AlertDialog(
          title: Text('Estadísticas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Completados: $completedTrue'),
              barra(truePercent, Colors.green),
              SizedBox(height: 8),
              Text('Pendientes: $completedFalse'),
              barra(falsePercent, Colors.red),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cerrar')),
          ],
        );
      },
    );
  }

  Widget barra(int porcentaje, Color color) {
    return Container(
      height: 20,
      width: double.infinity,
      child: Row(
        children: [
          Container(width: porcentaje * 2.0, color: color, height: 20),
        ],
      ),
      decoration: BoxDecoration(border: Border.all(color: Colors.black)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAprendices = widget.title == 'Aprendices';

    return DraggableScrollableSheet(
      expand: false,
      builder: (_, controller) => Scaffold(
        appBar: AppBar(
          title: Text('Vista de ${widget.title}'),
          automaticallyImplyLeading: false,
        ),
        floatingActionButton: data.isNotEmpty && data[0].containsKey('completed')
            ? FloatingActionButton(
                onPressed: showEstadisticasModal,
                child: Icon(Icons.bar_chart),
              )
            : null,
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Filtrar',
                  border: OutlineInputBorder(),
                ),
                onChanged: filterData,
              ),
              SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    if (isAprendices) {
                      final isAdmin = item['ADMINISTRADOR'] == 'Si';
                      return Card(
                        color: isAdmin ? Colors.green[100] : Colors.blue[100],
                        child: ListTile(
                          title: Text(item['NOMBRES']),
                          subtitle: Text(isAdmin ? 'ADMINISTRADOR' : 'USUARIO'),
                        ),
                      );
                    }

                    final value = item[widget.keyField] ?? '';
                    final completed = item['completed'];

                    Color? tileColor;
                    if (completed == true) tileColor = Colors.green[100];
                    if (completed == false) tileColor = Colors.red[100];

                    return Card(
                      color: tileColor ?? Colors.white,
                      child: ListTile(
                        title: Text(value.toString()),
                        subtitle: completed != null
                            ? Text('Completed: $completed')
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:project_sign/model/model_kamus.dart';
import 'package:http/http.dart' as http;
import 'package:project_sign/screens/kamus_detail_screen.dart';
import 'package:project_sign/utils/ip.dart';

class KamusListScreen extends StatefulWidget {
  const KamusListScreen({Key? key}) : super(key: key);

  @override
  State<KamusListScreen> createState() => _KamusListScreenState();
}

class _KamusListScreenState extends State<KamusListScreen> {
  TextEditingController txtcari = TextEditingController();
  late Future<List<Datum>?> _futureKamus;
  List<Datum> _kamusList = [];
  List<Datum> _originalKamusList = [];

  @override
  void initState() {
    super.initState();
    _futureKamus = getKamus();
  }

  Future<List<Datum>?> getKamus() async {
    try {
      http.Response res = await http.get(Uri.parse('$ip/getKamus.php'));
      return modelKamusFromJson(res.body).data;
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
      return null;
    }
  }

  void _searchKamus(String query) {
    setState(() {
      if (_originalKamusList.isEmpty) {
        _originalKamusList.addAll(_kamusList);
      }

      if (query.isEmpty) {
        _kamusList
          ..clear()
          ..addAll(_originalKamusList);
      } else {
        _kamusList
          ..clear()
          ..addAll(
            _originalKamusList.where((kamus) =>
                kamus.judul!.toLowerCase().contains(query.toLowerCase())),
          );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Color(0xFF2F3551),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Kamus Isyarat',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: _searchKamus,
              decoration: InputDecoration(
                hintText: 'Cari kata...',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true,
                fillColor: Colors.grey.shade100,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: FutureBuilder<List<Datum>?>(
              future: _futureKamus,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                } else if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                } else if (snapshot.hasData) {
                  _kamusList = snapshot.data!;
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: _kamusList.length,
                    itemBuilder: (context, index) {
                      Datum kamus = _kamusList[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  KamusDetailScreen(kamus),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  child: Image.network(
                                    '$ip/gambar_kamus/${kamus.gambarKamus}',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(
                                  '${kamus.judul}',
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                } else {
                  return const Center(child: Text('Tidak ada data'));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:depd_mvvm_2025/shared/style.dart';
import 'package:depd_mvvm_2025/viewmodel/home_viewmodel.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';
import 'package:depd_mvvm_2025/view/widgets/widgets.dart'; 
import 'router.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env"); 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(),
      child: MaterialApp.router(
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        title: 'Flutter x RajaOngkir',
        theme: ThemeData(
          primaryColor: Style.blue800,
          scaffoldBackgroundColor: Style.grey50,
          textTheme: GoogleFonts.poppinsTextTheme(), 
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all<Color>(Style.blue800),
              foregroundColor: WidgetStateProperty.all<Color>(Style.white),
              padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
                const EdgeInsets.all(16),
              ),
              shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                 RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), 
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
          ),
          useMaterial3: true,
        ),
      ),
    );
  }
}

// ==========================================
// PAGE 1: DOMESTIC PAGE (UNTOUCHED)
// ==========================================
class DomesticPage extends StatefulWidget {
  const DomesticPage({super.key});

  @override
  State<DomesticPage> createState() => _DomesticPageState();
}

class _DomesticPageState extends State<DomesticPage> {
  late HomeViewModel homeViewModel;
  final weightController = TextEditingController();
  final List<String> courierOptions = ["jne", "pos", "tiki", "lion", "sicepat"];
  String selectedCourier = "jne";

  int? selectedProvinceOriginId;
  int? selectedCityOriginId;
  int? selectedProvinceDestinationId;
  int? selectedCityDestinationId;

  @override
  void initState() {
    super.initState();
    homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (homeViewModel.provinceList.status == Status.notStarted) {
        homeViewModel.getProvinceList();
      }
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Domestic Shipping"),
        centerTitle: true,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedCourier,
                              decoration: const InputDecoration(labelText: "Kurir"),
                              items: courierOptions.map((c) => DropdownMenuItem(value: c, child: Text(c.toUpperCase()))).toList(),
                              onChanged: (v) => setState(() => selectedCourier = v ?? "jne"),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: weightController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Berat (gr)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text("Origin", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final provinces = vm.provinceList.data ?? [];
                                return DropdownButtonFormField<int>(
                                  isExpanded: true,
                                  decoration: const InputDecoration(labelText: "Provinsi"),
                                  value: selectedProvinceOriginId,
                                  items: provinces.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name ?? ""))).toList(),
                                  onChanged: (val) {
                                    setState(() {
                                      selectedProvinceOriginId = val;
                                      selectedCityOriginId = null;
                                    });
                                    if (val != null) vm.getCityOriginList(val);
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final cities = vm.cityOriginList.data ?? [];
                                final validId = cities.any((c) => c.id == selectedCityOriginId) ? selectedCityOriginId : null;
                                
                                return DropdownButtonFormField<int>(
                                  isExpanded: true,
                                  decoration: const InputDecoration(labelText: "Kota"),
                                  value: validId,
                                  items: cities.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name ?? ""))).toList(),
                                  onChanged: (val) => setState(() => selectedCityOriginId = val),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text("Destination", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final provinces = vm.provinceList.data ?? [];
                                return DropdownButtonFormField<int>(
                                  isExpanded: true,
                                  decoration: const InputDecoration(labelText: "Provinsi"),
                                  value: selectedProvinceDestinationId,
                                  items: provinces.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name ?? ""))).toList(),
                                  onChanged: (val) {
                                    setState(() {
                                      selectedProvinceDestinationId = val;
                                      selectedCityDestinationId = null;
                                    });
                                    if (val != null) vm.getCityDestinationList(val);
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final cities = vm.cityDestinationList.data ?? [];
                                final validId = cities.any((c) => c.id == selectedCityDestinationId) ? selectedCityDestinationId : null;
                                
                                return DropdownButtonFormField<int>(
                                  isExpanded: true,
                                  decoration: const InputDecoration(labelText: "Kota"),
                                  value: validId,
                                  items: cities.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name ?? ""))).toList(),
                                  onChanged: (val) => setState(() => selectedCityDestinationId = val),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (selectedCityOriginId != null && selectedCityDestinationId != null && weightController.text.isNotEmpty) {
                              homeViewModel.checkShipmentCost(
                                selectedCityOriginId.toString(), "city",
                                selectedCityDestinationId.toString(), "city",
                                int.tryParse(weightController.text) ?? 0,
                                selectedCourier,
                              );
                            }
                          },
                          child: const Text("Hitung Ongkir"),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    if (vm.costList.status == Status.loading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (vm.costList.status == Status.completed) {
                      final costs = vm.costList.data ?? [];
                      if (costs.isEmpty) return const Text("Tidak ada data");

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: costs.length,
                        itemBuilder: (context, index) {
                          final costItem = costs.elementAt(index);
                          return InkWell(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) {
                                  return BottomSheetCost(
                                    cost: costItem,
                                    courierCode: selectedCourier, 
                                  );
                                },
                              );
                            },
                            child: CardCost(costItem),
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
          
          Consumer<HomeViewModel>(
            builder: (context, vm, _) {
              if (vm.isLoading) {
                return Container(color: Colors.black54, child: const Center(child: CircularProgressIndicator()));
              }
              return const SizedBox.shrink();
            },
          )
        ],
      ),
    );
  }
}

// ==========================================
// PAGE 2: INTERNATIONAL PAGE (MOCKED & SIMPLE)
// ==========================================
class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  // Logic Variables
  final weightController = TextEditingController();
  final List<String> courierOptions = ["pos", "tiki", "jne", "expedito"];
  String selectedCourier = "pos";
  int? selectedProvinceOriginId; // Real Data
  int? selectedCityOriginId;     // Real Data
  
  // === MOCK DATA START ===
  final List<String> mockCountries = ["Singapore", "Malaysia", "Japan", "USA", "Australia", "Thailand", "South Korea"];
  String? selectedCountry; // Simple String for Mock
  
  bool isMockLoading = false;
  List<Map<String, dynamic>> mockResults = [];

  void _calculateMockCost() async {
    if (selectedCityOriginId != null && selectedCountry != null && weightController.text.isNotEmpty) {
      setState(() {
        isMockLoading = true;
        mockResults = []; // Clear previous results
      });

      // Simulate API Delay
      await Future.delayed(const Duration(seconds: 2));

      // Mock Response Data
      setState(() {
        isMockLoading = false;
        mockResults = [
          {"service": "Standard Intl", "cost": 250000, "etd": "5-7 Days", "courier": selectedCourier.toUpperCase()},
          {"service": "Express Intl", "cost": 500000, "etd": "2-3 Days", "courier": selectedCourier.toUpperCase()},
          {"service": "Super Eco", "cost": 120000, "etd": "14-20 Days", "courier": selectedCourier.toUpperCase()},
        ];
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mohon lengkapi data: Origin, Negara & Berat")));
    }
  }
  // === MOCK DATA END ===

  @override
  void initState() {
    super.initState();
    final vm = Provider.of<HomeViewModel>(context, listen: false);
    // Reuse real Province fetcher for Origin (Realism)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (vm.provinceList.status == Status.notStarted) {
        vm.getProvinceList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("International Shipping (Mock)"),
        centerTitle: true,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Couriers & Weight
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedCourier,
                        decoration: const InputDecoration(labelText: "Kurir"),
                        items: courierOptions.map((c) => DropdownMenuItem(value: c, child: Text(c.toUpperCase()))).toList(),
                        onChanged: (val) => setState(() => selectedCourier = val!),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: weightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Berat (gr)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. Origin (Using Real Data from VM)
                const Text("Origin (Indonesia)", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    final provinces = vm.provinceList.data ?? [];
                    return DropdownButtonFormField<int>(
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: "Provinsi"),
                      value: selectedProvinceOriginId,
                      items: provinces.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name ?? ""))).toList(),
                      onChanged: (val) {
                        setState(() { selectedProvinceOriginId = val; selectedCityOriginId = null; });
                        if (val != null) vm.getCityOriginList(val);
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    final cities = vm.cityOriginList.data ?? [];
                    final validId = cities.any((c) => c.id == selectedCityOriginId) ? selectedCityOriginId : null;
                    return DropdownButtonFormField<int>(
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: "Kota"),
                      value: validId,
                      items: cities.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name ?? ""))).toList(),
                      onChanged: (val) => setState(() => selectedCityOriginId = val),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // 3. Destination (MOCKED Simple Dropdown)
                const Text("Destination (International)", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedCountry,
                  decoration: const InputDecoration(labelText: "Negara Tujuan"),
                  items: mockCountries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) => setState(() => selectedCountry = val),
                ),

                const SizedBox(height: 24),

                // 4. Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _calculateMockCost,
                    child: const Text("Hitung Ongkir Internasional"),
                  ),
                ),

                const SizedBox(height: 24),

                // 5. Results (MOCKED List)
                if (mockResults.isNotEmpty)
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: mockResults.length,
                    separatorBuilder: (_,__) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = mockResults[index];
                      return Card(
                        elevation: 2,
                        child: ListTile(
                          leading: const Icon(Icons.flight_takeoff, color: Colors.blue),
                          title: Text("${item['courier']} - ${item['service']}"),
                          subtitle: Text("Estimasi: ${item['etd']}"),
                          trailing: Text("Rp ${item['cost']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.orange)),
                        ),
                      );
                    },
                  )
                else if (!isMockLoading)
                   const Center(child: Text("Silahkan hitung ongkir untuk melihat hasil.", style: TextStyle(color: Colors.grey))),
              ],
            ),
          ),

          // Loading Overlay
          if (isMockLoading)
            Container(color: Colors.black54, child: const Center(child: CircularProgressIndicator())),
        ],
      ),
    );
  }
}

// ==========================================
// PAGE 3: ABOUT PAGE (UNTOUCHED)
// ==========================================
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("About")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.code, size: 80, color: Colors.blue),
            const SizedBox(height: 16),
            Text("DEPD MVVM 2025", style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Integrated with RajaOngkir API"),
          ],
        ),
      ),
    );
  }
}
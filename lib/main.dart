import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:depd_mvvm_2025/shared/style.dart';
import 'package:depd_mvvm_2025/viewmodel/home_viewmodel.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';
import 'package:depd_mvvm_2025/model/model.dart';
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
          ),
          useMaterial3: true,
        ),
      ),
    );
  }
}

// ==========================================
// PAGE 1: DOMESTIC PAGE (REAL)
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
                                  return BottomSheetCost(cost: costItem, courierCode: selectedCourier);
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
            builder: (context, vm, _) => vm.isLoading ? Container(color: Colors.black54, child: const Center(child: CircularProgressIndicator())) : const SizedBox.shrink(),
          )
        ],
      ),
    );
  }
}

// ==========================================
// PAGE 2: INTERNATIONAL PAGE (REAL API)
// ==========================================
class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  final weightController = TextEditingController();
  final List<String> courierOptions = ["pos", "tiki", "jne", "expedito"];
  String selectedCourier = "pos";
  int? selectedProvinceOriginId;
  int? selectedCityOriginId;
  Country? selectedCountry;

  @override
  void initState() {
    super.initState();
    final vm = Provider.of<HomeViewModel>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (vm.provinceList.status == Status.notStarted) {
        vm.getProvinceList();
      }
    });
  }

  void _showCountrySearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Cari Negara Tujuan"),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: "Ketik nama (min 3 huruf)...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    if (value.length >= 3) {
                      Provider.of<HomeViewModel>(context, listen: false).getCountryList(value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Consumer<HomeViewModel>(
                    builder: (context, vm, _) {
                      if (vm.countryList.status == Status.loading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final list = vm.countryList.data ?? [];
                      if (list.isEmpty) return const Center(child: Text("Cari negara..."));
                      
                      return ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final country = list[index];
                          return ListTile(
                            title: Text(country.name ?? "-"),
                            onTap: () {
                              setState(() => selectedCountry = country);
                              Navigator.pop(context);
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<HomeViewModel>(context);
    return Scaffold(
      appBar: AppBar(title: const Text("International Shipping")),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Courier & Weight
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedCourier,
                        decoration: const InputDecoration(labelText: "Kurir"),
                        items: courierOptions.map((c) => DropdownMenuItem(value: c, child: Text(c.toUpperCase()))).toList(),
                        onChanged: (v) => setState(() => selectedCourier = v!),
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
                
                // Origin
                Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    final provinces = vm.provinceList.data ?? [];
                    return DropdownButtonFormField<int>(
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: "Provinsi Asal"),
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
                      decoration: const InputDecoration(labelText: "Kota Asal"),
                      value: validId,
                      items: cities.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name ?? ""))).toList(),
                      onChanged: (val) => setState(() => selectedCityOriginId = val),
                    );
                  },
                ),
                const SizedBox(height: 16),
                
                // Destination Search
                InkWell(
                  onTap: () => _showCountrySearchDialog(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: "Negara Tujuan",
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    child: Text(
                      selectedCountry?.name ?? "Klik untuk cari negara",
                      style: TextStyle(color: selectedCountry == null ? Colors.grey : Colors.black),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (selectedCityOriginId != null && selectedCountry != null && weightController.text.isNotEmpty) {
                        vm.checkInternationalShipmentCost(
                          selectedCityOriginId.toString(),
                          selectedCountry!.id.toString(),
                          int.tryParse(weightController.text) ?? 1000,
                          selectedCourier
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lengkapi Data")));
                      }
                    },
                    child: const Text("Cek Ongkir"),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Results
                if (vm.internationalCostList.status == Status.completed)
                   ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: vm.internationalCostList.data?.length ?? 0,
                    itemBuilder: (context, index) {
                      final item = vm.internationalCostList.data![index];
                      return Card(
                        child: ListTile(
                          title: Text("${item.name} - ${item.service}"),
                          subtitle: Text("ETD: ${item.etd}"),
                          trailing: Text("${item.currency} ${item.cost}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                        ),
                      );
                    },
                  )
                else if (vm.internationalCostList.status == Status.error)
                  Center(child: Text("Error: ${vm.internationalCostList.message}", style: const TextStyle(color: Colors.red)))
              ],
            ),
          ),
          if (vm.isLoading) Container(color: Colors.black54, child: const Center(child: CircularProgressIndicator())),
        ],
      ),
    );
  }
}

// ==========================================
// PAGE 3: ABOUT PAGE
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
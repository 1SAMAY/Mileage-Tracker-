import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import '../data/database.dart';
import '../models/fuel_calculation.dart';
import '../models/trip.dart';
import '../models/vehicle.dart';

final db = FuelDatabase.instance;
const accent = Color(0xff00d5ff);
String money(num n) => '₹${n.toStringAsFixed(2)}';
String date(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.subtitle});
  final String title; final String? subtitle;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 22, 20, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)), if (subtitle != null) Text(subtitle!, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))]));
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key, required this.onOpen}); final ValueChanged<int> onOpen;
  @override State<Dashboard> createState() => _DashboardState();
}
class _DashboardState extends State<Dashboard> {
  @override Widget build(BuildContext context) => FutureBuilder<List<Object>>(
    future: Future.wait([db.trips(), db.vehicles()]), builder: (context, snap) {
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final trips = snap.data![0] as List<Trip>; final vehicles = snap.data![1] as List<Vehicle>;
      final total = trips.fold<double>(0, (s, t) => s + t.expense), distance = trips.fold<double>(0, (s, t) => s + t.distance);
      final avg = trips.isEmpty ? 0 : trips.fold<double>(0, (s, t) => s + t.mileage) / trips.length;
      final month = DateTime.now(); final monthly = trips.where((t) => t.createdAt.year == month.year && t.createdAt.month == month.month).fold<double>(0, (s, t) => s + t.expense);
      return ListView(padding: const EdgeInsets.only(bottom: 32), children: [
        const PageTitle('FuelTrack', subtitle: 'Your mileage, at a glance.'),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Row(children: [const CircleAvatar(backgroundColor: Color(0x2200d5ff), child: Icon(Icons.bolt, color: accent)), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Good ${DateTime.now().hour < 12 ? 'morning' : 'day'}', style: Theme.of(context).textTheme.titleMedium), Text(vehicles.isEmpty ? 'Add a vehicle to get started' : '${vehicles.length} vehicle${vehicles.length == 1 ? '' : 's'} tracked')]))])))),
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.all(16), crossAxisCount: 2, childAspectRatio: 1.5, children: [MetricCard('Distance', '${distance.toStringAsFixed(0)} km', Icons.route), MetricCard('Fuel spend', money(total), Icons.currency_rupee), MetricCard('Avg mileage', '${avg.toStringAsFixed(2)} km/unit', Icons.speed), MetricCard('Trips', '${trips.length}', Icons.receipt_long)]),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('This month', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 8), Text(money(monthly), style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: accent, fontWeight: FontWeight.bold)), const SizedBox(height: 10), LinearProgressIndicator(value: total == 0 ? 0 : (monthly / total).clamp(0, 1), minHeight: 7)])))),
        ListTile(title: const Text('Recent trips'), trailing: TextButton(onPressed: () => widget.onOpen(2), child: const Text('See all'))),
        if (trips.isEmpty) const EmptyState(icon: Icons.local_gas_station, text: 'Your saved trips will appear here.') else ...trips.take(3).map((t) => TripTile(trip: t)),
      ]);
    });
}

class MetricCard extends StatelessWidget {
  const MetricCard(this.label, this.value, this.icon, {super.key}); final String label, value; final IconData icon;
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Icon(icon, color: accent), Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))])));
}
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text}); final IconData icon; final String text;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(36), child: Column(children: [Icon(icon, size: 42, color: accent), const SizedBox(height: 12), Text(text, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))]));
}

class Calculator extends StatefulWidget { const Calculator({super.key, required this.onSaved}); final VoidCallback onSaved; @override State<Calculator> createState() => _CalculatorState(); }
class _CalculatorState extends State<Calculator> {
  final price = TextEditingController(), expense = TextEditingController(), startOdometer = TextEditingController(), endOdometer = TextEditingController(), note = TextEditingController();
  FuelType fuel = FuelType.petrol; int? vehicleId; FuelCalculation? result; String? error;
  double? get distanceKm { final start = double.tryParse(startOdometer.text), end = double.tryParse(endOdometer.text); return start == null || end == null ? null : FuelCalculation.odometerDistance(start, end); }
  @override void dispose() { price.dispose(); expense.dispose(); startOdometer.dispose(); endOdometer.dispose(); note.dispose(); super.dispose(); }
  void calculate() { final p = double.tryParse(price.text), e = double.tryParse(expense.text), d = distanceKm; final c = p == null || e == null || d == null ? null : FuelCalculation.tryCreate(fuelType: fuel, pricePerUnit: p, expense: e, distanceKm: d); setState(() { result = c; error = c == null ? 'Enter positive price and expense, and an end odometer greater than the start.' : null; }); }
  void reset() { price.clear(); expense.clear(); startOdometer.clear(); endOdometer.clear(); note.clear(); setState(() {result = null; error = null;}); }
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 30), children: [const PageTitle('Mileage calculator', subtitle: 'Turn your fill-up into useful numbers.'),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
      DropdownButtonFormField<FuelType>(value: fuel, decoration: const InputDecoration(labelText: 'Fuel type'), items: FuelType.values.map((f) => DropdownMenuItem(value: f, child: Text(f.label))).toList(), onChanged: (v) => setState(() {fuel = v!; result = null;})),
      const SizedBox(height: 12), _number(price, 'Fuel price per ${fuel.unit} (₹)'), _number(expense, 'Total amount spent (₹)'),
      _number(startOdometer, 'Start odometer (km)'), _number(endOdometer, 'End odometer (km)'),
      if (distanceKm != null && distanceKm! > 0) Padding(padding: const EdgeInsets.only(top: 8), child: Align(alignment: Alignment.centerLeft, child: Text('Trip distance: ${distanceKm!.toStringAsFixed(1)} km', style: const TextStyle(color: accent, fontWeight: FontWeight.w600)))),
      FutureBuilder<List<Vehicle>>(future: db.vehicles(), builder: (context, s) => DropdownButtonFormField<int?>(value: vehicleId, decoration: const InputDecoration(labelText: 'Vehicle (optional)'), items: [const DropdownMenuItem<int?>(value: null, child: Text('No vehicle')), ...(s.data ?? []).map((v) => DropdownMenuItem<int?>(value: v.id, child: Text(v.name)))], onChanged: (v) => setState(() => vehicleId = v))),
      const SizedBox(height: 10), TextField(controller: note, decoration: const InputDecoration(labelText: 'Note (optional)', prefixIcon: Icon(Icons.edit_note))),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
      const SizedBox(height: 16), Row(children: [Expanded(child: OutlinedButton(onPressed: reset, child: const Text('Reset'))), const SizedBox(width: 12), Expanded(child: FilledButton.icon(onPressed: calculate, icon: const Icon(Icons.calculate), label: const Text('Calculate')))]),
    ])))),
        if (result != null) _results(result!),
  ]);
  Widget _number(TextEditingController c, String label) => Padding(padding: const EdgeInsets.only(top: 12), child: TextField(controller: c, onChanged: (_) => setState(() { result = null; error = null; }), keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))], decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.edit))));
  Widget _results(FuelCalculation c) => Padding(padding: const EdgeInsets.fromLTRB(20, 2, 20, 10), child: Card(color: const Color(0xff142638), child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Your results', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 12), _resultRow('Trip distance', '${c.distanceKm.toStringAsFixed(1)} km'), _resultRow('Fuel consumed', '${c.quantity.toStringAsFixed(4)} ${fuel.unit}'), _resultRow('Mileage', '${c.mileage.toStringAsFixed(2)} km/${fuel.unit}'), _resultRow('Running cost', '${money(c.costPerKm)}/km'), _resultRow('Distance per ₹100', '${c.distancePer100.toStringAsFixed(1)} km'), const SizedBox(height: 12), FilledButton.icon(onPressed: () async { await db.saveTrip(Trip(vehicleId: vehicleId, fuelType: fuel, price: c.pricePerUnit, expense: c.expense, distance: c.distanceKm, startOdometer: double.parse(startOdometer.text), endOdometer: double.parse(endOdometer.text), createdAt: DateTime.now(), note: note.text.trim())); if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip saved'))); widget.onSaved(); } }, icon: const Icon(Icons.save), label: const Text('Save trip'))]))));
  Widget _resultRow(String title, String value) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [Expanded(child: Text(title)), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: accent))]));
}

class History extends StatefulWidget { const History({super.key, required this.onChanged}); final VoidCallback onChanged; @override State<History> createState() => _HistoryState(); }
class _HistoryState extends State<History> {
  final search = TextEditingController(); String? fuel; int? vehicle; bool oldest = false;
  Future<void> _delete(Trip t) async { if (await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Delete trip?'), content: const Text('This trip will be removed from your history.'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete'))])) == true) { await db.deleteTrip(t.id!); setState(() {}); widget.onChanged(); } }
  Future<void> _edit(Trip t) async {
    final price = TextEditingController(text: t.price.toString());
    final expense = TextEditingController(text: t.expense.toString());
    final start = TextEditingController(text: t.startOdometer?.toString() ?? '');
    final end = TextEditingController(text: t.endOdometer?.toString() ?? '');
    final distance = TextEditingController(text: t.distance.toString());
    final note = TextEditingController(text: t.note);
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Edit trip'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final item in [(price, 'Price per unit'), (expense, 'Expense')])
          TextField(controller: item.$1, decoration: InputDecoration(labelText: item.$2), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: start, decoration: const InputDecoration(labelText: 'Start odometer (km)'), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: end, decoration: const InputDecoration(labelText: 'End odometer (km)'), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: distance, decoration: const InputDecoration(labelText: 'Distance (km, for older trips)'), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        TextField(controller: note, decoration: const InputDecoration(labelText: 'Note')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save'))],
    ));
    if (ok == true) {
      final p = double.tryParse(price.text), e = double.tryParse(expense.text);
      final startKm = double.tryParse(start.text), endKm = double.tryParse(end.text);
      final distanceKm = startKm != null && endKm != null
          ? FuelCalculation.odometerDistance(startKm, endKm)
          : double.tryParse(distance.text);
      if (p != null && e != null && distanceKm != null && p > 0 && e > 0 && distanceKm > 0 &&
          (startKm == null || endKm == null || FuelCalculation.odometerDistance(startKm, endKm) != null)) {
        await db.saveTrip(Trip(id: t.id, vehicleId: t.vehicleId, fuelType: t.fuelType,
          price: p, expense: e, distance: distanceKm, startOdometer: startKm, endOdometer: endKm,
          note: note.text, createdAt: t.createdAt));
        setState(() {}); widget.onChanged();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter positive values and an end odometer greater than the start.')));
      }
    }
  }
  @override Widget build(BuildContext context) => FutureBuilder<List<Object>>(future: Future.wait([db.trips(vehicleId: vehicle, fuel: fuel, query: search.text, oldestFirst: oldest), db.vehicles()]), builder: (context,s) {
    if (!s.hasData) return const Center(child:CircularProgressIndicator()); final trips=s.data![0] as List<Trip>, vehicles=s.data![1] as List<Vehicle>;
    return Column(children: [const PageTitle('Trip history', subtitle: 'Search and manage your fill-ups.'), Padding(padding: const EdgeInsets.symmetric(horizontal:16), child: TextField(controller: search, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText:'Search notes'), onChanged: (_) => setState((){}))), SingleChildScrollView(scrollDirection:Axis.horizontal, child: Row(children: [const SizedBox(width:12), DropdownButton<int?>(value: vehicle, hint: const Text('All vehicles'), items:[const DropdownMenuItem(value:null,child:Text('All vehicles')),...vehicles.map((v)=>DropdownMenuItem(value:v.id,child:Text(v.name)))], onChanged:(v)=>setState(()=>vehicle=v)), const SizedBox(width:12), DropdownButton<String?>(value:fuel,hint:const Text('All fuels'),items:[const DropdownMenuItem(value:null,child:Text('All fuels')),...FuelType.values.map((f)=>DropdownMenuItem(value:f.name,child:Text(f.label)))],onChanged:(v)=>setState(()=>fuel=v)), IconButton(tooltip:'Toggle date order',onPressed:()=>setState(()=>oldest=!oldest),icon:Icon(oldest?Icons.arrow_upward:Icons.arrow_downward))])), Expanded(child:trips.isEmpty?const EmptyState(icon:Icons.history,text:'No matching trips. Save a calculation to start your history.'):ListView.builder(itemCount:trips.length,itemBuilder:(c,i)=>TripTile(trip:trips[i],onEdit:()=>_edit(trips[i]),onDelete:()=>_delete(trips[i]))))]); });
}

class TripTile extends StatelessWidget { const TripTile({super.key, required this.trip, this.onEdit, this.onDelete}); final Trip trip; final VoidCallback? onEdit,onDelete;
  @override Widget build(BuildContext context) => Card(margin:const EdgeInsets.symmetric(horizontal:16,vertical:4),child:ListTile(leading:const CircleAvatar(child:Icon(Icons.local_gas_station)),title:Text('${trip.fuelType.label} · ${trip.distance.toStringAsFixed(0)} km'),subtitle:Text('${date(trip.createdAt)}  ·  ${trip.mileage.toStringAsFixed(2)} km/${trip.fuelType.unit}  ·  ${money(trip.expense)}${trip.startOdometer == null || trip.endOdometer == null ? '' : '\nOdometer: ${trip.startOdometer!.toStringAsFixed(1)} → ${trip.endOdometer!.toStringAsFixed(1)} km'}${trip.note.isEmpty?'':'\n${trip.note}'}'),isThreeLine:trip.note.isNotEmpty || trip.startOdometer != null,trailing:(onEdit==null&&onDelete==null)?null:PopupMenuButton<String>(onSelected:(v)=>v=='edit'?onEdit?.call():onDelete?.call(),itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))])));
}

class Vehicles extends StatefulWidget { const Vehicles({super.key,required this.onChanged}); final VoidCallback onChanged; @override State<Vehicles> createState()=>_VehiclesState(); }
class _VehiclesState extends State<Vehicles> {
  Future<void> _form([Vehicle? v]) async { final name=TextEditingController(text:v?.name??''), reg=TextEditingController(text:v?.registration??''); var type=v?.type??'Car'; var fuel=v?.preferredFuel??FuelType.petrol; final ok=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,set)=>AlertDialog(title:Text(v==null?'Add vehicle':'Edit vehicle'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'Vehicle name')),TextField(controller:reg,decoration:const InputDecoration(labelText:'Registration / nickname')),DropdownButtonFormField(value:type,decoration:const InputDecoration(labelText:'Type'),items:['Car','Motorcycle','Scooter','Truck','Other'].map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(x)=>set(()=>type=x!)),DropdownButtonFormField(value:fuel,decoration:const InputDecoration(labelText:'Preferred fuel'),items:FuelType.values.map((f)=>DropdownMenuItem(value:f,child:Text(f.label))).toList(),onChanged:(x)=>set(()=>fuel=x!))])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Save'))]))); if(ok==true&&name.text.trim().isNotEmpty){await db.saveVehicle(Vehicle(id:v?.id,name:name.text.trim(),registration:reg.text.trim(),type:type,preferredFuel:fuel));setState((){});widget.onChanged();} }
  @override Widget build(BuildContext context)=>Column(children:[const PageTitle('Vehicles',subtitle:'Keep each vehicle’s stats separate.'),Expanded(child:FutureBuilder<List<Vehicle>>(future:db.vehicles(),builder:(c,s){if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const EmptyState(icon:Icons.directions_car,text:'Add your first vehicle to organize trips.');return ListView(children:s.data!.map((v)=>Card(margin:const EdgeInsets.symmetric(horizontal:16,vertical:5),child:ListTile(leading:const CircleAvatar(child:Icon(Icons.directions_car)),title:Text(v.name),subtitle:Text('${v.type} · ${v.preferredFuel.label}${v.registration.isEmpty?'':' · ${v.registration}'}'),trailing:PopupMenuButton<String>(onSelected:(x)async{if(x=='edit'){await _form(v);}else if(await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Delete vehicle?'),content:const Text('Saved trips will remain without a vehicle.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Delete'))]))==true){await db.deleteVehicle(v.id!);setState((){});widget.onChanged();}},itemBuilder:(_)=>const[PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))])))).toList());})),Padding(padding:const EdgeInsets.all(16),child:FilledButton.icon(onPressed:()=>_form(),icon:const Icon(Icons.add),label:const Text('Add vehicle')))]);
}

class Analytics extends StatefulWidget { const Analytics({super.key}); @override State<Analytics> createState()=>_AnalyticsState(); }
class _AnalyticsState extends State<Analytics> {
  late bool dark;
  @override void didChangeDependencies() { super.didChangeDependencies(); dark = Theme.of(context).brightness == Brightness.dark; }
  Future<void> _export(List<Trip> trips) async {final rows=<List<dynamic>>[['Date','Fuel','Price / unit','Expense INR','Start odometer km','End odometer km','Distance km','Mileage','Cost / km','Note'],...trips.map((t)=>[date(t.createdAt),t.fuelType.label,t.price,t.expense,t.startOdometer,t.endOdometer,t.distance,t.mileage,t.costPerKm,t.note])];await db.shareText(const ListToCsvConverter().convert(rows),'fueltrack-trips.csv');}
  Future<void> _backup()async{await db.shareText(await db.backup(),'fueltrack-backup.json');}
  Future<void> _restore()async{final ctl=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Restore backup'),content:TextField(controller:ctl,maxLines:6,decoration:const InputDecoration(hintText:'Paste a FuelTrack JSON backup')),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Replace data'))]));if(ok==true){try{await db.restore(ctl.text);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Backup restored')));setState((){});}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Invalid backup. Data was not changed.')));}}}
  @override Widget build(BuildContext context)=>FutureBuilder<List<Object>>(future:Future.wait([db.trips(),db.vehicles()]),builder:(context,s){if(!s.hasData)return const Center(child:CircularProgressIndicator());final trips=s.data![0] as List<Trip>;final vehicles=s.data![1] as List<Vehicle>;final avg=trips.isEmpty?0:trips.fold<double>(0,(x,t)=>x+t.mileage)/trips.length;final total=trips.fold<double>(0,(x,t)=>x+t.expense);final months=List.generate(6,(i){final m=DateTime.now();final d=DateTime(m.year,m.month-5+i);return (d,trips.where((t)=>t.createdAt.year==d.year&&t.createdAt.month==d.month).fold<double>(0,(x,t)=>x+t.expense));});return ListView(padding:const EdgeInsets.only(bottom:30),children:[const PageTitle('Insights',subtitle:'Understand how your running costs change.'),Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Fuel spend · last 6 months',style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:18),if(trips.isEmpty)const EmptyState(icon:Icons.bar_chart,text:'Record trips to see your spending trend.')else SizedBox(height:190,child:BarChart(BarChartData(barGroups:[for(var i=0;i<months.length;i++)BarChartGroupData(x:i,barRods:[BarChartRodData(toY:months[i].$2,color:accent,width:20,borderRadius:BorderRadius.circular(4))])],titlesData:FlTitlesData(leftTitles:const AxisTitles(sideTitles:SideTitles(showTitles:true,reservedSize:42)),rightTitles:const AxisTitles(sideTitles:SideTitles(showTitles:false)),topTitles:const AxisTitles(sideTitles:SideTitles(showTitles:false)),bottomTitles:AxisTitles(sideTitles:SideTitles(showTitles:true,getTitlesWidget:(v,m)=>Padding(padding:const EdgeInsets.only(top:6),child:Text('${months[v.toInt()].$1.month}',style:const TextStyle(fontSize:10)))))),gridData:const FlGridData(show:true),borderData:FlBorderData(show:false))))])))),GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.55,padding:const EdgeInsets.all(12),children:[MetricCard('Total distance','${trips.fold<double>(0,(a,t)=>a+t.distance).toStringAsFixed(0)} km',Icons.route),MetricCard('Avg mileage','${avg.toStringAsFixed(2)} km/unit',Icons.speed),MetricCard('Fuel consumed','${trips.fold<double>(0,(a,t)=>a+t.quantity).toStringAsFixed(2)} units',Icons.local_gas_station),MetricCard('Cost per km',trips.isEmpty?'—':'${money(total/trips.fold<double>(0,(a,t)=>a+t.distance))}/km',Icons.currency_rupee)]),const Padding(padding:EdgeInsets.symmetric(horizontal:20),child:Text('Vehicle comparison',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold))),if(vehicles.isEmpty)const EmptyState(icon:Icons.directions_car,text:'Add vehicles to compare their mileage.')else ...vehicles.map((v){final ts=trips.where((t)=>t.vehicleId==v.id).toList();final m=ts.isEmpty?0:ts.fold<double>(0,(x,t)=>x+t.mileage)/ts.length;return ListTile(title:Text(v.name),subtitle:LinearProgressIndicator(value:avg==0 ? 0.0 : (m/avg).clamp(0.0,1.0).toDouble()),trailing:Text(ts.isEmpty?'No trips':'${m.toStringAsFixed(2)} km/unit'));}),const Divider(),ListTile(leading:const Icon(Icons.file_download),title:const Text('Export trip history to CSV'),onTap:()=>_export(trips)),ListTile(leading:const Icon(Icons.backup),title:const Text('Copy backup JSON'),onTap:_backup),ListTile(leading:const Icon(Icons.restore),title:const Text('Restore backup'),onTap:_restore),ListTile(leading:const Icon(Icons.palette_outlined),title:const Text('Switch theme'),subtitle:Text(dark?'Dark mode':'Light mode'),onTap:(){setState(()=>dark=!dark);}),ListTile(leading:const Icon(Icons.delete_forever_outlined),title:const Text('Clear all app data'),onTap:()async{if(await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Clear all FuelTrack data?'),content:const Text('Vehicles, trips and settings will be permanently deleted.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Clear data'))]))==true){await db.clear();if(mounted){setState((){});ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('App data cleared')));}}}),const ListTile(leading:Icon(Icons.info_outline),title:Text('FuelTrack'),subtitle:Text('Offline mileage and fuel expense manager · v1.0.0'))]);});
}


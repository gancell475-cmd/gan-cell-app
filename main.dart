import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GanCellApp());
}

const green = Color(0xFF087B52);
const darkGreen = Color(0xFF075B3E);

class CashEntry {
  final String title, category, note;
  final double amount, capital;
  final DateTime date;
  CashEntry({required this.title, required this.category, required this.note,
    required this.amount, required this.capital, required this.date});
  double get profit => amount - capital;
  Map<String, dynamic> toJson() => {
    'title': title, 'category': category, 'note': note,
    'amount': amount, 'capital': capital, 'date': date.toIso8601String()
  };
  factory CashEntry.fromJson(Map<String, dynamic> j) => CashEntry(
    title: j['title'] ?? '', category: j['category'] ?? '', note: j['note'] ?? '',
    amount: (j['amount'] as num).toDouble(), capital: (j['capital'] as num).toDouble(),
    date: DateTime.tryParse(j['date'] ?? '') ?? DateTime.now());
}

class GanCellApp extends StatelessWidget {
  const GanCellApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'GAN CELL & Agen BSI Smart',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: green),
      scaffoldBackgroundColor: const Color(0xFFF4F7F5),
      appBarTheme: const AppBarTheme(backgroundColor: green, foregroundColor: Colors.white),
      useMaterial3: true),
    home: const HomePage());
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  double openingCash = 0, openingDeposit = 0, cashAdjustment = 0, depositAdjustment = 0;
  final List<CashEntry> entries = [];
  final List<Map<String, dynamic>> expenses = [];
  final List<Map<String, dynamic>> debts = [];
  bool loaded = false;

  @override void initState() { super.initState(); loadData(); }
  Future<void> loadData() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      openingCash = p.getDouble('openingCash') ?? 0;
      openingDeposit = p.getDouble('openingDeposit') ?? 0;
      cashAdjustment = p.getDouble('cashAdjustment') ?? 0;
      depositAdjustment = p.getDouble('depositAdjustment') ?? 0;
      entries
        ..clear()
        ..addAll((p.getStringList('entries') ?? []).map((s) => CashEntry.fromJson(jsonDecode(s))));
      expenses
        ..clear()
        ..addAll((p.getStringList('expenses') ?? []).map((s) => Map<String,dynamic>.from(jsonDecode(s))));
      debts
        ..clear()
        ..addAll((p.getStringList('debts') ?? []).map((s) => Map<String,dynamic>.from(jsonDecode(s))));
      loaded = true;
    });
  }
  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('openingCash', openingCash);
    await p.setDouble('openingDeposit', openingDeposit);
    await p.setDouble('cashAdjustment', cashAdjustment);
    await p.setDouble('depositAdjustment', depositAdjustment);
    await p.setStringList('entries', entries.map((e) => jsonEncode(e.toJson())).toList());
    await p.setStringList('expenses', expenses.map(jsonEncode).toList());
    await p.setStringList('debts', debts.map(jsonEncode).toList());
  }
  double get sales => entries.fold(0, (s,e)=>s+e.amount);
  double get capital => entries.fold(0, (s,e)=>s+e.capital);
  double get cashBalance => openingCash + cashAdjustment +
    entries.fold(0.0,(s,e)=>s+e.amount) -
    expenses.fold(0.0,(s,e)=>s+(e['amount'] as num).toDouble());
  double get depositBalance => openingDeposit + depositAdjustment - capital;
  double get profit => entries.fold(0.0,(s,e)=>s+e.profit) -
    expenses.fold(0.0,(s,e)=>s+(e['amount'] as num).toDouble());
  String money(num n) => 'Rp ${n.toStringAsFixed(0).replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m)=>'${m[1]}.')}';

  @override Widget build(BuildContext context) {
    if (!loaded) return const Scaffold(body: Center(child:CircularProgressIndicator()));
    final pages = [
      dashboard(), transactionPage(), debtPage(), reportPage(), settingsPage()
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('GAN CELL & Agen BSI Smart', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17))),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected:(i)=>setState(()=>tab=i),
        destinations: const [
          NavigationDestination(icon:Icon(Icons.dashboard_outlined),selectedIcon:Icon(Icons.dashboard),label:'Beranda'),
          NavigationDestination(icon:Icon(Icons.receipt_long),label:'Transaksi'),
          NavigationDestination(icon:Icon(Icons.people_alt_outlined),label:'Hutang'),
          NavigationDestination(icon:Icon(Icons.bar_chart),label:'Laporan'),
          NavigationDestination(icon:Icon(Icons.settings_outlined),label:'Pengaturan'),
        ]),
      floatingActionButton: tab == 1 ? FloatingActionButton.extended(
        backgroundColor: green, foregroundColor: Colors.white, onPressed: addTransaction,
        icon: const Icon(Icons.add), label: const Text('Transaksi')) : null,
    );
  }

  Widget dashboard() => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
      gradient: const LinearGradient(colors:[green,darkGreen]),
      borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('SALDO KAS SAAT INI',style:TextStyle(color:Colors.white70,fontSize:12)),
        const SizedBox(height:6), Text(money(cashBalance),style:const TextStyle(color:Colors.white,fontSize:27,fontWeight:FontWeight.bold)),
        const SizedBox(height:14), const Divider(color:Colors.white30),
        Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Saldo Deposit',style:TextStyle(color:Colors.white70)), Text(money(depositBalance),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:17))])),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Keuntungan tercatat',style:TextStyle(color:Colors.white70)), Text(money(profit),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:17))]))])
      ])),
    const SizedBox(height:16),
    Row(children:[Expanded(child:statCard('Penjualan',money(sales),Icons.trending_up)),const SizedBox(width:10),Expanded(child:statCard('Transaksi',entries.length.toString(),Icons.receipt))]),
    const SizedBox(height:16), const Text('Menu cepat',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
    const SizedBox(height:10),
    GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:3,mainAxisSpacing:10,crossAxisSpacing:10,childAspectRatio:1.12,children:[
      quick('Pulsa',Icons.phone_android),quick('Paket Data',Icons.wifi),quick('Token Listrik',Icons.bolt),
      quick('E-Wallet',Icons.account_balance_wallet),quick('Layanan BSI',Icons.account_balance),quick('Pengeluaran',Icons.money_off)
    ]),
    const SizedBox(height:14), const Text('Transaksi terbaru',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
    if(entries.isEmpty) const Padding(padding:EdgeInsets.all(20),child:Text('Belum ada transaksi. Tekan Transaksi untuk mulai mencatat.'))
    else ...entries.reversed.take(5).map((e)=>ListTile(contentPadding:EdgeInsets.zero,leading:const CircleAvatar(backgroundColor:Color(0xFFE0F2E9),child:Icon(Icons.receipt,color:green)),title:Text(e.title),subtitle:Text('${e.category} • ${e.date.day}/${e.date.month}/${e.date.year}'),trailing:Text(money(e.amount),style:const TextStyle(fontWeight:FontWeight.bold))))
  ]);
  Widget statCard(String title,String value,IconData icon)=>Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:green),const SizedBox(height:8),Text(title,style:const TextStyle(color:Colors.black54)),Text(value,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))]));
  Widget quick(String label,IconData icon)=>InkWell(onTap:()=>setState(()=>tab=1),child:Container(decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:green,size:27),const SizedBox(height:7),Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600))])));
  Widget transactionPage()=>Column(children:[
    Padding(padding:const EdgeInsets.all(16),child:Row(children:[Expanded(child:Text('${entries.length} transaksi tercatat',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))),FilledButton.icon(onPressed:addTransaction,icon:const Icon(Icons.add),label:const Text('Tambah'))])),
    Expanded(child:entries.isEmpty?const Center(child:Text('Belum ada transaksi')):ListView.builder(itemCount:entries.length,itemBuilder:(c,i){final e=entries[entries.length-1-i];return Card(margin:const EdgeInsets.symmetric(horizontal:12,vertical:5),child:ListTile(title:Text(e.title),subtitle:Text('${e.category} • Modal ${money(e.capital)}'),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.end,children:[Text(money(e.amount),style:const TextStyle(fontWeight:FontWeight.bold)),Text('Laba ${money(e.profit)}',style:const TextStyle(color:green,fontSize:11))]));}))
  ]);
  Future<void> addTransaction() async {
    final title=TextEditingController(), amount=TextEditingController(), cap=TextEditingController(), note=TextEditingController();
    String category='Pulsa';
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(
      title:const Text('Catat transaksi'),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        DropdownButtonFormField<String>(value:category,decoration:const InputDecoration(labelText:'Jenis transaksi'),items:['Pulsa','Paket Data','Token Listrik','E-Wallet','Transfer BSI','Tarik Tunai','Lainnya'].map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>setD(()=>category=v!)),
        TextField(controller:title,decoration:const InputDecoration(labelText:'Nama pelanggan / keterangan')),
        TextField(controller:cap,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Modal / potong deposit (Rp)')),
        TextField(controller:amount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Harga jual (Rp)')),
        TextField(controller:note,decoration:const InputDecoration(labelText:'Catatan (opsional)')),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Simpan'))]
    )));
    if(ok==true){final a=double.tryParse(amount.text.replaceAll('.','').replaceAll(',','.'))??0;final c=double.tryParse(cap.text.replaceAll('.','').replaceAll(',','.'))??0;
      if(title.text.trim().isEmpty||a<=0||c<0){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Isi nama, modal, dan harga jual dengan benar.')));return;}
      setState(()=>entries.add(CashEntry(title:title.text.trim(),category:category,note:note.text,amount:a,capital:c,date:DateTime.now())));
      await save();
    }
  }
  Widget debtPage()=>ListView(padding:const EdgeInsets.all(16),children:[
    Row(children:[const Expanded(child:Text('Hutang pelanggan',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18))),FilledButton.icon(onPressed:addDebt,icon:const Icon(Icons.add),label:const Text('Tambah'))]),
    if(debts.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('Belum ada catatan hutang.')),
    ...debts.map((d)=>Card(child:ListTile(title:Text(d['name']),subtitle:Text(d['note']??'Belum lunas'),trailing:Text(money(d['amount'] as num),style:const TextStyle(fontWeight:FontWeight.bold)))))
  ]);
  Future<void> addDebt() async {
    final n=TextEditingController(),a=TextEditingController(),note=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Tambah hutang'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'Nama pelanggan')),TextField(controller:a,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Jumlah hutang')),TextField(controller:note,decoration:const InputDecoration(labelText:'Catatan'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Simpan'))]));
    final val=double.tryParse(a.text)??0;if(ok==true&&n.text.isNotEmpty&&val>0){setState(()=>debts.add({'name':n.text,'amount':val,'note':note.text}));await save();}
  }
  Widget reportPage()=>ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Ringkasan pembukuan',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
    statCard('Total penjualan',money(sales),Icons.point_of_sale),const SizedBox(height:10),
    statCard('Total modal transaksi',money(capital),Icons.inventory_2),const SizedBox(height:10),
    statCard('Keuntungan sebelum pengeluaran',money(sales-capital),Icons.account_balance_wallet),const SizedBox(height:10),
    statCard('Total pengeluaran',money(expenses.fold(0.0,(s,e)=>s+(e['amount'] as num).toDouble())),Icons.money_off),const SizedBox(height:10),
    statCard('Keuntungan bersih tercatat',money(profit),Icons.insights),
    const SizedBox(height:12),const Text('Catatan: laporan versi awal menghitung seluruh data tersimpan, belum memfilter rentang tanggal.')
  ]);
  Widget settingsPage()=>ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Pengaturan saldo awal',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
    const Text('Saldo awal hanya diubah dari halaman ini. Dashboard menampilkan saldo berjalan.',style:TextStyle(color:Colors.black54)),
    const SizedBox(height:14),
    Card(child:ListTile(title:const Text('Saldo awal kas'),subtitle:Text(money(openingCash)),trailing:const Icon(Icons.edit),onTap:()=>editBalance('Saldo awal kas',openingCash,(v)=>openingCash=v))),
    Card(child:ListTile(title:const Text('Saldo awal deposit'),subtitle:Text(money(openingDeposit)),trailing:const Icon(Icons.edit),onTap:()=>editBalance('Saldo awal deposit',openingDeposit,(v)=>openingDeposit=v))),
    Card(child:ListTile(title:const Text('Penyesuaian kas'),subtitle:Text(money(cashAdjustment)),trailing:const Icon(Icons.edit),onTap:()=>editBalance('Penyesuaian kas',cashAdjustment,(v)=>cashAdjustment=v))),
    Card(child:ListTile(title:const Text('Penyesuaian deposit'),subtitle:Text(money(depositAdjustment)),trailing:const Icon(Icons.edit),onTap:()=>editBalance('Penyesuaian deposit',depositAdjustment,(v)=>depositAdjustment=v))),
    const SizedBox(height:18),FilledButton.icon(onPressed:addExpense,icon:const Icon(Icons.remove_circle_outline),label:const Text('Catat pengeluaran')),
    const SizedBox(height:18),const Text('GAN CELL & Agen BSI Smart • Versi awal 1.0',textAlign:TextAlign.center,style:TextStyle(color:Colors.black45))
  ]);
  Future<void> editBalance(String label,double current,ValueChanged<double> update) async {
    final c=TextEditingController(text:current.toStringAsFixed(0));
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(label),content:TextField(controller:c,keyboardType:TextInputType.number,decoration:const InputDecoration(prefixText:'Rp ')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Simpan'))]));
    final v=double.tryParse(c.text.replaceAll('.','').replaceAll(',','.'));if(ok==true&&v!=null&&v>=0){setState(()=>update(v));await save();}
  }
  Future<void> addExpense() async {
    final title=TextEditingController(),amount=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Catat pengeluaran'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:title,decoration:const InputDecoration(labelText:'Keterangan')),TextField(controller:amount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Jumlah (Rp)'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Simpan'))]));
    final v=double.tryParse(amount.text.replaceAll('.',''));if(ok==true&&title.text.isNotEmpty&&v!=null&&v>0){setState(()=>expenses.add({'title':title.text,'amount':v}));await save();}
  }
}

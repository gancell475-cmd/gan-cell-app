import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const GanCellApp());
}

class GanCellApp extends StatelessWidget {
  const GanCellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GAN CELL',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087A45),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int page = 0;
  double cashAwal = 0;
  double depositAwal = 0;
  List<Map<String, dynamic>> transactions = [];
  List<Map<String, dynamic>> expenses = [];
  List<Map<String, dynamic>> debts = [];

  double get cash {
    double total = cashAwal;
    for (var t in transactions) {
      total += (t['sale'] as num).toDouble();
    }
    for (var e in expenses) {
      total -= (e['amount'] as num).toDouble();
    }
    return total;
  }

  double get deposit {
    double total = depositAwal;
    for (var t in transactions) {
      total -= (t['capital'] as num).toDouble();
    }
    return total;
  }

  double get profit {
    double total = 0;
    for (var t in transactions) {
      total += (t['sale'] as num).toDouble() -
          (t['capital'] as num).toDouble();
    }
    for (var e in expenses) {
      total -= (e['amount'] as num).toDouble();
    }
    return total;
  }

  String rupiah(double value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      cashAwal = p.getDouble('cashAwal') ?? 0;
      depositAwal = p.getDouble('depositAwal') ?? 0;
      transactions = List<Map<String, dynamic>>.from(
        (jsonDecode(p.getString('transactions') ?? '[]') as List)
            .map((e) => Map<String, dynamic>.from(e)),
      );
      expenses = List<Map<String, dynamic>>.from(
        (jsonDecode(p.getString('expenses') ?? '[]') as List)
            .map((e) => Map<String, dynamic>.from(e)),
      );
      debts = List<Map<String, dynamic>>.from(
        (jsonDecode(p.getString('debts') ?? '[]') as List)
            .map((e) => Map<String, dynamic>.from(e)),
      );
    });
  }

  Future<void> saveData() async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('cashAwal', cashAwal);
    await p.setDouble('depositAwal', depositAwal);
    await p.setString('transactions', jsonEncode(transactions));
    await p.setString('expenses', jsonEncode(expenses));
    await p.setString('debts', jsonEncode(debts));
  }

  Future<void> settingsDialog() async {
    final c = TextEditingController(text: cashAwal.toStringAsFixed(0));
    final d = TextEditingController(text: depositAwal.toStringAsFixed(0));

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Saldo Awal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: c,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Uang Cash Awal',
                prefixText: 'Rp ',
              ),
            ),
            TextField(
              controller: d,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Saldo Deposit Awal',
                prefixText: 'Rp ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              setState(() {
                cashAwal = double.tryParse(c.text) ?? 0;
                depositAwal = double.tryParse(d.text) ?? 0;
              });
              await saveData();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> addTransaction() async {
    final name = TextEditingController();
    final capital = TextEditingController();
    final sale = TextEditingController();
    String category = 'Pulsa';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: const Text('Transaksi Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Jenis'),
                  items: [
                    'Pulsa',
                    'Paket Data',
                    'Token Listrik',
                    'E-Wallet',
                    'Layanan BSI',
                    'Lainnya',
                  ].map((v) => DropdownMenuItem(
                    value: v,
                    child: Text(v),
                  )).toList(),
                  onChanged: (v) => update(() => category = v ?? 'Pulsa'),
                ),
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nama / Nomor pelanggan'),
                ),
                TextField(
                  controller: capital,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Modal Deposit'),
                ),
                TextField(
                  controller: sale,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga Jual'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final m = double.tryParse(capital.text) ?? 0;
                final j = double.tryParse(sale.text) ?? 0;
                if (name.text.trim().isEmpty || m < 0 || j <= 0) return;
                setState(() {
                  transactions.insert(0, {
                    'category': category,
                    'name': name.text,
                    'capital': m,
                    'sale': j,
                    'date': DateTime.now().toString(),
                  });
                });
                await saveData();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan Transaksi'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> addExpense() async {
    final name = TextEditingController();
    final amount = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Catat Pengeluaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Keterangan')),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah pengeluaran'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              final value = double.tryParse(amount.text) ?? 0;
              if (name.text.isEmpty || value <= 0) return;
              setState(() {
                expenses.insert(0, {
                  'name': name.text,
                  'amount': value,
                  'date': DateTime.now().toString(),
                });
              });
              await saveData();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> addDebt() async {
    final name = TextEditingController();
    final amount = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Catat Utang Pelanggan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama pelanggan')),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah utang'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              final value = double.tryParse(amount.text) ?? 0;
              if (name.text.isEmpty || value <= 0) return;
              setState(() {
                debts.insert(0, {'name': name.text, 'amount': value});
              });
              await saveData();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget balanceCard(String title, double value, IconData icon) {
  return Card(
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF087A45)),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 5),
          FittedBox(
            child: Text(
              rupiah(value),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF087A45),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('GAN CELL', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
              Text('Kasir & Agen BSI Smart', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Row(children: [
  Expanded(
    child: balanceCard(
      'Saldo Cash',
      cash,
      Icons.account_balance_wallet,
    ),
  ),
  Expanded(
    child: balanceCard(
      'Saldo Deposit',
      deposit,
      Icons.phone_android,
    ),
  ),
]),

const SizedBox(height: 12),

Row(children: [
  Expanded(
    child: balanceCard(
      'Total Keuntungan',
      profit,
      Icons.trending_up,
    ),
  ),
  Expanded(
    child: balanceCard(
      'Utang Pelanggan',
      debts.fold<double>(
        0,
        (s, e) => s + (e['amount'] as num).toDouble(),
      ),
      Icons.receipt_long,
    ),
  ),
]),

const SizedBox(height: 12),
        const Text('Menu Cepat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: FilledButton.icon(
            onPressed: addTransaction,
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Transaksi'),
          )),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(
            onPressed: addExpense,
            icon: const Icon(Icons.money_off),
            label: const Text('Pengeluaran'),
          )),
        ]),
        const SizedBox(height: 20),
        const Text('Transaksi Terakhir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ...transactions.take(5).map((t) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(child: Icon(Icons.phone_android)),
          title: Text('${t['category']} - ${t['name']}'),
          subtitle: Text(rupiah((t['sale'] as num).toDouble())),
          trailing: const Icon(Icons.check_circle, color: Colors.green),
        )),
      ],
    );
  }

  Widget transactionPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(onPressed: addTransaction, icon: const Icon(Icons.add), label: const Text('Tambah Transaksi')),
        const SizedBox(height: 10),
        ...transactions.map((t) => Card(
          child: ListTile(
            title: Text('${t['category']} - ${t['name']}'),
            subtitle: Text('Modal: ${rupiah((t['capital'] as num).toDouble())}\nJual: ${rupiah((t['sale'] as num).toDouble())}'),
            isThreeLine: true,
          ),
        )),
      ],
    );
  }

  Widget debtPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(onPressed: addDebt, icon: const Icon(Icons.add), label: const Text('Tambah Utang')),
        ...debts.map((d) => Card(
          child: ListTile(
            leading: const Icon(Icons.person),
            title: Text(d['name']),
            trailing: Text(rupiah((d['amount'] as num).toDouble())),
          ),
        )),
      ],
    );
  }

  Widget reportPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        balanceCard('Total Penjualan', transactions.fold<double>(0, (s, t) => s + (t['sale'] as num).toDouble()), Icons.shopping_bag),
        balanceCard('Total Modal', transactions.fold<double>(0, (s, t) => s + (t['capital'] as num).toDouble()), Icons.inventory),
        balanceCard('Total Pengeluaran', expenses.fold<double>(0, (s, e) => s + (e['amount'] as num).toDouble()), Icons.money_off),
        balanceCard('Keuntungan Bersih', profit, Icons.trending_up),
        const SizedBox(height: 12),
        const Text('Daftar Pengeluaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ...expenses.map((e) => ListTile(
          title: Text(e['name']),
          trailing: Text(rupiah((e['amount'] as num).toDouble())),
        )),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Dashboard', 'Transaksi', 'Utang Pelanggan', 'Laporan'];
    final pages = [dashboard(), transactionPage(), debtPage(), reportPage()];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF087A45),
        foregroundColor: Colors.white,
        title: Text(titles[page]),
        actions: [
          IconButton(
            onPressed: settingsDialog,
            icon: const Icon(Icons.settings),
            tooltip: 'Saldo Awal',
          ),
        ],
      ),
      body: pages[page],
      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (i) => setState(() => page = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.receipt), label: 'Transaksi'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Utang'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Laporan'),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'core/database/app_database.dart';
import 'core/utils/formatters.dart';

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});
  @override State<AppRoot> createState() => _AppRootState();
}
class _AppRootState extends State<AppRoot> {
  Map<String,Object?>? user;
  int? shiftId;
  @override Widget build(BuildContext context) {
    if (user == null) return LoginPage(onLogin:(u) async {
      final open = await AppDatabase.instance.db.query('shifts',where:'user_id=? AND closed_at IS NULL',whereArgs:[u['id']],limit:1);
      setState(() { user=u; shiftId=open.isEmpty?null:open.first['id'] as int; });
    });
    return HomePage(user:user!, shiftId:shiftId, onLogout:()=>setState(()=>user=null), onShift:(id)=>setState(()=>shiftId=id));
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key,required this.onLogin});
  final ValueChanged<Map<String,Object?>> onLogin;
  @override State<LoginPage> createState()=>_LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final pin=TextEditingController(); bool busy=false;
  Future<void> submit() async {
    setState(()=>busy=true);
    final u=await AppDatabase.instance.login(pin.text);
    if (!mounted) return;
    setState(()=>busy=false);
    if (u==null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('PIN tidak sesuai'))); pin.clear(); return; }
    widget.onLogin(u);
  }
  @override Widget build(BuildContext context)=>Scaffold(body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:360),child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
    const Icon(Icons.local_drink_rounded,size:64,color:Color(0xFF0F5B45)),
    Text('ES TEH TERAS',style:Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height:8),const Text('Masukkan PIN untuk masuk'),
    const SizedBox(height:20),TextField(controller:pin,keyboardType:TextInputType.number,obscureText:true,maxLength:6,decoration:const InputDecoration(labelText:'PIN',prefixIcon:Icon(Icons.lock_outline)),onSubmitted:(_)=>submit()),
    FilledButton(onPressed:busy?null:submit,child:Text(busy?'Memeriksa...':'Masuk')),
    const SizedBox(height:12),const Text('PIN awal Owner: 123456  •  Kasir: 1111',style:TextStyle(fontSize:11))
  ])))));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key,required this.user,required this.shiftId,required this.onLogout,required this.onShift});
  final Map<String,Object?> user; final int? shiftId; final VoidCallback onLogout; final ValueChanged<int?> onShift;
  @override State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab=0; List<Map<String,Object?>> products=[]; final List<Map<String,dynamic>> cart=[];
  String category='Semua'; String query='';
  @override void initState(){super.initState();load();}
  Future<void> load() async { products=await AppDatabase.instance.catalog(); if(mounted)setState((){}); }
  int get total=>cart.fold(0,(s,i)=>s+(i['price'] as int)*(i['qty'] as int));
  Future<void> shiftDialog() async {
    final c=TextEditingController(text:'50000');
    final amount=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(title:Text(widget.shiftId==null?'Buka shift':'Tutup shift'),content:TextField(controller:c,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Nominal uang (Rp)')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,int.tryParse(c.text)??0),child:const Text('Simpan'))]));
    if(amount==null)return;
    if(widget.shiftId==null){final id=await AppDatabase.instance.db.insert('shifts',{'user_id':widget.user['id'],'opened_at':DateTime.now().millisecondsSinceEpoch,'opening_cash':amount});widget.onShift(id);}
    else {await AppDatabase.instance.db.update('shifts',{'closed_at':DateTime.now().millisecondsSinceEpoch,'closing_cash':amount},where:'id=?',whereArgs:[widget.shiftId]);widget.onShift(null);}
    if(mounted)setState((){});
  }
  Future<void> addProduct(Map<String,Object?> p) async {
    final sugar=ValueNotifier('Normal'); final ice=ValueNotifier('Normal');
    final ok=await showModalBottomSheet<bool>(context:context,isScrollControlled:true,builder:(ctx)=>Padding(padding:EdgeInsets.fromLTRB(20,20,20,MediaQuery.of(ctx).viewInsets.bottom+20),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(p['name'] as String,style:Theme.of(ctx).textTheme.titleLarge),
      Text('${p['variant_name']} • ${rupiah(p['price'] as int)}'),
      const SizedBox(height:16),const Text('Gula'),ValueListenableBuilder(valueListenable:sugar,builder:(_,v,__)=>Wrap(children:['Normal','Less','Tanpa'].map((x)=>ChoiceChip(label:Text(x),selected:v==x,onSelected:(_)=>sugar.value=x)).toList())),
      const SizedBox(height:8),const Text('Es'),ValueListenableBuilder(valueListenable:ice,builder:(_,v,__)=>Wrap(children:['Normal','Less','Tanpa'].map((x)=>ChoiceChip(label:Text(x),selected:v==x,onSelected:(_)=>ice.value=x)).toList())),
      const SizedBox(height:16),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Tambah ke keranjang'))
    ])));
    if(ok==true){setState(()=>cart.add({'productId':p['id'],'variantId':p['variant_id'],'name':p['name'],'variant':p['variant_name'],'price':p['price'],'qty':1,'sugar':sugar.value,'ice':ice.value}));}
  }
  Future<void> checkout() async {
    if(widget.shiftId==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Buka shift terlebih dahulu')));return;}
    String method='tunai'; final cash=TextEditingController(text:'$total');
    final result=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(title:const Text('Pembayaran'),content:Column(mainAxisSize:MainAxisSize.min,children:[
      Text(rupiah(total),style:Theme.of(ctx).textTheme.headlineSmall),
      DropdownButtonFormField<String>(value:method,items:const [DropdownMenuItem(value:'tunai',child:Text('Tunai')),DropdownMenuItem(value:'qris',child:Text('QRIS')),DropdownMenuItem(value:'transfer',child:Text('Transfer'))],onChanged:(v)=>setD(()=>method=v??'tunai')),
      if(method=='tunai')TextField(controller:cash,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Uang diterima'))
    ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Selesaikan'))])));
    if(result!=true)return;
    final received=int.tryParse(cash.text)??0;
    if(method=='tunai'&&received<total){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Uang diterima kurang')));return;}
    await AppDatabase.instance.saveSale(userId:widget.user['id'] as int,shiftId:widget.shiftId!,cart:cart,method:method,received:received,total:total);
    if(mounted){setState(()=>cart.clear());ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Transaksi berhasil 🎉')));}
  }
  @override
  Widget build(BuildContext context) {
    final cats = [
      'Semua',
      ...products.map((e) => e['category'] as String).toSet()
    ];
    final filtered = products.where((p) =>
      (category == 'Semua' || p['category'] == category) &&
      (p['name'] as String).toLowerCase().contains(query.toLowerCase())
    ).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 22),
              decoration: const BoxDecoration(
                color: Color(0xFF0F5B45),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.local_cafe_rounded,
                        color: Color(0xFF0F5B45), size: 29),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('ES TEH TERAS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            )),
                        const SizedBox(height: 4),
                        Text(
                          widget.shiftId == null
                              ? 'Shift belum dibuka'
                              : 'Shift sedang berjalan',
                          style: const TextStyle(
                              color: Color(0xFFD6EFE4), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: shiftDialog,
                    icon: Icon(
                      widget.shiftId == null
                          ? Icons.play_circle_outline
                          : Icons.stop_circle_outlined,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onLogout,
                    icon: const Icon(Icons.logout_rounded,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: tab == 0
                  ? Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                          child: TextField(
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search_rounded),
                              hintText: 'Cari menu minuman...',
                              filled: true,
                              fillColor: const Color(0xFFF1ECE3),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onChanged: (v) => setState(() => query = v),
                          ),
                        ),
                        SizedBox(
                          height: 48,
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            scrollDirection: Axis.horizontal,
                            children: cats.map((c) => Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: ChoiceChip(
                                label: Text(c),
                                selected: category == c,
                                onSelected: (_) =>
                                    setState(() => category = c),
                              ),
                            )).toList(),
                          ),
                        ),
                        Expanded(
                          child: filtered.isEmpty
                              ? const Center(
                                  child: Text('Menu tidak ditemukan'))
                              : GridView.builder(
                                  padding: const EdgeInsets.all(16),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.95,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (ctx, i) {
                                    final p = filtered[i];
                                    return Card(
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: () => addProduct(p),
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                height: 58,
                                                width: 58,
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFD6EFE4),
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                                child: const Icon(
                                                  Icons.local_cafe_rounded,
                                                  color: Color(0xFF0F5B45),
                                                  size: 34,
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                p['name'] as String,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(ctx)
                                                    .textTheme.titleMedium,
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                p['variant_name'] as String,
                                                style: Theme.of(ctx)
                                                    .textTheme.bodySmall,
                                              ),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      rupiah(p['price'] as int),
                                                      style: const TextStyle(
                                                        color: Color(0xFF0F5B45),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 15,
                                                      ),
                                                    ),
                                                  ),
                                                  const Icon(
                                                    Icons.add_circle,
                                                    color: Color(0xFF0F5B45),
                                                    size: 25,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        if (cart.isNotEmpty)
                          SafeArea(
                            top: false,
                            child: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 12),
                              child: Card(
                                color: const Color(0xFFD6EFE4),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.shopping_bag_rounded,
                                        color: Color(0xFF0F5B45),
                                        size: 28,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${cart.length} item di keranjang',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF0F5B45),
                                              ),
                                            ),
                                            Text(
                                              rupiah(total),
                                              style: const TextStyle(
                                                color: Color(0xFF0F5B45),
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      FilledButton(
                                        onPressed: checkout,
                                        child: const Text('BAYAR'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    )
                  : tab == 1
                      ? const HistoryPage()
                      : const ReportPage(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_rounded),
            label: 'Kasir',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}
}

class HistoryPage extends StatefulWidget { const HistoryPage({super.key}); @override State<HistoryPage> createState()=>_HistoryPageState(); }
class _HistoryPageState extends State<HistoryPage>{
 List<Map<String,Object?>> rows=[];
 @override void initState(){super.initState();load();}
 Future<void> load()async{rows=await AppDatabase.instance.db.rawQuery("SELECT receipt_no,created_at,total,payment_method FROM transactions WHERE status='selesai' ORDER BY id DESC LIMIT 100");if(mounted)setState((){});}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[Text('Riwayat transaksi',style:Theme.of(context).textTheme.headlineSmall),...rows.map((r)=>Card(child:ListTile(title:Text(r['receipt_no'] as String),subtitle:Text('${dateTimeLabel(r['created_at'] as int)} • ${r['payment_method']}'),trailing:Text(rupiah(r['total'] as int),style:const TextStyle(fontWeight:FontWeight.bold)))))]);
}
class ReportPage extends StatefulWidget {const ReportPage({super.key});@override State<ReportPage> createState()=>_ReportPageState();}
class _ReportPageState extends State<ReportPage>{
 int total=0,count=0;
 @override void initState(){super.initState();load();}
 Future<void> load()async{final r=await AppDatabase.instance.db.rawQuery("SELECT COALESCE(SUM(total),0) total,COUNT(*) count FROM transactions WHERE status='selesai' AND date(created_at/1000,'unixepoch','localtime')=date('now','localtime')");if(mounted)setState((){total=(r.first['total'] as num).toInt();count=(r.first['count'] as int);});}
 @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Laporan hari ini',style:Theme.of(context).textTheme.headlineSmall),const SizedBox(height:16),Card(child:ListTile(title:const Text('Omzet'),subtitle:Text('$count transaksi'),trailing:Text(rupiah(total),style:Theme.of(context).textTheme.titleLarge)))]));
}

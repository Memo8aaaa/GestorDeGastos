import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Formatea centavos como "$1,234.50" sin dependencias extra.
String formatearMonto(int centavos) {
  final negativo = centavos < 0;
  final abs = centavos.abs();
  final entero = (abs ~/ 100).toString();
  final dec = (abs % 100).toString().padLeft(2, '0');
  final buf = StringBuffer();
  for (var i = 0; i < entero.length; i++) {
    if (i > 0 && (entero.length - i) % 3 == 0) buf.write(',');
    buf.write(entero[i]);
  }
  return '${negativo ? '-' : ''}\$$buf.$dec';
}

final RegExp _montoRegex = RegExp(r'^\d{1,9}([.,]\d{1,2})?$');

/// Convierte "12,5" / "12.50" a centavos. Devuelve null si no es válido.
int? parsearCentavos(String texto) {
  final t = texto.trim();
  if (!_montoRegex.hasMatch(t)) return null;
  final partes = t.replaceAll(',', '.').split('.');
  final entero = int.parse(partes[0]);
  final dec = partes.length > 1 ? int.parse(partes[1].padRight(2, '0')) : 0;
  return entero * 100 + dec;
}

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key, required this.user});

  final User user;

  CollectionReference<Map<String, dynamic>> get _gastosRef =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('gastos');

  void _mostrarError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _agregar(BuildContext context) async {
    final resultado = await showDialog<_NuevoGasto>(
      context: context,
      builder: (_) => const _DialogoGasto(),
    );
    if (resultado == null) return;
    try {
      await _gastosRef.add({
        'descripcion': resultado.descripcion,
        'montoCentavos': resultado.centavos,
        'fecha': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      if (context.mounted) _mostrarError(context, 'No se pudo guardar el gasto.');
    }
  }

  Future<void> _borrar(BuildContext context, String id, String desc) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar gasto'),
        content: Text('¿Borrar "$desc"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _gastosRef.doc(id).delete();
    } catch (_) {
      if (context.mounted) _mostrarError(context, 'No se pudo borrar el gasto.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis gastos'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _agregar(context),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _gastosRef.orderBy('fecha', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('No se pudieron cargar los gastos.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          var total = 0;
          for (final d in docs) {
            final v = d.data()['montoCentavos'];
            if (v is int) total += v;
          }
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(
                        formatearMonto(total),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: docs.isEmpty
                    ? const Center(child: Text('Aún no tienes gastos.'))
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: docs.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final d = docs[i];
                          final data = d.data();
                          final desc = (data['descripcion'] as String?) ?? '';
                          final cent = (data['montoCentavos'] as int?) ?? 0;
                          final ts = data['fecha'] as Timestamp?;
                          final f = ts?.toDate();
                          final fechaTxt = f == null
                              ? 'Guardando…'
                              : '${f.day.toString().padLeft(2, '0')}/'
                                  '${f.month.toString().padLeft(2, '0')}/'
                                  '${f.year}';
                          return ListTile(
                            title: Text(desc),
                            subtitle: Text(fechaTxt),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(formatearMonto(cent)),
                                IconButton(
                                  tooltip: 'Borrar',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _borrar(context, d.id, desc),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NuevoGasto {
  const _NuevoGasto(this.descripcion, this.centavos);
  final String descripcion;
  final int centavos;
}

class _DialogoGasto extends StatefulWidget {
  const _DialogoGasto();

  @override
  State<_DialogoGasto> createState() => _DialogoGastoState();
}

class _DialogoGastoState extends State<_DialogoGasto> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();

  @override
  void dispose() {
    _descCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _NuevoGasto(_descCtrl.text.trim(), parsearCentavos(_montoCtrl.text)!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo gasto'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _descCtrl,
              autofocus: true,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Descripción'),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'Ingresa una descripción.';
                if (t.length > 100) return 'Máximo 100 caracteres.';
                return null;
              },
            ),
            TextFormField(
              controller: _montoCtrl,
              decoration: const InputDecoration(
                labelText: 'Monto',
                prefixText: '\$ ',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final c = parsearCentavos(v ?? '');
                if (c == null) return 'Monto no válido (ej. 12.50).';
                if (c <= 0) return 'Debe ser mayor que 0.';
                return null;
              },
              onFieldSubmitted: (_) => _guardar(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}

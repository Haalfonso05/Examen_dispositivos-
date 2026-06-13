import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../app_theme.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _movements = [];
  bool _loading = true;

  String get _userEmail => widget.user['email'] as String;

  @override
  void initState() {
    super.initState();
    _loadMovements();
  }

  Future<void> _loadMovements() async {
    final rows = await DatabaseService.getMovements(_userEmail);
    setState(() {
      _movements = rows.map((r) => Map<String, dynamic>.from(r)).toList();
      _loading = false;
    });
  }

  double get _totalIngresos => _movements
      .where((m) => m['type'] == 'ingreso')
      .fold(0.0, (sum, m) => sum + (m['amount'] as double));

  double get _totalGastos => _movements
      .where((m) => m['type'] == 'gasto')
      .fold(0.0, (sum, m) => sum + (m['amount'] as double));

  double get _balance => _totalIngresos - _totalGastos;

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user['name'] as String? ?? 'Usuario';

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      drawer: _AppDrawer(
              name: name,
              email: _userEmail,
              onLogout: _logout,
            ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.caramel))
          : Column(
        children: [
          _BalanceHeader(
            balance: _balance,
            ingresos: _totalIngresos,
            gastos: _totalGastos,
          ),
          Expanded(
            child: _movements.isEmpty
                ? const _EmptyState()
                : _MovementList(
                    movements: _movements,
                    onDelete: _deleteMovement,
                    onEdit: _showEditSheet,
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMovementSheet(context),
        backgroundColor: AppTheme.caramel,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add, size: 22),
        label: const Text(
          'Movimiento',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
    );
  }

  void _showAddMovementSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddMovementSheet(
        onSave: (movement) async {
          final id = await DatabaseService.insertMovement(
            userEmail: _userEmail,
            type: movement['type'] as String,
            description: movement['description'] as String,
            amount: movement['amount'] as double,
            date: movement['date'] as String,
          );
          setState(() => _movements.insert(0, {...movement, 'id': id}));
        },
      ),
    );
  }

  void _showEditSheet(Map<String, dynamic> existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddMovementSheet(
        existing: existing,
        onSave: (updated) async {
          await DatabaseService.updateMovement(
            userEmail: _userEmail,
            id: existing['id'] as int,
            type: updated['type'] as String,
            description: updated['description'] as String,
            amount: updated['amount'] as double,
            date: updated['date'] as String,
          );
          setState(() {
            final idx = _movements.indexWhere((m) => m['id'] == existing['id']);
            if (idx != -1) {
              _movements[idx] = {...updated, 'id': existing['id']};
            }
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: Colors.white, size: 20),
                    SizedBox(width: 10),
                    Text('Movimiento actualizado',
                        style: TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),
                backgroundColor: const Color(0xFF4CAF50),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _deleteMovement(int id) async {
    await DatabaseService.deleteMovement(userEmail: _userEmail, id: id);
    setState(() => _movements.removeWhere((m) => m['id'] == id));
  }
}


class _BalanceHeader extends StatelessWidget {
  final double balance;
  final double ingresos;
  final double gastos;

  const _BalanceHeader({
    required this.balance,
    required this.ingresos,
    required this.gastos,
  });

  String _fmt(double v) =>
      '\$ ${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2)}';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.caramel,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Builder(
                    builder: (ctx) => IconButton(
                      icon: const Icon(Icons.menu_rounded,
                          color: Colors.white, size: 26),
                      onPressed: () => Scaffold.of(ctx).openDrawer(),
                    ),
                  ),
                  const Text(
                    'SpikeApp',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 6),
              child: Text(
                'Balance Total',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 14,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            Text(
              _fmt(balance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Row(
                children: [
                  Expanded(
                    child: _MiniCard(
                      label: 'Ingresos',
                      amount: _fmt(ingresos),
                      icon: Icons.arrow_upward_rounded,
                      iconColor: const Color(0xFF4ADE80),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _MiniCard(
                      label: 'Gastos',
                      amount: _fmt(gastos),
                      icon: Icons.arrow_downward_rounded,
                      iconColor: const Color(0xFFFCA5A5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;
  final Color iconColor;

  const _MiniCard({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                amount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 52, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'No existen movimientos',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}


class _MovementList extends StatelessWidget {
  final List<Map<String, dynamic>> movements;
  final Future<void> Function(int id) onDelete;
  final void Function(Map<String, dynamic>) onEdit;

  const _MovementList({
    required this.movements,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      itemCount: movements.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final m = movements[i];
        final isIngreso = m['type'] == 'ingreso';
        final id = m['id'] as int;

        return Slidable(
          key: ValueKey(id),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            extentRatio: 0.48,
            children: [
              CustomSlidableAction(
                onPressed: (_) => onEdit(m),
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.edit_rounded, size: 22),
                    SizedBox(height: 4),
                    Text('Editar',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              CustomSlidableAction(
                onPressed: (_) => onDelete(id),
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.delete_rounded, size: 22),
                    SizedBox(height: 4),
                    Text('Eliminar',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isIngreso
                        ? const Color(0xFFD1FAE5)
                        : const Color(0xFFFFE4E4),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isIngreso
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    color: isIngreso
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m['description'] as String,
                        style: const TextStyle(
                          color: AppTheme.softBlack,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isIngreso ? 'INGRESO' : 'GASTO',
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${isIngreso ? '+' : '-'} \$${(m['amount'] as double).toStringAsFixed(1)}',
                  style: TextStyle(
                    color: isIngreso
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


class _AddMovementSheet extends StatefulWidget {
  final void Function(Map<String, dynamic>) onSave;
  final Map<String, dynamic>? existing;

  const _AddMovementSheet({required this.onSave, this.existing});

  @override
  State<_AddMovementSheet> createState() => _AddMovementSheetState();
}

class _AddMovementSheetState extends State<_AddMovementSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descController;
  late final TextEditingController _amountController;
  late String _type;
  late DateTime _selectedDate;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?['type'] as String? ?? 'ingreso';
    _descController =
        TextEditingController(text: e?['description'] as String? ?? '');
    _amountController = TextEditingController(
      text: e != null ? (e['amount'] as double).toString() : '',
    );
    _selectedDate = _parseDate(e?['date'] as String?);
  }

  DateTime _parseDate(String? raw) {
    if (raw == null) return DateTime.now();
    final parts = raw.split('/');
    if (parts.length != 3) return DateTime.now();
    return DateTime(
      int.tryParse(parts[2]) ?? DateTime.now().year,
      int.tryParse(parts[1]) ?? DateTime.now().month,
      int.tryParse(parts[0]) ?? DateTime.now().day,
    );
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.caramel),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSave({
      'type': _type,
      'description': _descController.text.trim(),
      'amount': double.parse(_amountController.text.replaceAll(',', '.')),
      'date':
          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
    });
    Navigator.of(context).pop();
  }

  String get _dateLabel =>
      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final isIngreso = _type == 'ingreso';

    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottom),
      decoration: const BoxDecoration(
        color: Color(0xFFF5F5F8),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: AppTheme.caramel,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _isEditing ? 'Editar Movimiento' : 'Nuevo Movimiento',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.softBlack,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isEditing
                  ? 'Modifica los datos del movimiento'
                  : 'Registra un ingreso o un gasto',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 24),
            _SheetField(
              label: 'Tipo de movimiento',
              child: GestureDetector(
                onTap: () {
                  setState(
                      () => _type = isIngreso ? 'gasto' : 'ingreso');
                },
                child: Row(
                  children: [
                    Icon(
                      isIngreso
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      color: isIngreso
                          ? const Color(0xFF059669)
                          : const Color(0xFFDC2626),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isIngreso ? 'Ingreso' : 'Gasto',
                      style: TextStyle(
                        fontSize: 15,
                        color: isIngreso
                            ? const Color(0xFF059669)
                            : const Color(0xFFDC2626),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            _SheetField(
              label: 'Descripcion',
              child: TextFormField(
                controller: _descController,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 15, color: AppTheme.softBlack),
                decoration: const InputDecoration(
                  hintText: 'Descripcion',
                  prefixIcon: Icon(Icons.description_outlined,
                      color: AppTheme.warmGray, size: 20),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  filled: false,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                  isDense: true,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Ingresa una descripcion'
                    : null,
              ),
            ),
            const SizedBox(height: 10),
            _SheetField(
              label: 'Valor',
              child: TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 15, color: AppTheme.softBlack),
                decoration: const InputDecoration(
                  hintText: 'Valor',
                  prefixIcon: Icon(Icons.attach_money_rounded,
                      color: AppTheme.warmGray, size: 20),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  filled: false,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                  isDense: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Ingresa el valor';
                  final n = double.tryParse(v.replaceAll(',', '.'));
                  if (n == null || n <= 0) return 'Valor invalido';
                  return null;
                },
              ),
            ),
            const SizedBox(height: 10),
            _SheetField(
              label: 'Fecha',
              child: GestureDetector(
                onTap: _pickDate,
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined,
                        color: AppTheme.warmGray, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _dateLabel,
                        style: const TextStyle(
                            fontSize: 15, color: AppTheme.softBlack),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppTheme.warmGray, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.save_rounded, size: 20),
              label: Text(_isEditing ? 'Guardar cambios' : 'Guardar Movimiento'),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  final String label;
  final Widget child;

  const _SheetField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: child,
        ),
      ],
    );
  }
}


class _AppDrawer extends StatelessWidget {
  final String name;
  final String email;
  final VoidCallback onLogout;

  static const _bg = Color(0xFF12121F);
  static const _surface = Color(0xFF1E1E30);

  const _AppDrawer({
    required this.name,
    required this.email,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: _bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            color: _bg,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: _surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppTheme.caramel.withValues(alpha: 0.5),
                        width: 2),
                  ),
                  child: Center(
                    child: Text(
                      name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        email,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          const SizedBox(height: 12),
          _DrawerItem(
            icon: Icons.home_outlined,
            label: 'Gasto',
            onTap: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          _DrawerItem(
            icon: Icons.exit_to_app_rounded,
            label: 'Salir',
            onTap: () {
              Navigator.of(context).pop();
              onLogout();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 22),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

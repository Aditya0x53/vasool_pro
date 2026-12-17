import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/location_service.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/core/widgets/voice_search_field.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';
import 'package:vasool_pro/features/collection/presentation/collection_screen.dart';
import 'package:vasool_pro/features/dashboard/presentation/dashboard_screen.dart';

class QuickPayScreen extends ConsumerStatefulWidget {
  const QuickPayScreen({
    super.key,
    this.customerId,
    this.defaultAmount,
  });

  final String? customerId;
  final double? defaultAmount;

  @override
  ConsumerState<QuickPayScreen> createState() => _QuickPayScreenState();
}

class _QuickPayScreenState extends ConsumerState<QuickPayScreen> {
  final _searchController = TextEditingController();
  CustomerModel? _selectedCustomer;
  LoanModel? _activeLoan;
  String _amountStr = '';
  List<CustomerModel> _searchResults = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.defaultAmount != null && widget.defaultAmount! > 0) {
      _amountStr = widget.defaultAmount!.toInt().toString();
    }
    if (widget.customerId != null) {
      _loadCustomerAndLoan(widget.customerId!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomerAndLoan(String customerId) async {
    final customer = await ref.read(customerRepositoryProvider).getById(customerId);
    if (customer != null && mounted) {
      final loans = await ref.read(loanRepositoryProvider).getByCustomer(customer.id);
      final activeLoan = loans.where((l) => !l.isClosed).firstOrNull;
      setState(() {
        _selectedCustomer = customer;
        _activeLoan = activeLoan;
        _searchController.text = customer.name;
        if (_amountStr.isEmpty && activeLoan != null && activeLoan.weeklyInstallment > 0) {
          _amountStr = activeLoan.weeklyInstallment.toInt().toString();
        }
      });
    }
  }

  Future<void> _search(String query) async {
    if (query.trim().length < 2) {
      setState(() => _searchResults = []);
      return;
    }
    final results = await ref.read(customerRepositoryProvider).search(query.trim());
    setState(() => _searchResults = results);
  }

  void _onKeypadTap(String val) {
    setState(() {
      if (val == 'C') {
        _amountStr = '';
      } else if (val == '⌫') {
        if (_amountStr.isNotEmpty) {
          _amountStr = _amountStr.substring(0, _amountStr.length - 1);
        }
      } else {
        if (_amountStr == '0') {
          _amountStr = val;
        } else if (_amountStr.length < 7) {
          _amountStr += val;
        }
      }
    });
  }

  void _addDenomination(int add) {
    final current = int.tryParse(_amountStr) ?? 0;
    setState(() {
      _amountStr = (current + add).toString();
    });
  }

  Future<void> _save() async {
    if (_selectedCustomer == null || _amountStr.isEmpty) return;
    final amount = double.tryParse(_amountStr);
    if (amount == null || amount <= 0) return;

    setState(() => _saving = true);
    try {
      final user = ref.read(currentUserProvider);
      final location = await ref.read(locationServiceProvider).getCurrentPosition();

      final collection = await ref.read(collectionRepositoryProvider).recordCollection(
            customerId: _selectedCustomer!.id,
            loanId: _activeLoan?.id,
            amount: amount,
            paymentType: PaymentType.full,
            collectorId: user?.id,
            areaId: _selectedCustomer!.areaId,
            latitude: location.position?.latitude,
            longitude: location.position?.longitude,
          );

      ref.invalidate(collectionsProvider);
      ref.invalidate(dashboardStatsProvider);

      if (mounted) {
        context.pushReplacement('/receipt/${collection.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('பிழை: $e'), backgroundColor: const Color(0xFFDC2626)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final parsedAmount = double.tryParse(_amountStr) ?? 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0B192C),
        foregroundColor: Colors.white,
        title: const Text(
          'விரைவு வசூல் (Quick Pay)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 80;
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Top Customer Selection / Search Area
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            if (_selectedCustomer != null)
                              // Selected Borrower Card
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFBFDBFE)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E40AF),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Center(
                                        child: Text(
                                          _selectedCustomer!.name.characters.first,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _selectedCustomer!.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                              color: Color(0xFF0B192C),
                                            ),
                                          ),
                                          Text(
                                            _selectedCustomer!.phone,
                                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                          ),
                                          if (_activeLoan != null)
                                            Text(
                                              'மீதி: ${CurrencyFormatter.format(_activeLoan!.remainingAmount)} • தவணை: ${CurrencyFormatter.format(_activeLoan!.weeklyInstallment)}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF059669),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _selectedCustomer = null;
                                          _activeLoan = null;
                                          _searchController.clear();
                                        });
                                      },
                                      child: const Text('மாற்று', style: TextStyle(fontWeight: FontWeight.w700)),
                                    ),
                                  ],
                                ),
                              )
                            else ...[
                              // Search Borrower Field with Voice Typing
                              VoiceSearchField(
                                controller: _searchController,
                                sessionKey: 'quick_pay_search',
                                hintText: 'வாடிக்கையாளர் பெயர் அல்லது எண்...',
                                onChanged: _search,
                              ),
                              if (_searchResults.isNotEmpty)
                                Container(
                                  constraints: const BoxConstraints(maxHeight: 180),
                                  margin: const EdgeInsets.only(top: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFFCBD5E1)),
                                  ),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        for (var i = 0; i < _searchResults.length; i++) ...[
                                          if (i > 0) const Divider(height: 1),
                                          ListTile(
                                            dense: true,
                                            title: Text(
                                              _searchResults[i].name,
                                              style: const TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                            subtitle: Text(_searchResults[i].phone),
                                            trailing: const Icon(
                                              Icons.check,
                                              size: 16,
                                              color: Color(0xFF1E40AF),
                                            ),
                                            onTap: () {
                                              final selected = _searchResults[i];
                                              FocusScope.of(context).unfocus();
                                              _loadCustomerAndLoan(selected.id);
                                              setState(() => _searchResults = []);
                                            },
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),

                      // Amount Display Card
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'வசூல் தொகை (Collection Amount)',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Text(
                                  '₹ ',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1E40AF),
                                  ),
                                ),
                                Text(
                                  _amountStr.isEmpty ? '0' : _amountStr,
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    color: _amountStr.isEmpty ? const Color(0xFFCBD5E1) : const Color(0xFF0B192C),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Quick Denomination Chips
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: [
                                _buildChip('+₹100', () => _addDenomination(100)),
                                _buildChip('+₹200', () => _addDenomination(200)),
                                _buildChip('+₹500', () => _addDenomination(500)),
                                _buildChip('+₹1,000', () => _addDenomination(1000)),
                                if (_activeLoan != null && _activeLoan!.weeklyInstallment > 0)
                                  _buildChip(
                                    'முழு தவணை (₹${_activeLoan!.weeklyInstallment.toInt()})',
                                    () => setState(() => _amountStr = _activeLoan!.weeklyInstallment.toInt().toString()),
                                    isHighlight: true,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Tactile Numpad (only when software keyboard is not taking up the screen)
                      if (!isKeyboardVisible)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildNumpadRow(['1', '2', '3']),
                                const SizedBox(height: 6),
                                _buildNumpadRow(['4', '5', '6']),
                                const SizedBox(height: 6),
                                _buildNumpadRow(['7', '8', '9']),
                                const SizedBox(height: 6),
                                _buildNumpadRow(['C', '0', '⌫']),
                              ],
                            ),
                          ),
                        )
                      else
                        const Spacer(),

                      // Submit Confirm Button
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(52),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _saving || _selectedCustomer == null || parsedAmount <= 0 ? null : _save,
                            icon: _saving
                                ? const SizedBox.shrink()
                                : const Icon(Icons.check_circle_outline, size: 20),
                            label: _saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Text(
                                    _selectedCustomer == null
                                        ? 'வாடிக்கையாளரைத் தேர்வு செய்யவும்'
                                        : 'பணம் பெறப்பட்டது (Confirm ${CurrencyFormatter.format(parsedAmount)})',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildChip(String label, VoidCallback onTap, {bool isHighlight = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isHighlight ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isHighlight ? const Color(0xFF059669) : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isHighlight ? const Color(0xFF059669) : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  Widget _buildNumpadRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((key) {
        final isAction = key == 'C' || key == '⌫';
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              elevation: 1,
              shadowColor: Colors.black.withValues(alpha: 0.05),
              child: InkWell(
                onTap: () => _onKeypadTap(key),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isAction ? const Color(0xFFFED7AA) : const Color(0xFFE2E8F0),
                    ),
                    color: isAction ? const Color(0xFFFFF7ED) : Colors.white,
                  ),
                  child: Text(
                    key,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: isAction ? const Color(0xFFD97706) : const Color(0xFF0B192C),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

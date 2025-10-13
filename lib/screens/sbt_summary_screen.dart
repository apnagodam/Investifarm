import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/wallet/presentation/providers/wallet_provider.dart';

class SbtSummaryScreen extends ConsumerStatefulWidget {
  final String type;
  final bool isTradeWallet;

  const SbtSummaryScreen({
    super.key,
    required this.type,
    this.isTradeWallet = true,
  });

  @override
  ConsumerState<SbtSummaryScreen> createState() => _SbtSummaryScreenState();
}

class _SbtSummaryScreenState extends ConsumerState<SbtSummaryScreen> {
  double totalAmount = 0.0;
  @override
  void initState() {
    super.initState();
    // Load SBT hold summary data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load both SBT hold summary and detailed statement list
      ref.read(walletProvider.notifier).loadSbtHoldSummary(widget.type);
      ref.read(walletProvider.notifier).getHoldStatementList(widget.type);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Hold Summary - ${_formatTypeTitle(widget.type)}",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(0),
        children: [
          Consumer(
            builder: (context, ref, child) {
              final walletState = ref.watch(walletProvider);

              if (walletState.isLoadingSbtHoldSummary) {
                return SizedBox(
                  height: MediaQuery.of(context).size.height * 0.8,
                  child: const Center(child: CircularProgressIndicator()),
                );
              }

              if (walletState.sbtHoldSummaryError != null) {
                return const Center(child: Text('Error loading data'));
              }

              final data = walletState.sbtHoldSummary;
              if (data?.data != null) {
                // Calculate total amount
                Future.delayed(const Duration(milliseconds: 100), () {
                  setState(() {
                    totalAmount = data!.data!.fold<double>(
                      0,
                      (previous, current) =>
                          previous +
                          (double.tryParse(current.amount?.toString() ?? "0") ??
                              0),
                    );
                  });
                });

                if (widget.type.toLowerCase() == "sbt") {
                  return FittedBox(child: _buildSbtLayout(data));
                } else if (widget.type.toLowerCase() == "manditax") {
                  return FittedBox(child: _buildMandiTaxLayout(data));
                } else {
                  return FittedBox(child: _buildChargesLayout(data));
                }
              }
              return const Center(child: Text('No data available'));
            },
          ),
        ],
      ),
      bottomNavigationBar: Card(
        margin: const EdgeInsets.all(0),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            "Total Amount: ₹${totalAmount.toStringAsFixed(2)}",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ),
        color: Theme.of(context).primaryColor,
        shape: const RoundedRectangleBorder(),
      ),
    );
  }

  String _formatTypeTitle(String type) {
    switch (type.toLowerCase()) {
      case "entryload":
        return "Entry Load";
      case "exitload":
        return "Exit Load";
      case "sbt":
        return "SBT";
      case "manditax":
        return "Mandi Tax";
      case "wsa":
        return "WSA";
      default:
        return type;
    }
  }

  Widget _buildChargesLayout(data) {
    return DataTable(
      headingRowColor: MaterialStateProperty.resolveWith(
        (states) => Theme.of(context).primaryColor,
      ),
      showBottomBorder: true,
      border: TableBorder.all(color: Colors.grey),
      columns: [
        const DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Gate Pass",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Commodity",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Terminal",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        if (widget.type.toLowerCase() == "entryload" ||
            widget.type.toLowerCase() == "exitload")
          DataColumn(
            label: Align(
              alignment: Alignment.center,
              child: Text(
                widget.type.toLowerCase() == "entryload"
                    ? "Entry Load Charge"
                    : "Exit Load Charge",
                maxLines: 2,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        const DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Amount",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
      rows: List.generate(
        data.data?.length ?? 0,
        (index) => DataRow(
          color: MaterialStateProperty.resolveWith((states) {
            if (index % 2 == 0) {
              return Colors.white;
            } else {
              return Colors.grey.withOpacity(0.3);
            }
          }),
          cells: [
            DataCell(
              Align(
                alignment: Alignment.center,
                child: Text(
                  "${data.data?[index].gatepass}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.center,
                child: Text(
                  "${data.data?[index].commodityName}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  softWrap: true,
                ),
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.center,
                child: Text(
                  "${(data.data?[index].warehouseName ?? "").length > 12 ? (data.data?[index].warehouseName ?? "").substring(0, 12) : data.data?[index].warehouseName.toString()}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            if (widget.type.toLowerCase() == "entryload" ||
                widget.type.toLowerCase() == "exitload")
              DataCell(
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    "${data.data?[index].loadCharge ?? "0"}%",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            DataCell(
              Text(
                "₹${data.data?[index].amount}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSbtLayout(data) {
    return DataTable(
      headingRowColor: MaterialStateProperty.resolveWith(
        (states) => Theme.of(context).primaryColor,
      ),
      showBottomBorder: true,
      border: TableBorder.all(color: Colors.grey),
      columns: const [
        DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Unique Trade Id",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Product",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Wallet Hold",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Limit Hold",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Quantity/Type",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
      rows: List.generate(
        data.data?.length ?? 0,
        (index) => DataRow(
          color: MaterialStateProperty.resolveWith((states) {
            if (index % 2 == 0) {
              return Colors.white;
            } else {
              return Colors.grey.withOpacity(0.3);
            }
          }),
          cells: [
            DataCell(
              Align(
                alignment: Alignment.center,
                child: Text(
                  "${data.data?[index].uniqueTradeId}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            DataCell(
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${data.data?[index].commodityName}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      softWrap: true,
                    ),
                    Text(
                      "${data.data?[index].districtId}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.center,
                child: Text(
                  "₹${data.data?[index].amount}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.center,
                child: Text(
                  "₹${data.data?[index].pfAmount}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            DataCell(
              Text(
                "${data.data?[index].qty} (Qtl. / ${data.data?[index].type})",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMandiTaxLayout(data) {
    return DataTable(
      headingRowColor: MaterialStateProperty.resolveWith(
        (states) => Theme.of(context).primaryColor,
      ),
      showBottomBorder: true,
      border: TableBorder.all(color: Colors.grey),
      columns: const [
        DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "State",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Commodity",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Tax Rate / Amount",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        DataColumn(
          label: Align(
            alignment: Alignment.center,
            child: Text(
              "Deal Type / Id",
              maxLines: 2,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
      rows: List.generate(
        data.data?.length ?? 0,
        (index) => DataRow(
          color: MaterialStateProperty.resolveWith((states) {
            if (index % 2 == 0) {
              return Colors.white;
            } else {
              return Colors.grey.withOpacity(0.3);
            }
          }),
          cells: [
            DataCell(
              Align(
                alignment: Alignment.center,
                child: Text(
                  "${data.data?[index].warehouseName}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.center,
                child: Text(
                  "${data.data?[index].commodityName}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  softWrap: true,
                ),
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.center,
                child: Text(
                  "${data.data?[index].taxRate}% \n ₹${data.data?[index].amount}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            DataCell(
              Text(
                "${data.data?[index].dealtype} \n ${data.data?[index].gatepass}",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

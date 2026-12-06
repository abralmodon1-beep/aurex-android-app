  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppConfig.emeraldMint,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Institutional Staking Plans', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  SizedBox(height: 2),
                  Text('30-Day Principal-Protected Yield', style: TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppConfig.emeraldMint.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.4)),
                ),
                child: Text(
                  _loading ? '...' : '\$${_availBal.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _plansList.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
              mainAxisExtent: 258,
            ),
            itemBuilder: (_, i) {
              final p = _plansList[i];
              final Color accent = p['color'] as Color;
              return Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppConfig.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withOpacity(0.45), width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p['badge'] as String,
                            style: TextStyle(color: accent, fontSize: 8.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(p['tier'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          '${p['rate']}% Daily',
                          style: TextStyle(color: accent, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Range: \$${(p['min'] as num).toInt()}-\$${(p['max'] as num).toInt()}',
                            style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                        const SizedBox(height: 2),
                        Text('Cycle: ${p['days']} Days • +\$${(p['ref'] as num).toInt()} Ref',
                            style: const TextStyle(color: AppConfig.textSecondary, fontSize: 10.5)),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 36,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: AppConfig.bgNavy,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () => _openBuyPlanDialog(p),
                            child: const Text('Activate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          if (_activePlans.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Active Running Vaults', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ..._activePlans.map((ap) {
              final streak = int.tryParse('${ap['streak_days'] ?? 1}') ?? 1;
              final bonus = streak >= 15 ? '+2%' : (streak >= 7 ? '+1%' : 'Base');
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.bolt, color: AppConfig.emeraldMint),
                  title: Text('${ap['plan_tier']} • \$${ap['principal']} USDT',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('Day ${ap['cycle_day'] ?? 1}/30 • Rate: ${ap['daily_rate']}% ($bonus Streak)',
                      style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                  trailing: const Text('ACTIVE', style: TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppConfig.emeraldMint,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Institutional Staking Plans', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  SizedBox(height: 2),
                  Text('30-Day Principal-Protected Yield', style: TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppConfig.emeraldMint.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.4)),
                ),
                child: Text(
                  _loading ? '...' : '\$${_availBal.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _plansList.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
              mainAxisExtent: 258,
            ),
            itemBuilder: (_, i) {
              final p = _plansList[i];
              final Color accent = p['color'] as Color;
              return Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppConfig.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withOpacity(0.45), width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p['badge'] as String,
                            style: TextStyle(color: accent, fontSize: 8.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(p['tier'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          '${p['rate']}% Daily',
                          style: TextStyle(color: accent, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Range: \$${(p['min'] as num).toInt()}-\$${(p['max'] as num).toInt()}',
                            style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                        const SizedBox(height: 2),
                        Text('Cycle: ${p['days']} Days • +\$${(p['ref'] as num).toInt()} Ref',
                            style: const TextStyle(color: AppConfig.textSecondary, fontSize: 10.5)),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 36,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: AppConfig.bgNavy,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () => _openBuyPlanDialog(p),
                            child: const Text('Activate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          if (_activePlans.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Active Running Vaults', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ..._activePlans.map((ap) {
              final streak = int.tryParse('${ap['streak_days'] ?? 1}') ?? 1;
              final bonus = streak >= 15 ? '+2%' : (streak >= 7 ? '+1%' : 'Base');
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.bolt, color: AppConfig.emeraldMint),
                  title: Text('${ap['plan_tier']} • \$${ap['principal']} USDT',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('Day ${ap['cycle_day'] ?? 1}/30 • Rate: ${ap['daily_rate']}% ($bonus Streak)',
                      style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                  trailing: const Text('ACTIVE', style: TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

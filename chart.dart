import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class Bars extends StatelessWidget {
  const Bars(this.title, this.data, {super.key});
  final String title;
  final List<(String, double)> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return ListTile(title: Text(title), subtitle: const Text('No data yet'));
    const hidden = AxisTitles();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: BarChart(BarChartData(
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: hidden,
                rightTitles: hidden,
                leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 44)),
                bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (x, meta) {
                    final label = data[x.toInt()].$1;
                    return Text(label.length > 7 ? '${label.substring(0, 6)}…' : label,
                        style: const TextStyle(fontSize: 10));
                  },
                )),
              ),
              barGroups: [
                for (var i = 0; i < data.length; i++)
                  BarChartGroupData(x: i, barRods: [
                    BarChartRodData(toY: data[i].$2, width: 14,
                        color: Theme.of(context).colorScheme.primary)
                  ])
              ],
            )),
          ),
        ]),
      ),
    );
  }
}

List<T> lastN<T>(List<T> list, int n) => list.length > n ? list.sublist(list.length - n) : list;

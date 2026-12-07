import 'package:flutter/material.dart';

import '../../logic/reporting_metrics.dart';
import '../../models/match_record.dart';
import '../../theme/app_spacing.dart';
import '../widgets/page_body.dart';

class AccuracyView extends StatelessWidget {
  const AccuracyView({super.key, required this.matches});

  final List<MatchRecord> matches;

  @override
  Widget build(BuildContext context) {
    final overallAccuracy = ReportingMetrics.overallAccuracyPercent(matches);

    return Scaffold(
      appBar: AppBar(title: const Text('Sample accuracy chart')),
      body: PageBody(
        child: matches.isEmpty
            ? const Center(child: Text('No match history yet.'))
            : ListView(
                children: [
                  ListTile(
                    title: const Text('Overall accuracy'),
                    subtitle: const Text('Across all sample questions'),
                    trailing: Text('${overallAccuracy.toStringAsFixed(0)}%'),
                  ),
                  Text(
                    'Accuracy per match (%)',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  for (final match in matches)
                    Card(
                      child: Column(
                        spacing: AppSpacing.of(context).medium,
                        children: [
                          ListTile(
                            title: Text(match.category),
                            subtitle: Text(
                              '${match.completedAt.day}/'
                              '${match.completedAt.month}/'
                              '${match.completedAt.year}',
                            ),
                            trailing: Text(
                              '${match.accuracyPercent.toStringAsFixed(0)}%',
                            ),
                          ),
                          LinearProgressIndicator(
                            value: match.accuracyPercent / 100,
                            semanticsLabel: '${match.category} accuracy',
                            semanticsValue:
                                '${match.accuracyPercent.toStringAsFixed(0)}%',
                          ),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [Text('0%'), Text('100%')],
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

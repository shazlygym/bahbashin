import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../data/death_model.dart';

/// قائمة الوفيات (أسلوب هادئ ومحترم).
class DeathsListScreen extends StatefulWidget {
  const DeathsListScreen({super.key});

  @override
  State<DeathsListScreen> createState() => _DeathsListScreenState();
}

class _DeathsListScreenState extends State<DeathsListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الوفيات')),
      floatingActionButton: AppState.I.isLoggedIn
          ? FloatingActionButton.extended(
              heroTag: 'death_form',
              onPressed: () => Navigator.pushNamed(context, '/deaths/form'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('إعلان وفاة'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: PagedListView<Death>(
        emptyMessage: 'مفيش إعلانات وفيات',
        emptyIcon: Icons.event_note_rounded,
        fetch: (int page) => ApiClient.I.getPaged('/deaths', page: page),
        fromJson: Death.fromJson,
        itemBuilder: (BuildContext context, Death d) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _deathCard(context, d),
        ),
      ),
    );
  }

  Widget _deathCard(BuildContext context, Death d) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/deaths/detail', arguments: d.id),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_note_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'إنا لله وإنا إليه راجعون',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    d.deceasedName,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (d.condolencePlace != null &&
                      d.condolencePlace!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 5),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.home_rounded,
                          size: 14,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            d.condolencePlace!,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              Formatters.simpleDate(d.deathDate),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

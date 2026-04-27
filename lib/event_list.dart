import 'package:flutter/material.dart';

import 'event.dart';

class EventList extends StatelessWidget {
  const EventList({
    super.key,
    required this.events,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.isGrid = false,
  });

  final List<Event> events;
  final void Function(Event event) onTap;
  final void Function(Event event) onEdit;
  final void Function(Event event) onDelete;
  final bool isGrid;

  Widget _buildPopupMenu(BuildContext context, Event event) {
    return PopupMenuButton<_EventAction>(
      onSelected: (action) {
        if (action == _EventAction.edit) {
          onEdit(event);
        } else {
          onDelete(event);
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: _EventAction.edit,
          child: ListTile(
            leading: Icon(Icons.edit),
            title: Text('Editar'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: _EventAction.delete,
          child: ListTile(
            leading: Icon(Icons.delete, color: Colors.red),
            title: Text('Eliminar', style: TextStyle(color: Colors.red)),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }

  Widget _buildListItem(BuildContext context, Event event) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.event, color: Colors.deepPurple),
        title: Text(event.title),
        subtitle: Text('${event.date}\n${event.description}'),
        isThreeLine: true,
        onTap: () => onTap(event),
        trailing: _buildPopupMenu(context, event),
      ),
    );
  }

  Widget _buildGridItem(BuildContext context, Event event) {
    return Card(
      margin: const EdgeInsets.all(4),
      child: InkWell(
        onTap: () => onTap(event),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.event, color: Colors.deepPurple, size: 18),
                  const Spacer(),
                  _buildPopupMenu(context, event),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                event.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                event.date,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                event.description,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'No hay eventos programados.',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }
    if (isGrid) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = (constraints.maxWidth - 24) / 2;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 0,
              children: events
                  .map(
                    (event) => SizedBox(
                      width: itemWidth,
                      child: _buildGridItem(context, event),
                    ),
                  )
                  .toList(),
            ),
          );
        },
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      itemCount: events.length,
      itemBuilder: (context, index) => _buildListItem(context, events[index]),
    );
  }
}

enum _EventAction { edit, delete }

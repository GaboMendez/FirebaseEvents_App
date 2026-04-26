import 'package:flutter/material.dart';

import 'event.dart';

class EventList extends StatelessWidget {
  const EventList({
    super.key,
    required this.events,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Event> events;
  final void Function(Event event) onTap;
  final void Function(Event event) onEdit;
  final void Function(Event event) onDelete;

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
    return ListView.builder(
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: const Icon(Icons.event, color: Colors.deepPurple),
            title: Text(event.title),
            subtitle: Text('${event.date}\n${event.description}'),
            isThreeLine: true,
            onTap: () => onTap(event),
            trailing: PopupMenuButton<_EventAction>(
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
            ),
          ),
        );
      },
    );
  }
}

enum _EventAction { edit, delete }

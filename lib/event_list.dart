import 'package:flutter/material.dart';

import 'event.dart';

class EventList extends StatelessWidget {
  const EventList({super.key, required this.events, required this.onTap});

  final List<Event> events;
  final void Function(Event event) onTap;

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
            subtitle: Text(event.description),
            trailing: Text(
              event.date,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            onTap: () => onTap(event),
          ),
        );
      },
    );
  }
}

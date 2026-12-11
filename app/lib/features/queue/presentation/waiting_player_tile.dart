// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../sessions/presentation/session_end.dart';
import '../domain/waiting_queue_provider.dart';

class WaitingPlayerTile extends StatelessWidget {
  const WaitingPlayerTile({super.key, required this.player, required this.now});

  final WaitingPlayer player;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final elapsed = player.elapsedWait(now);
    final attendance = player.attendance;
    final departure = player.expectedDeparture;
    return ListTile(
      title: Text(player.name),
      subtitle: Text(
        [
          'Skill ${player.skill} · ${attendance[0].toUpperCase()}${attendance.substring(1)}',
          elapsed == null
              ? 'Wait time unavailable'
              : 'Waiting ${elapsed.inMinutes} min',
          if (departure != null)
            'Expected departure ${formatSessionEnd(context, departure)}',
        ].join('\n'),
      ),
    );
  }
}

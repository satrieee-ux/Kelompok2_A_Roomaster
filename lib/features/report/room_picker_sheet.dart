import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/forms.dart';
import '../../core/widgets/misc.dart';
import '../../data/models.dart';
import '../../data/room_providers.dart';

/// Pilih ruangan tanpa QR. Mengembalikan null bila ditutup.
Future<Room?> showRoomPicker(BuildContext context) => showModalBottomSheet<Room>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _RoomPicker(),
    );

class _RoomPicker extends ConsumerStatefulWidget {
  const _RoomPicker();
  @override
  ConsumerState<_RoomPicker> createState() => _RoomPickerState();
}

class _RoomPickerState extends ConsumerState<_RoomPicker> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _q.text.trim().toLowerCase();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 20, 24, 12 + MediaQuery.viewInsetsOf(context).bottom),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .6,
          child: Column(children: [
            Text('Choose a room', style: T.s1()),
            const SizedBox(height: 16),
            BoxInput(controller: _q, hint: 'Search room name or code', onChanged: (_) => setState(() {})),
            const SizedBox(height: 8),
            Expanded(
              child: ref.watch(roomsP).when(
                    loading: () => const LoadingBox(),
                    error: (e, _) => ErrorBox(e, onRetry: () => ref.invalidate(roomsP)),
                    data: (all) {
                      final rooms = all.where((r) => '${r.kode} ${r.nama}'.toLowerCase().contains(q)).toList();
                      if (rooms.isEmpty) return const EmptyText('No rooms match your search.');
                      return ListView.builder(
                        itemCount: rooms.length,
                        itemBuilder: (_, i) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(rooms[i].nama, style: T.b4()),
                          subtitle: Text(rooms[i].kode, style: T.c2(C.grey500)),
                          onTap: () => Navigator.pop(context, rooms[i]),
                        ),
                      );
                    },
                  ),
            ),
          ]),
        ),
      ),
    );
  }
}
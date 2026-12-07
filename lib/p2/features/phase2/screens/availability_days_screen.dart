import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../router.dart';
import '../state/registration_controller.dart';
import '../widgets/availability_editor.dart';
import '../widgets/customise_availability.dart';
class AvailabilityDaysScreen extends ConsumerWidget {
  const AvailabilityDaysScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final common = ref.watch(regProvider).common;
    final ctrl = ref.read(regProvider.notifier);
    return AvailabilityLayout(title: 'Choose days and hours', desc: 'Drivers can only book during these times.', enabled: common.valid, next: () => leave(context, ref, '/amen'), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AvailabilityEditor(value: common, onChanged: (a) => ctrl.setAvailability(a.copyWith(mode: AvMode.set))),
      const CustomiseList(),
    ]));
  }
}

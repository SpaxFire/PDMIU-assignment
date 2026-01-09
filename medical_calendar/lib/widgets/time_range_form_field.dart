import 'package:flutter/material.dart';
import 'package:medical_calendar/widgets/time_range_picker.dart';

class TimeRangeFormField extends FormField<TimeRange> {
  TimeRangeFormField({
    super.key, // <-- super parameter
    required TimeOfDay? startTime,
    required TimeOfDay? endTime,
    required void Function(TimeOfDay?) onStartChanged,
    required void Function(TimeOfDay?) onEndChanged,
    super.onSaved, // <-- super parameter
    AutovalidateMode autovalidateMode = AutovalidateMode.disabled,
  }) : super(
         initialValue: TimeRange(start: startTime, end: endTime),
         autovalidateMode: autovalidateMode,
         validator: (value) {
           final start = value?.start;
           final end = value?.end;
           if (start != null && end != null) {
             final startMinutes = start.hour * 60 + start.minute;
             final endMinutes = end.hour * 60 + end.minute;
             if (endMinutes < startMinutes) {
               return 'L\'orario di fine deve essere successivo all\'orario di inizio';
             }
           }
           return null; // no error
         },
         builder: (field) {
           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               TimeRangePicker(
                 startTime: field.value?.start,
                 endTime: field.value?.end,
                 onStartChanged: (t) {
                   final currentEnd = field.value?.end;

                   TimeOfDay? newEnd = currentEnd;

                   if (t == null) {
                     newEnd = null;
                   } else if (currentEnd != null) {
                     final startMinutes = t.hour * 60 + t.minute;
                     final endMinutes = currentEnd.hour * 60 + currentEnd.minute;

                     if (endMinutes < startMinutes) {
                       newEnd = t; // clamp end to start
                     }
                   }

                   field.didChange(TimeRange(start: t, end: newEnd));
                   onStartChanged(t);
                   onEndChanged(newEnd);
                 },

                 onEndChanged: (picked) {
                   if (picked == null) {
                     field.didChange(TimeRange(start: field.value?.start, end: null));
                     onEndChanged(null);
                     return;
                   }

                   final start = field.value?.start;
                   if (start != null) {
                     final pickedMinutes = picked.hour * 60 + picked.minute;
                     final startMinutes = start.hour * 60 + start.minute;

                     if (pickedMinutes < startMinutes) {
                       // force endTime to startTime in case someone picks an invalid end time (before start time)
                       field.didChange(TimeRange(start: start, end: start));
                       onEndChanged(start);
                       return;
                     }
                   }

                   field.didChange(TimeRange(start: field.value?.start, end: picked));
                   onEndChanged(picked);
                 },
               ),
               if (field.hasError)
                 Padding(
                   padding: const EdgeInsets.only(top: 4),
                   child: Text(field.errorText!, style: TextStyle(color: Colors.red[700], fontSize: 12)),
                 ),
             ],
           );
         },
       );
}

class TimeRange {
  final TimeOfDay? start;
  final TimeOfDay? end;

  TimeRange({this.start, this.end});
}

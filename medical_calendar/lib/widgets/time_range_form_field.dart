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
                   field.didChange(TimeRange(start: t, end: field.value?.end));
                   onStartChanged(t);
                 },
                 onEndChanged: (t) {
                   field.didChange(TimeRange(start: field.value?.start, end: t));
                   onEndChanged(t);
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

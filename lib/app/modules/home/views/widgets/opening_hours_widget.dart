import 'package:flutter/material.dart';

class OpeningHoursWidget extends StatefulWidget {
  final bool openNow;
  final String closingTime;
  final String closingIn;
  final List<String> weekdayText;

  const OpeningHoursWidget({
    super.key,
    required this.openNow,
    required this.closingTime,
    required this.closingIn,
    required this.weekdayText,
  });

  @override
  State<OpeningHoursWidget> createState() => _OpeningHoursWidgetState();
}

class _OpeningHoursWidgetState extends State<OpeningHoursWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final openColor = widget.openNow ? Colors.green : Colors.red;
    final openText = widget.openNow ? "Open Now" : "Closed";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row
        InkWell(
          onTap: (){
            setState(() => _isExpanded = !_isExpanded);
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Open status + until time
                  Row(
                    children: [
                      Text(openText,
                          style: TextStyle(
                              color: openColor,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 4),
                      Text("Until ${widget.closingTime}",
                          style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.closingIn,
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
              // Expand/collapse arrow
              InkWell(
                onTap: () {
                  setState(() => _isExpanded = !_isExpanded);
                },
                child: Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.black,
                ),
              )
            ],
          ),
        ),

        // Expanded content
        if (_isExpanded) ...[
          const Divider(height: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: widget.weekdayText
                .map(
                  (day) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  day,
                  style: const TextStyle(color: Colors.black87),
                ),
              ),
            )
                .toList(),
          )
        ]
      ],
    );
  }
}

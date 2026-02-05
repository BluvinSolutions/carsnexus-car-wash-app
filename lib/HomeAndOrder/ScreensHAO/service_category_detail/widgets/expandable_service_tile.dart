import 'package:flutter/material.dart';

import '../service_static_config.dart';

class ExpandableServiceTile extends StatelessWidget {
	final StaticSubService subService;

	const ExpandableServiceTile({super.key, required this.subService});

	@override
	Widget build(BuildContext context) {
		return ExpansionTile(
			title: Text(subService.title),
			subtitle: subService.description != null ? Text(subService.description!) : null,
			children: [
				Padding(
					padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
					child: Row(
						mainAxisAlignment: MainAxisAlignment.spaceBetween,
						children: [
							Text('Duration: ${subService.durationMinutes} mins'),
							Text('₹${subService.price.toStringAsFixed(0)}'),
						],
					),
				),
			],
		);
	}
}


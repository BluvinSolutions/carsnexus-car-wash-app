import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';

import '../../../Widgets/gradient_button.dart';
import 'service_static_config.dart';
import '../add_new_address.dart';

class ServiceCategoryDetailScreen extends StatelessWidget {
	final int serviceId;

	const ServiceCategoryDetailScreen({super.key, required this.serviceId});

	@override
	Widget build(BuildContext context) {
		final config = staticServiceConfigMap[serviceId];

		if (config == null) {
			return const Scaffold(
				appBar: GradientAppBar(title: Text('Service')),
				body: Center(
					child: Text('Service details not available'),
				),
			);
		}

		return Scaffold(
			appBar: GradientAppBar(
				title: Text(config.name),
				centerTitle: true,
			),
			body: Column(
				children: [
					Expanded(
						child: ListView.separated(
							padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
							itemCount: config.subServices.length,
							separatorBuilder: (_, __) => const SizedBox(height: 12),
							itemBuilder: (context, index) {
								final sub = config.subServices[index];
								return Card(
									shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
									elevation: 2,
									color: Colors.white,
									child: Padding(
										padding: const EdgeInsets.all(16.0),
										child: Column(
											crossAxisAlignment: CrossAxisAlignment.start,
											children: [
												Text(
													sub.title,
													style: GoogleFonts.poppins(
														fontSize: 16,
														fontWeight: FontWeight.w700,
														color: Theme.of(context).textTheme.bodyLarge?.color,
													),
												),
												const SizedBox(height: 8),
												if (sub.description != null && sub.description!.isNotEmpty)
													Text(
														sub.description!,
                            maxLines: 7,
														style: GoogleFonts.poppins(
															fontSize: 13,
															fontWeight: FontWeight.w400,
															color: Theme.of(context).textTheme.bodySmall?.color,
														),
													),
												const SizedBox(height: 10),
												Text(
													'Duration: ${sub.durationMinutes} mins',
													style: GoogleFonts.poppins(
														fontSize: 12,
														fontWeight: FontWeight.w500,
														color: Theme.of(context).textTheme.bodySmall?.color,
													),
												),
											],
										),
									),
								);
							},
						),
					),
					SafeArea(
						top: false,
						child: Padding(
							padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
							child: GradientButton(
                text: 'Proceed',
                height: 48,
                borderRadius: 12,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AddNewAddressScreen(),
                    ),
                  );
                },
              ),
						),
					),
				],
			),
		);
	}
}


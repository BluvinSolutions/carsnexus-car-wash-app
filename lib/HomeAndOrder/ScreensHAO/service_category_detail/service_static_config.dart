
class StaticSubService {
	final int id;
	final String title;
	final String? description;
	final double price;
	final int durationMinutes;

	const StaticSubService({
		required this.id,
		required this.title,
		this.description,
		required this.price,
		this.durationMinutes = 0,
	});
}

class StaticServiceConfig {
	final int id;
	final String name;
	final String? description;
	final List<StaticSubService> subServices;

	const StaticServiceConfig({
		required this.id,
		required this.name,
		this.description,
		this.subServices = const [],
	});
}

/// Map of service id -> static configuration for that service.
/// Keys use the service `id` (int).
final Map<int, StaticServiceConfig> staticServiceConfigMap = {
	// 1: Car Wash
	1: const StaticServiceConfig(
		id: 1,
		name: 'Car Wash',
		description: 'Exterior cleaning and wash packages',
		subServices: [
			StaticSubService(
				id: 101,
				title: 'Exterior Basic Cleaning',
				description: 'Quick exterior cleaning to remove surface dust and mud.\nIdeal for maintaining cleanliness between regular washes.',
				price: 299.0,
				durationMinutes: 25,
			),
			StaticSubService(
				id: 102,
				title: 'Exterior Detailed Cleaning',
				description: 'Detailed exterior cleaning with foam wash and hand drying.\nFocuses on body panels, mirrors, and exterior trims.',
				price: 599.0,
				durationMinutes: 45,
			),
		],
	),

	// 2: Interior Cleaning
	2: const StaticServiceConfig(
		id: 2,
		name: 'Interior Cleaning',
		description: 'Interior vacuuming, shampoo and detailing',
		subServices: [
			StaticSubService(
				id: 201,
				title: 'Interior Basic Cleaning',
				description: 'Thorough vacuuming of seats, floor mats, and carpets.\nRemoves dust, crumbs, and everyday interior dirt.',
				price: 399.0,
				durationMinutes: 30,
			),
			StaticSubService(
				id: 202,
				title: 'Interior Deep Cleaning',
				description: 'Deep cleaning of seats, mats, dashboard, and door panels.\nIncludes stain removal and interior hookup for a fresh finish.',
				price: 999.0,
				durationMinutes: 90,
			),
		],
	),

	// 3: Exterior Cleaning
	3: const StaticServiceConfig(
		id: 3,
		name: 'Exterior Cleaning',
		description: 'Exterior body wash and protection',
		subServices: [
			StaticSubService(
				id: 301,
				title: 'Exterior Surface Cleaning',
				description: 'Quick wash to remove surface dust and dirt.\nKeeps your car looking neat and tidy.',
				price: 249.0,
				durationMinutes: 20,
			),
			StaticSubService(
				id: 302,
				title: 'Exterior Shine & Protection',
				description: 'Detailed wash with wax polish for extra shine.\nProtects paintwork from environmental elements.',
				price: 549.0,
				durationMinutes: 40,
			),
		],
	),

	// 4: Engine Wash
	4: const StaticServiceConfig(
		id: 4,
		name: 'Engine Wash',
		description: 'Engine bay cleaning and detailing',
		subServices: [
			StaticSubService(
				id: 401,
				title: 'Engine Surface Cleaning',
				description: 'Removes surface dust and oil from the engine bay.\nKeeps the engine looking clean and maintained.',
				price: 349.0,
				durationMinutes: 25,
			),
			StaticSubService(
				id: 402,
				title: 'Deep Engine Cleaning',
				description: 'Thorough degreasing and cleaning of engine components.\nIncludes dressing for a like-new appearance.',
				price: 649.0,
				durationMinutes: 45,
			),
		],
	),

	// 5: Car Spa & Cleaning
	5: const StaticServiceConfig(
		id: 5,
		name: 'Car Spa & Cleaning',
		description: 'Complete detailing and spa treatments',
		subServices: [
			StaticSubService(
				id: 501,
				title: 'Interior & Exterior Spa',
				description: 'Complete detailing for both inside and outside.\nIncludes seat shampooing and exterior polishing.',
				price: 1499.0,
				durationMinutes: 120,
			),
			StaticSubService(
				id: 502,
				title: 'Odor Removal & Sanitization',
				description: 'Specialized treatment to remove bad smells.\nKills bacteria and leaves a fresh scent.',
				price: 699.0,
				durationMinutes: 45,
			),
		],
	),

	// 6: Periodic Maintenance
	6: const StaticServiceConfig(
		id: 6,
		name: 'Periodic Maintenance',
		description: 'Routine checks and scheduled maintenance',
		subServices: [
			StaticSubService(
				id: 601,
				title: 'Basic Maintenance Check',
				description: 'Routine inspection of vital car components.\nIncludes fluid top-ups and tire pressure check.',
				price: 499.0,
				durationMinutes: 45,
			),
			StaticSubService(
				id: 602,
				title: 'Scheduled Maintenance',
				description: 'Comprehensive service as per manufacturer schedule.\nEnsures warranty compliance and reliability.',
				price: 1999.0,
				durationMinutes: 150,
			),
		],
	),

	// 7: General / Full Service
	7: const StaticServiceConfig(
		id: 7,
		name: 'General / Full Service',
		description: 'Complete mechanical and electrical service',
		subServices: [
			StaticSubService(
				id: 701,
				title: 'Standard General Service',
				description: 'Oil change, oil filter replacement, and general checkup.\nIdeal for regular vehicle upkeep.',
				price: 2499.0,
				durationMinutes: 90,
			),
			StaticSubService(
				id: 702,
				title: 'Comprehensive Full Service',
				description: 'Extensive service covering engine, brakes, and electricals.\nIncludes wheel alignment and balancing.',
				price: 4999.0,
				durationMinutes: 240,
			),
		],
	),

	// 8: Car Inspection
	8: const StaticServiceConfig(
		id: 8,
		name: 'Car Inspection',
		description: 'Vehicle health check and diagnostics',
		subServices: [
			StaticSubService(
				id: 801,
				title: 'Pre-Purchase Inspection',
				description: 'Detailed check before buying a used car.\nIncludes engine, body, and electrical inspection.',
				price: 999.0,
				durationMinutes: 60,
			),
			StaticSubService(
				id: 802,
				title: 'Comprehensive Health Check',
				description: 'Full vehicle diagnostic scan and physical check.\nIdentifies hidden issues and upcoming repairs.',
				price: 1499.0,
				durationMinutes: 90,
			),
		],
	),

	// 9: Polishing
	9: const StaticServiceConfig(
		id: 9,
		name: 'Polishing',
		description: 'Paint correction and shine enhancement',
		subServices: [
			StaticSubService(
				id: 901,
				title: 'Rubbing & Polishing',
				description: 'Removes minor scratches and swirl marks.\nRestores paint shine and smoothness.',
				price: 1299.0,
				durationMinutes: 120,
			),
			StaticSubService(
				id: 902,
				title: 'Ceramic Coating',
				description: 'Premium protection for long-lasting gloss.\nHydrophobic layer repels water and dirt.',
				price: 4999.0,
				durationMinutes: 240,
			),
		],
	),

	// 10: Denting & Painting
	10: const StaticServiceConfig(
		id: 10,
		name: 'Denting & Painting',
		description: 'Body repair and paint restoration',
		subServices: [
			StaticSubService(
				id: 1001,
				title: 'Per Panel Repair',
				description: 'Fix dents and scratches on a single panel.\nColor matching guaranteed for a seamless look.',
				price: 1999.0,
				durationMinutes: 180,
			),
			StaticSubService(
				id: 1002,
				title: 'Full Body Painting',
				description: 'Complete exterior painting for a brand new look.\nIncludes dent removal and surface preparation.',
				price: 24999.0,
				durationMinutes: 480,
			),
		],
	),

	// 11: AC Service & Repair
	11: const StaticServiceConfig(
		id: 11,
		name: 'AC Service & Repair',
		description: 'Cooling system maintenance and gas refill',
		subServices: [
			StaticSubService(
				id: 1101,
				title: 'AC Gas Top-up',
				description: 'Refill refrigerant gas for optimal cooling.\nChecks for minor leaks and system pressure.',
				price: 1499.0,
				durationMinutes: 30,
			),
			StaticSubService(
				id: 1102,
				title: 'Complete AC Service',
				description: 'Deep cleaning of cooling coil, condenser, and vents.\nIncludes gas refill and compressor oil check.',
				price: 2999.0,
				durationMinutes: 90,
			),
		],
	),

	// 12: Batteries
	12: const StaticServiceConfig(
		id: 12,
		name: 'Batteries',
		description: 'Battery health check and replacement',
		subServices: [
			StaticSubService(
				id: 1201,
				title: 'Battery Jumpstart',
				description: 'Quick assistance to start a car with a dead battery.\nIncludes battery health check.',
				price: 499.0,
				durationMinutes: 30,
			),
			StaticSubService(
				id: 1202,
				title: 'Battery Replacement',
				description: 'Installation of a new battery with warranty.\nIncludes disposal of the old battery.',
				price: 4999.0,
				durationMinutes: 45,
			),
		],
	),

	// 13: Tyre & Wheel Care
	13: const StaticServiceConfig(
		id: 13,
		name: 'Tyre & Wheel Care',
		description: 'Alignment, balancing and tyre replacement',
		subServices: [
			StaticSubService(
				id: 1301,
				title: 'Wheel Alignment & Balancing',
				description: 'Ensures tyres wear evenly and vehicle drives straight.\nReduces vibration and improves handling.',
				price: 899.0,
				durationMinutes: 60,
			),
			StaticSubService(
				id: 1302,
				title: 'Tyre Replacement (Per Tyre)',
				description: 'Fitting of new tyre and valve replacement.\nIncludes wheel balancing for the new tyre.',
				price: 3999.0,
				durationMinutes: 45,
			),
		],
	),

	// 14: Detailing Services
	14: const StaticServiceConfig(
		id: 14,
		name: 'Detailing Services',
		description: 'High-end protection and aesthetic treatments',
		subServices: [
			StaticSubService(
				id: 1401,
				title: 'Ceramic Coating',
				description: 'High-gloss protection against scratches and UV rays.\nHydrophobic layer for easy cleaning.',
				price: 9999.0,
				durationMinutes: 240,
			),
			StaticSubService(
				id: 1402,
				title: 'Paint Protection Film (PPF)',
				description: 'Invisible shield protecting paint from stone chips.\nSelf-healing properties for minor scratches.',
				price: 24999.0,
				durationMinutes: 360,
			),
		],
	),

	// 15: Windshield & Lights
	15: const StaticServiceConfig(
		id: 15,
		name: 'Windshield & Lights',
		description: 'Glass replacement and headlight restoration',
		subServices: [
			StaticSubService(
				id: 1501,
				title: 'Headlight Restoration',
				description: 'Removes yellowing and haze from headlight lenses.\nImproves night visibility and appearance.',
				price: 799.0,
				durationMinutes: 45,
			),
			StaticSubService(
				id: 1502,
				title: 'Windshield Replacement',
				description: 'Professional installation of new front glass.\nEnsures proper sealing and safety compliance.',
				price: 4999.0,
				durationMinutes: 120,
			),
		],
	),

	// 16: Suspension & Fitments
	16: const StaticServiceConfig(
		id: 16,
		name: 'Suspension & Fitments',
		description: 'Suspension repair and parts replacement',
		subServices: [
			StaticSubService(
				id: 1601,
				title: 'Suspension Inspection',
				description: 'Comprehensive check of shocks, struts, and bushes.\nIdentifies noise sources and ride issues.',
				price: 499.0,
				durationMinutes: 60,
			),
			StaticSubService(
				id: 1602,
				title: 'Shock Absorber Replacement',
				description: 'Replace worn-out shocks for a smoother ride.\nImproves braking stability and comfort.',
				price: 2999.0,
				durationMinutes: 180,
			),
		],
	),

	// 17: Clutch & Body Parts
	17: const StaticServiceConfig(
		id: 17,
		name: 'Clutch & Body Parts',
		description: 'Clutch overhaul and body panel repairs',
		subServices: [
			StaticSubService(
				id: 1701,
				title: 'Clutch Overhaul',
				description: 'Replacement of clutch plate, pressure plate, and bearing.\nRestores smooth gear shifting and acceleration.',
				price: 5999.0,
				durationMinutes: 240,
			),
			StaticSubService(
				id: 1702,
				title: 'Bumper Repair',
				description: 'Fix cracks, dents, and scuffs on bumpers.\nIncludes painting for a seamless finish.',
				price: 1999.0,
				durationMinutes: 120,
			),
		],
	),

	// 18: Add-On Services
	18: const StaticServiceConfig(
		id: 18,
		name: 'Add-On Services',
		description: 'Quick fixes and essential add-ons',
		subServices: [
			StaticSubService(
				id: 1801,
				title: 'Nitrogen Air Filling',
				description: 'Fill tyres with nitrogen for stable pressure.\nReduces tyre heating on long drives.',
				price: 199.0,
				durationMinutes: 15,
			),
			StaticSubService(
				id: 1802,
				title: 'Wiper Blade Replacement',
				description: 'Install new wiper blades for streak-free visibility.\nEssential for monsoon safety.',
				price: 499.0,
				durationMinutes: 15,
			),
		],
	),
};

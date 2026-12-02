class RideRoute {
  final String name;
  final String start;
  final String end;
  final double distanceKm;
  final String duration;
  final double rating; // placeholder values
  final String description;
  final List<(double, double)> points; // (lat, lng) waypoints, approximate

  const RideRoute({
    required this.name,
    required this.start,
    required this.end,
    required this.distanceKm,
    required this.duration,
    required this.rating,
    required this.description,
    required this.points,
  });
}

const List<RideRoute> routes = [
  RideRoute(
    name: 'KL to Genting Highlands',
    start: 'Kuala Lumpur',
    end: 'Genting Highlands',
    distanceKm: 50,
    duration: '1 hr',
    rating: 4.5,
    description:
    'Short, winding climb up to the highlands. A popular weekend ride.',
    points: [
      (3.139, 101.687),
      (3.215, 101.720),
      (3.300, 101.760),
      (3.370, 101.780),
      (3.4236, 101.7937),
    ],
  ),
  RideRoute(
    name: "KL to Fraser's Hill",
    start: 'Kuala Lumpur',
    end: "Fraser's Hill",
    distanceKm: 100,
    duration: '2 hr',
    rating: 4.6,
    description:
    'Cool mountain air and twisty roads via Kuala Kubu Bharu and The Gap.',
    points: [
      (3.139, 101.687),
      (3.250, 101.650),
      (3.420, 101.650),
      (3.560, 101.650),
      (3.620, 101.720),
      (3.714, 101.737),
    ],
  ),
  RideRoute(
    name: 'KL to Cameron Highlands',
    start: 'Kuala Lumpur',
    end: 'Tanah Rata',
    distanceKm: 200,
    duration: '3 hr 30 min',
    rating: 4.7,
    description:
    'Long highland ride through Tapah and Ringlet, with tea plantations at the top.',
    points: [
      (3.139, 101.687),
      (3.430, 101.550),
      (3.830, 101.400),
      (4.195, 101.260),
      (4.430, 101.380),
      (4.4718, 101.380),
    ],
  ),
  RideRoute(
    name: 'East-West Highway (Gerik to Jeli)',
    start: 'Gerik',
    end: 'Jeli',
    distanceKm: 120,
    duration: '2 hr',
    rating: 4.8,
    description:
    'Scenic highway across the Titiwangsa range with Temenggor Lake views.',
    points: [
      (5.430, 101.120),
      (5.550, 101.450),
      (5.600, 101.650),
      (5.700, 101.840),
    ],
  ),
  RideRoute(
    name: 'KL to Melaka',
    start: 'Kuala Lumpur',
    end: 'Melaka',
    distanceKm: 150,
    duration: '1 hr 45 min',
    rating: 4.2,
    description:
    'Easy highway ride to the historic city, good for food and sightseeing.',
    points: [
      (3.139, 101.687),
      (2.720, 101.940),
      (2.400, 102.150),
      (2.1896, 102.2501),
    ],
  ),
  RideRoute(
    name: 'KL to Port Dickson',
    start: 'Kuala Lumpur',
    end: 'Port Dickson',
    distanceKm: 95,
    duration: '1 hr 15 min',
    rating: 4.1,
    description: 'Relaxed ride down to the coast. Great for seafood and sunsets.',
    points: [
      (3.139, 101.687),
      (2.820, 101.800),
      (2.520, 101.800),
    ],
  ),
  RideRoute(
    name: 'KL to Kuantan (Karak Highway)',
    start: 'Kuala Lumpur',
    end: 'Kuantan',
    distanceKm: 260,
    duration: '3 hr 30 min',
    rating: 4.4,
    description:
    'Long east coast run through Genting Sempah, Bentong and Temerloh.',
    points: [
      (3.139, 101.687),
      (3.360, 101.770),
      (3.520, 101.910),
      (3.400, 102.050),
      (3.450, 102.420),
      (3.810, 103.330),
    ],
  ),
  RideRoute(
    name: 'Kuantan to Kuala Terengganu',
    start: 'Kuantan',
    end: 'Kuala Terengganu',
    distanceKm: 220,
    duration: '3 hr',
    rating: 4.6,
    description: 'Coastal road with beaches, fishing towns and open sea views.',
    points: [
      (3.810, 103.330),
      (4.120, 103.390),
      (4.230, 103.420),
      (4.760, 103.420),
      (5.330, 103.140),
    ],
  ),
  RideRoute(
    name: 'Penang Island Loop',
    start: 'George Town',
    end: 'George Town',
    distanceKm: 70,
    duration: '2 hr',
    rating: 4.5,
    description:
    'Round the island via Batu Ferringhi, Teluk Bahang and Balik Pulau.',
    points: [
      (5.410, 100.330),
      (5.470, 100.250),
      (5.460, 100.210),
      (5.350, 100.230),
      (5.290, 100.270),
      (5.350, 100.300),
      (5.410, 100.330),
    ],
  ),
  RideRoute(
    name: 'Langkawi Island Loop',
    start: 'Kuah',
    end: 'Kuah',
    distanceKm: 90,
    duration: '2 hr 30 min',
    rating: 4.7,
    description:
    'Island ride past Tanjung Rhu, Datai and Pantai Cenang. Quiet roads with sea views.',
    points: [
      (6.320, 99.850),
      (6.430, 99.830),
      (6.430, 99.670),
      (6.290, 99.720),
      (6.320, 99.850),
    ],
  ),
  RideRoute(
    name: 'Kota Kinabalu to Kundasang',
    start: 'Kota Kinabalu',
    end: 'Kundasang',
    distanceKm: 90,
    duration: '2 hr',
    rating: 4.8,
    description:
    'Mountain road toward Mount Kinabalu, with cool weather and views.',
    points: [
      (5.980, 116.070),
      (6.100, 116.220),
      (6.000, 116.380),
      (6.000, 116.580),
    ],
  ),
];
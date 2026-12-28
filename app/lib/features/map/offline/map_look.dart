import 'dart:ui';

import '../../../core/theme/palette.dart';

/// How the kept maps look: Resow's own ground and ink, with quiet water and
/// trees, so that the pins stand out. A MapLibre style for the layers of
/// Protomaps' basemap, version 4.
Map<String, Object?> mapLook(Palette p) {
  final dark = p.ground.computeLuminance() < 0.5;
  Color mix(Color a, Color b, double share) => Color.lerp(a, b, share)!;

  final land = dark ? p.ground : mix(p.ground, p.line, 0.35);
  final water = dark ? const Color(0xFF1C2F3A) : const Color(0xFFBFDCE9);
  final waterInk = dark ? const Color(0xFF8DB2C4) : const Color(0xFF2F6079);
  const leaf = Color(0xFF6FA56C);
  final green = mix(land, leaf, dark ? 0.16 : 0.30);
  final built = mix(land, p.ink, dark ? 0.035 : 0.025);
  final place = mix(land, p.ink, dark ? 0.09 : 0.06);
  final house = mix(land, p.ink, dark ? 0.13 : 0.09);
  final houseEdge = mix(land, p.ink, dark ? 0.22 : 0.17);
  final road = dark ? mix(land, p.ink, 0.24) : const Color(0xFFFFFFFF);
  final edge = mix(land, p.ink, dark ? 0.08 : 0.20);
  const sand = Color(0xFFF2C96B);
  final main = dark ? mix(land, sand, 0.36) : mix(road, sand, 0.50);
  final mainEdge = dark ? land : mix(sand, p.ink, 0.22);

  const zoom = ['zoom'];
  const kind = ['get', 'kind'];
  const detail = ['get', 'kind_detail'];
  const name = [
    'coalesce',
    ['get', 'name:en'],
    ['get', 'name'],
  ];
  List<Object?> isOne(Object what, List<String> of) => [
    'match', what, of, true, false, //
  ];
  // Road widths double with each zoom step, as the ground does.
  List<Object?> grow(List<double> stops) => [
    'interpolate', ['exponential', 1.6], zoom, ...stops, //
  ];

  Map<String, Object?> layer(
    String id,
    String type,
    String from, {
    Object? filter,
    double? min,
    double? max,
    Map<String, Object?> layout = const {},
    required Map<String, Object?> paint,
  }) => {
    'id': id,
    'type': type,
    'source': 'map',
    'source-layer': from,
    'filter': ?filter,
    'minzoom': ?min,
    'maxzoom': ?max,
    'layout': layout,
    'paint': paint,
  };

  Map<String, Object?> area(String id, List<String> kinds, Color color) =>
      layer(
        id,
        'fill',
        'landuse',
        filter: isOne(kind, kinds),
        paint: {'fill-color': _css(color)},
      );

  const round = {'line-cap': 'round', 'line-join': 'round'};
  List<Map<String, Object?>> way(
    String id,
    Object filter, {
    required double min,
    required List<double> width,
    required Color fill,
    required Color casing,
  }) => [
    for (final outer in const [true, false])
      layer(
        outer ? '$id-edge' : id,
        'line',
        'roads',
        filter: filter,
        min: min,
        layout: round,
        paint: {
          'line-color': _css(outer ? casing : fill),
          'line-width': grow([
            for (final (i, v) in width.indexed)
              i.isEven || !outer ? v : v + 1.4,
          ]),
        },
      ),
  ];

  Map<String, Object?> words({required Color ink, double halo = 1.4}) => {
    'text-color': _css(ink),
    'text-halo-color': _css(land),
    'text-halo-width': halo,
  };

  const regular = ['Medium'], strong = ['SemiBold'];
  final sights = [
    'hospital', 'clinic', 'doctors', 'pharmacy', 'school', 'college', //
    'university', 'kindergarten', 'police', 'post_office', 'library',
    'townhall', 'place_of_worship', 'marketplace', 'supermarket', 'mall',
    'bus_station', 'train_station', 'station', 'fuel', 'bank', 'hotel',
    'stadium', 'museum', 'park', 'cemetery', 'attraction', 'community_centre',
  ];
  final shops = [
    'restaurant', 'cafe', 'fast_food', 'convenience', 'bakery', 'butcher', //
    'hairdresser', 'clothes', 'hardware', 'guest_house', 'bus_stop',
    'commercial', 'residential', 'office', 'industrial', 'apartment',
    'apartments',
  ];
  List<Map<String, Object?>> spots(String id, List<String> kinds, double min) =>
      [
        layer(
          '$id-dot',
          'circle',
          'pois',
          min: min,
          filter: [
            'all',
            isOne(kind, kinds),
            ['has', 'name'],
          ],
          paint: {
            'circle-radius': 2.6,
            'circle-color': _css(p.inkSoft),
            'circle-stroke-width': 1.2,
            'circle-stroke-color': _css(land),
          },
        ),
        layer(
          id,
          'symbol',
          'pois',
          min: min,
          filter: [
            'all',
            isOne(kind, kinds),
            ['has', 'name'],
          ],
          layout: {
            'text-field': name,
            'text-font': regular,
            'text-size': 12,
            'text-anchor': 'top',
            'text-offset': [0, 0.5],
            'text-max-width': 8,
            'text-padding': 6,
            'symbol-sort-key': [
              'coalesce',
              ['get', 'min_zoom'],
              20,
            ],
          },
          paint: words(ink: p.inkSoft),
        ),
      ];

  Map<String, Object?> places(
    String id,
    Object filter, {
    double? min,
    double? max,
    required Object size,
    List<String> font = strong,
    Color? ink,
  }) => layer(
    id,
    'symbol',
    'places',
    filter: filter,
    min: min,
    max: max,
    layout: {
      'text-field': name,
      'text-font': font,
      'text-size': size,
      'text-max-width': 8,
      'text-padding': 8,
      'symbol-sort-key': [
        'coalesce',
        ['get', 'sort_key'],
        0,
      ],
    },
    paint: words(ink: ink ?? p.ink, halo: 1.8),
  );

  Object roads(List<String> kinds) => isOne(kind, kinds);

  return {
    'version': 8,
    'name': 'Resow',
    'sources': {
      'map': {'type': 'vector'},
    },
    'layers': [
      // No background: where no map is kept, the online one shows through.
      layer('land', 'fill', 'earth', paint: {'fill-color': _css(land)}),
      area('homes', const ['residential'], built),
      area('green', const [
        'park', 'forest', 'wood', 'grass', 'grassland', 'garden', //
        'nature_reserve', 'national_park', 'protected_area', 'golf_course',
        'village_green', 'recreation_ground', 'scrub', 'meadow', 'cemetery',
        'pitch', 'playground', 'orchard', 'zoo',
      ], green),
      area('grounds', const [
        'school', 'university', 'college', 'hospital', 'industrial', //
        'commercial', 'retail', 'military', 'railway', 'aerodrome',
        'pedestrian', 'kindergarten',
      ], place),
      layer(
        'water',
        'fill',
        'water',
        filter: [
          '==',
          ['geometry-type'],
          'Polygon',
        ],
        paint: {'fill-color': _css(water)},
      ),
      layer(
        'rivers',
        'line',
        'water',
        filter: [
          '==',
          ['geometry-type'],
          'LineString',
        ],
        layout: round,
        paint: {
          'line-color': _css(water),
          'line-width': grow([8, 0.6, 13, 1.6, 17, 6]),
        },
      ),
      layer(
        'houses',
        'fill',
        'buildings',
        min: 13.5,
        filter: [
          '==',
          ['geometry-type'],
          'Polygon',
        ],
        paint: {
          'fill-color': _css(house),
          'fill-outline-color': _css(houseEdge),
        },
      ),
      layer(
        'paths',
        'line',
        'roads',
        min: 14,
        filter: [
          'all', roads(const ['path', 'other']), //
          ['!=', detail, 'living_street'],
        ],
        layout: round,
        paint: {
          'line-color': _css(mix(land, p.ink, dark ? 0.34 : 0.30)),
          'line-width': grow([14, 0.7, 18, 2]),
          'line-dasharray': [2, 2],
        },
      ),
      ...way(
        'small-roads',
        [
          'any',
          roads(const ['minor_road']),
          ['==', detail, 'living_street'],
        ],
        min: 11.5,
        width: [11.5, 0.5, 14, 2, 18, 17],
        fill: road,
        casing: edge,
      ),
      layer(
        'rail',
        'line',
        'roads',
        min: 10,
        filter: roads(const ['rail']),
        paint: {
          'line-color': _css(mix(land, p.ink, 0.4)),
          'line-width': grow([10, 0.6, 18, 3]),
        },
      ),
      ...way(
        'roads',
        [
          'all',
          roads(const ['major_road']),
          isOne(detail, const [
            'secondary', 'tertiary', 'secondary_link', 'tertiary_link', //
          ]),
        ],
        min: 8,
        width: [8, 0.6, 12, 2, 14, 4.4, 18, 28],
        fill: road,
        casing: edge,
      ),
      ...way(
        'main-roads',
        [
          'any',
          roads(const ['highway']),
          [
            'all',
            roads(const ['major_road']),
            isOne(detail, const [
              'trunk', 'primary', 'trunk_link', 'primary_link', //
            ]),
          ],
        ],
        min: 5,
        width: [5, 0.7, 10, 2, 14, 6, 18, 34],
        fill: main,
        casing: mainEdge,
      ),
      layer(
        'borders',
        'line',
        'boundaries',
        filter: [
          '<=',
          ['to-number', detail],
          4,
        ],
        paint: {
          'line-color': _css(mix(land, p.ink, 0.42)),
          'line-width': 0.9,
          'line-dasharray': [4, 3],
        },
      ),
      layer(
        'river-names',
        'symbol',
        'water',
        min: 12,
        filter: [
          'all',
          [
            '==',
            ['geometry-type'],
            'LineString',
          ], //
          ['has', 'name'],
        ],
        layout: {
          'symbol-placement': 'line',
          'text-field': name,
          'text-font': const ['Medium Italic'],
          'text-size': 12,
          'symbol-spacing': 400,
        },
        paint: words(ink: waterInk),
      ),
      ...spots('shops', shops, 16),
      ...spots('sights', sights, 14.5),
      layer(
        'lake-names',
        'symbol',
        'water',
        min: 9,
        filter: [
          'all',
          [
            '==',
            ['geometry-type'],
            'Point',
          ],
          ['has', 'name'],
          ['!=', kind, 'swimming_pool'],
        ],
        layout: {
          'text-field': name,
          'text-font': const ['Medium Italic'],
          'text-size': 12,
          'text-max-width': 7,
        },
        paint: words(ink: waterInk),
      ),
      for (final (id, kinds, min) in const [
        ('small-road-names', ['minor_road', 'other'], 14.5),
        ('road-names', ['major_road', 'highway'], 12.0),
      ])
        layer(
          id,
          'symbol',
          'roads',
          min: min,
          filter: [
            'all',
            roads(kinds),
            ['has', 'name'],
          ],
          layout: {
            'symbol-placement': 'line',
            'text-field': name,
            'text-font': regular,
            'text-size': [
              'interpolate', ['linear'], zoom, 12, 11, 17, 14, //
            ],
            'symbol-spacing': 320,
          },
          paint: words(ink: p.ink),
        ),
      places(
        'estates',
        isOne(kind, const ['neighbourhood', 'macrohood']),
        min: 11,
        max: 17,
        size: [
          'interpolate',
          ['linear'],
          zoom,
          11,
          11.5,
          15,
          14,
        ],
        font: regular,
        ink: p.inkSoft,
      ),
      places(
        'villages',
        [
          'all',
          ['==', kind, 'locality'],
          [
            '!',
            isOne(detail, const ['city', 'town']),
          ],
        ],
        min: 10,
        max: 17,
        size: [
          'interpolate',
          ['linear'],
          zoom,
          10,
          11.5,
          15,
          14.5,
        ],
      ),
      places(
        'towns',
        [
          'all',
          ['==', kind, 'locality'],
          isOne(detail, const ['city', 'town']),
        ],
        min: 5,
        max: 16,
        size: [
          'interpolate',
          ['linear'],
          zoom,
          5,
          12,
          12,
          18,
        ],
      ),
      places('countries', const ['==', kind, 'country'], max: 6, size: 14),
    ],
  };
}

String _css(Color c) {
  int part(double v) => (v * 255).round();
  return 'rgb(${part(c.r)},${part(c.g)},${part(c.b)})';
}

<?php

declare(strict_types=1);

namespace MapBackend;

use RuntimeException;

final class MapController
{
    private const NOMINATIM_BASE = 'https://nominatim.openstreetmap.org';
    private const OVERPASS_BASE = 'https://overpass-api.de/api/interpreter';
    private const SERVICE_AREA_MESSAGE = 'التطبيق غير متوفر في هذا المكان';
    private const FAYOUM_MIN_LAT = 28.9614586;
    private const FAYOUM_MAX_LAT = 29.7162700;
    private const FAYOUM_MIN_LON = 29.8505511;
    private const FAYOUM_MAX_LON    = 30.9500000;
    private const CACHE_TTL_SECONDS = 3600;

    private HttpClient $http;
    private string $cacheDir;

    public function __construct(HttpClient $http)
    {
        $this->http = $http;
        $this->cacheDir = sys_get_temp_dir() . DIRECTORY_SEPARATOR . 'mapbackend_cache';
    }

    /**
     * GET /api/search?q=location_name
     */
    /**
     * Accepts any keyword (Arabic or English) and returns ALL matching POIs in Fayoum.
     */
    public function search(array $query): void
    {
        $q = trim((string)($query['q'] ?? ''));
        if ($q === '') {
            ApiResponse::error('Query parameter "q" is required.', 422);
        }
        if (mb_strlen($q) < 2 || mb_strlen($q) > 120) {
            ApiResponse::error('Query "q" must be between 2 and 120 characters.', 422);
        }

        $cacheKey = 'search_v3_' . md5(mb_strtolower($q));
        $cached   = $this->readCache($cacheKey);
        if ($cached !== null) {
            ApiResponse::success($cached);
        }

        $places = $this->resolveQuery($q);

        if ($places === []) {
            ApiResponse::error('No results found inside Fayoum for the provided query.', 404, [
                'service_area' => 'Fayoum, Egypt',
            ]);
        }

        $places = $this->rankResults($places, $q);
        $response = ['count' => count($places), 'results' => $places];

        $this->writeCache($cacheKey, $response);
        ApiResponse::success($response);
    }

    // =========================================================================
    // Core search resolution
    // =========================================================================

    /**
     * Combine all three search strategies, deduplicate, rank.
     *
     * @return list<array{name:string,type:string,lat:string,lon:string}>
     */
    private function resolveQuery(string $query): array
    {
        if ($this->isAllFayoumQuery($query)) {
            $all = array_merge($this->fetchAllIndexedPlacesInFayoum(), $this->searchLocalPlaces($query, true));
            $deduped = [];
            foreach ($all as $p) {
                $deduped[$p['_uid']] = $p;
            }
            return array_values(array_map(static function (array $p): array {
                unset($p['_uid']);
                return $p;
            }, $deduped));
        }

        $categoryFilters = $this->detectPoiFilters($query);
        $bucket = [];

        // Strategy 0 - curated local index (high-priority fallback for missing OSM entries)
        foreach ($this->searchLocalPlaces($query, false) as $p) {
            $bucket[$p['_uid']] = $p;
        }

        // Strategy 1 – exact OSM tag match (broadest coverage for known types)
        if ($categoryFilters !== []) {
            foreach ($this->fetchCategoryPoisInFayoum($categoryFilters) as $p) {
                $bucket[$p['_uid']] = $p;
            }
        }

        // Strategy 2 – name/tag regex on Overpass (catches unknown / named places)
        foreach ($this->searchByNameRegex($query) as $p) {
            $bucket[$p['_uid']] = $p;
        }

        // Strategy 3 – Nominatim bounded search (addresses, districts, landmarks)
        foreach ($this->searchViaNominatim($query) as $p) {
            $bucket[$p['_uid']] = $p;
        }

        return array_values(array_map(static function (array $p): array {
            unset($p['_uid']);
            return $p;
        }, $bucket));
    }

    /**
     * Search in curated local places list for names that may be missing from OSM.
     *
     * @return list<array<string,mixed>>
     */
    private function searchLocalPlaces(string $query, bool $includeAll): array
    {
        $normalizedQuery = $this->normalizeSearchText($query);
        $filters = $this->detectPoiFilters($query);
        $allowedTypes = [];
        foreach ($filters as $pair) {
            $allowedTypes[$pair[1]] = true;
        }

        $results = [];
        foreach (LocalPlaces::all() as $idx => $place) {
            $lat = isset($place['lat']) ? (float)$place['lat'] : 0.0;
            $lon = isset($place['lon']) ? (float)$place['lon'] : 0.0;
            if (!$this->isInFayoumBounds($lat, $lon)) {
                continue;
            }

            $type = (string)($place['type'] ?? 'place');
            $typeMatch = $allowedTypes !== [] && isset($allowedTypes[$type]);
            $textMatch = $this->matchesLocalPlace($place, $normalizedQuery);

            if (!$includeAll && !$textMatch && !$typeMatch) {
                continue;
            }

            $results[] = [
                '_uid' => 'local:' . $idx,
                'name' => (string)($place['name'] ?? ''),
                'type' => $type,
                'lat' => (string)$lat,
                'lon' => (string)$lon,
            ];
        }

        return $results;
    }

    private function matchesLocalPlace(array $place, string $normalizedQuery): bool
    {
        if ($normalizedQuery === '' || $this->isAllFayoumQuery($normalizedQuery)) {
            return true;
        }

        $haystacks = [
            $this->normalizeSearchText((string)($place['name'] ?? '')),
            $this->normalizeSearchText((string)($place['type'] ?? '')),
        ];

        $aliases = $place['aliases'] ?? [];
        if (is_array($aliases)) {
            foreach ($aliases as $alias) {
                $haystacks[] = $this->normalizeSearchText((string)$alias);
            }
        }

        foreach ($haystacks as $h) {
            if ($h !== '' && str_contains($h, $normalizedQuery)) {
                return true;
            }
        }

        $tokens = array_values(array_filter(explode(' ', $normalizedQuery), static fn (string $t): bool => $t !== ''));
        if ($tokens === []) {
            return false;
        }

        foreach ($haystacks as $h) {
            if ($h === '') {
                continue;
            }
            $allFound = true;
            foreach ($tokens as $token) {
                if (!str_contains($h, $token)) {
                    $allFound = false;
                    break;
                }
            }
            if ($allFound) {
                return true;
            }
        }

        return false;
    }

    /**
     * Search POIs by text inside Fayoum bounds only using Overpass.
     *
     * @return list<array{id:string,name:string,display_name:string,latitude:float,longitude:float,source:string,osm_type:string}>
     */
    private function searchPoisInFayoum(string $query, int $limit = 60): array
    {
        $escaped = $this->escapeOverpassRegex($query);
        $bbox    = $this->getOverpassBbox();

        $overpassQuery = sprintf(
            '[out:json][timeout:25];(node(if: t["name"] =~ "%1$s",i || t["name:ar"] =~ "%1$s",i || t["name:en"] =~ "%1$s",i || t["amenity"] =~ "%1$s",i || t["shop"] =~ "%1$s",i || t["tourism"] =~ "%1$s",i || t["leisure"] =~ "%1$s",i || t["healthcare"] =~ "%1$s",i || t["office"] =~ "%1$s",i || t["barrier"] =~ "%1$s",i || t["place"] =~ "%1$s",i)(%3$s);way(if: t["name"] =~ "%1$s",i || t["name:ar"] =~ "%1$s",i || t["name:en"] =~ "%1$s",i || t["amenity"] =~ "%1$s",i || t["shop"] =~ "%1$s",i || t["tourism"] =~ "%1$s",i || t["leisure"] =~ "%1$s",i || t["healthcare"] =~ "%1$s",i || t["office"] =~ "%1$s",i || t["barrier"] =~ "%1$s",i || t["place"] =~ "%1$s",i)(%3$s););out center %2$d;',
            $escaped,
            $limit,
            $bbox
        );

        try {
            $result = $this->http->postFormJson(self::OVERPASS_BASE, [
                'data' => $overpassQuery,
            ]);
        } catch (RuntimeException) {
            return [];
        }

        $elements = $result['elements'] ?? [];
        if (!is_array($elements)) {
            return [];
        }

        $places = [];
        $seen = [];
        foreach ($elements as $el) {
            if (!is_array($el)) {
                continue;
            }

            $placeLat = $el['lat'] ?? ($el['center']['lat'] ?? null);
            $placeLon = $el['lon'] ?? ($el['center']['lon'] ?? null);
            if (!is_numeric($placeLat) || !is_numeric($placeLon)) {
                continue;
            }

            $lat = (float)$placeLat;
            $lon = (float)$placeLon;
            if (!$this->isInFayoumBounds($lat, $lon)) {
                continue;
            }

            $name = (string)($el['tags']['name'] ?? $el['tags']['name:ar'] ?? $el['tags']['name:en'] ?? 'Unnamed place');
            $category = (string)($el['tags']['amenity'] ?? $el['tags']['shop'] ?? $el['tags']['tourism'] ?? $el['tags']['leisure'] ?? $el['tags']['healthcare'] ?? $el['tags']['office'] ?? 'place');
            $osmType = (string)($el['type'] ?? '');
            $id = (string)($el['id'] ?? '');
            if ($osmType === '' || $id === '') {
                continue;
            }

            $unique = $osmType . ':' . $id;
            if (isset($seen[$unique])) {
                continue;
            }
            $seen[$unique] = true;

            $places[] = [
                'id' => $id,
                'name' => $name,
                'display_name' => $name . ' (' . $category . ', Fayoum)',
                'latitude' => $lat,
                'longitude' => $lon,
                'source' => 'overpass',
                'osm_type' => $osmType,
            ];
        }

        return $places;
    }

    // =========================================================================
    // Search strategies
    // =========================================================================

    /**
     * Fetch ALL POIs matching known OSM tag pairs inside the Fayoum bbox.
     * Searches nodes, ways, AND relations. No hard limit.
     *
     * @param list<array{0:string,1:string}> $filters
     * @return list<array<string,mixed>>
     */
    private function fetchCategoryPoisInFayoum(array $filters): array
    {
        if ($filters === []) {
            return [];
        }

        $bbox   = $this->getOverpassBbox();
        $blocks = [];
        foreach ($filters as [$key, $value]) {
            $k = $this->escapeOverpassValue($key);
            $v = $this->escapeOverpassValue($value);
            $blocks[] = sprintf(
                'node["%1$s"="%2$s"](%3$s);way["%1$s"="%2$s"](%3$s);relation["%1$s"="%2$s"](%3$s);',
                $k, $v, $bbox
            );
        }

        return $this->executeOverpassAndFormat(
            sprintf('[out:json][timeout:30];(%s);out center;', implode('', $blocks))
        );
    }

    /**
     * Search by name/tag regex across nodes, ways, and relations.
     *
     * @return list<array<string,mixed>>
     */
    private function searchByNameRegex(string $query): array
    {
        $esc  = $this->escapeOverpassRegex($query);
        $bbox = $this->getOverpassBbox();

        $tags  = ['name', 'name:ar', 'name:en', 'amenity', 'shop', 'tourism', 'leisure', 'healthcare', 'office'];
        $types = ['node', 'way', 'relation'];

        $blocks = [];
        foreach ($types as $t) {
            foreach ($tags as $tag) {
                $blocks[] = sprintf('%s["%s"~"%s",i](%s);', $t, $tag, $esc, $bbox);
            }
        }

        return $this->executeOverpassAndFormat(
            sprintf('[out:json][timeout:30];(%s);out center;', implode('', $blocks))
        );
    }

    /**
     * Use Nominatim bounded to Fayoum viewbox for address and landmark search.
     *
     * @return list<array<string,mixed>>
     */
    private function searchViaNominatim(string $query): array
    {
        try {
            $result = $this->http->getJson(self::NOMINATIM_BASE . '/search', [
                'q'              => $query . ', Fayoum, Egypt',
                'format'         => 'jsonv2',
                'limit'          => 50,
                'addressdetails' => 1,
                'countrycodes'   => 'eg',
                'viewbox'        => $this->getFayoumViewbox(),
                'bounded'        => 1,
            ]);
        } catch (RuntimeException) {
            return [];
        }

        $places = [];
        foreach ($result as $item) {
            if (!is_array($item) || !$this->isFayoumSearchResult($item)) {
                continue;
            }
            $lat  = (float)($item['lat'] ?? 0);
            $lon  = (float)($item['lon'] ?? 0);
            $name = $this->extractNameFromSearchItem($item);
            $type = (string)($item['type'] ?? $item['class'] ?? 'place');

            $places[] = [
                '_uid' => 'nom:' . md5($lat . ',' . $lon),
                'name' => $name !== '' ? $name : $type,
                'type' => $type,
                'lat'  => (string)$lat,
                'lon'  => (string)$lon,
            ];
        }

        return $places;
    }

    /**
     * Execute Overpass query and return unified [{_uid, name, type, lat, lon}] list.
     *
     * @return list<array<string,mixed>>
     */
    private function executeOverpassAndFormat(string $overpassQuery): array
    {
        try {
            $result = $this->http->postFormJson(self::OVERPASS_BASE, ['data' => $overpassQuery]);
        } catch (RuntimeException) {
            return [];
        }

        $elements = $result['elements'] ?? [];
        if (!is_array($elements)) {
            return [];
        }

        $places = [];
        foreach ($elements as $el) {
            if (!is_array($el)) {
                continue;
            }

            $placeLat = $el['lat'] ?? ($el['center']['lat'] ?? null);
            $placeLon = $el['lon'] ?? ($el['center']['lon'] ?? null);
            if (!is_numeric($placeLat) || !is_numeric($placeLon)) {
                continue;
            }

            $lat = (float)$placeLat;
            $lon = (float)$placeLon;
            if (!$this->isInFayoumBounds($lat, $lon)) {
                continue;
            }

            $osmType = (string)($el['type'] ?? '');
            $id      = (string)($el['id'] ?? '');
            if ($osmType === '' || $id === '') {
                continue;
            }

            $tags = is_array($el['tags'] ?? null) ? $el['tags'] : [];
            $name = (string)($tags['name'] ?? $tags['name:ar'] ?? $tags['name:en'] ?? '');
            $type = (string)(
                $tags['amenity']    ??
                $tags['shop']       ??
                $tags['tourism']    ??
                $tags['leisure']    ??
                $tags['healthcare'] ??
                $tags['office']     ??
                $tags['barrier']    ??
                $tags['place']      ??
                $tags['highway']    ??
                'place'
            );

            $places[] = [
                '_uid' => $osmType . ':' . $id,
                'name' => $name !== '' ? $name : $type,
                'type' => $type,
                'lat'  => (string)$lat,
                'lon'  => (string)$lon,
            ];
        }

        return $places;
    }

    // =========================================================================
    // Relevance ranking
    // =========================================================================

    /**
     * @param list<array{name:string,type:string,lat:string,lon:string}> $places
     * @return list<array{name:string,type:string,lat:string,lon:string}>
     */
    private function rankResults(array $places, string $query): array
    {
        $nq = $this->normalizeSearchText($query);
        usort($places, function (array $a, array $b) use ($nq): int {
            return $this->relevanceScore($b, $nq) <=> $this->relevanceScore($a, $nq);
        });
        return $places;
    }

    private function relevanceScore(array $place, string $normalizedQuery): int
    {
        $name = $this->normalizeSearchText((string)($place['name'] ?? ''));
        $type = $this->normalizeSearchText((string)($place['type'] ?? ''));

        if ($name === $normalizedQuery)                return 100;
        if ($type === $normalizedQuery)                return 90;
        if (str_starts_with($name, $normalizedQuery))  return 80;
        if (str_contains($name, $normalizedQuery))     return 70;
        if (str_contains($type, $normalizedQuery))     return 60;
        return 10;
    }

    // =========================================================================
    // File-based cache (1 hour TTL)
    // =========================================================================

    private function readCache(string $key): ?array
    {
        $file = $this->cacheDir . DIRECTORY_SEPARATOR . $key . '.json';
        if (!file_exists($file)) {
            return null;
        }
        if ((time() - (int)filemtime($file)) > self::CACHE_TTL_SECONDS) {
            @unlink($file);
            return null;
        }
        $raw = @file_get_contents($file);
        if ($raw === false) {
            return null;
        }
        $decoded = json_decode($raw, true);
        return is_array($decoded) ? $decoded : null;
    }

    private function writeCache(string $key, array $data): void
    {
        if (!is_dir($this->cacheDir)) {
            @mkdir($this->cacheDir, 0700, true);
        }
        @file_put_contents(
            $this->cacheDir . DIRECTORY_SEPARATOR . $key . '.json',
            json_encode($data, JSON_UNESCAPED_UNICODE),
            LOCK_EX
        );
    }

    private function getFayoumViewbox(): string
    {
        // Nominatim expects: left,top,right,bottom => minLon,maxLat,maxLon,minLat
        return sprintf('%F,%F,%F,%F', self::FAYOUM_MIN_LON, self::FAYOUM_MAX_LAT, self::FAYOUM_MAX_LON, self::FAYOUM_MIN_LAT);
    }

    private function getOverpassBbox(): string
    {
        // Overpass bbox format: south,west,north,east = minLat,minLon,maxLat,maxLon
        return sprintf('%F,%F,%F,%F', self::FAYOUM_MIN_LAT, self::FAYOUM_MIN_LON, self::FAYOUM_MAX_LAT, self::FAYOUM_MAX_LON);
    }

    private function escapeOverpassRegex(string $value): string
    {
        $escaped = preg_quote(trim($value), '/');
        // Overpass regex is delimited by quotes, so escape quote/backslash as well.
        return str_replace(['\\', '"'], ['\\\\', '\\"'], $escaped);
    }

    private function escapeOverpassValue(string $value): string
    {
        return str_replace(['\\', '"'], ['\\\\', '\\"'], trim($value));
    }

    /**
     * @param list<array{0:string,1:string}> $filters
     */
    /**
     * @return list<array{0:string,1:string}>
     */
    private function detectPoiFilters(string $query): array
    {
        $normalized = $this->normalizeSearchText($query);
        if ($normalized === '') {
            return [];
        }

        $matchedCategories = [];
        foreach ($this->getPoiCategoryKeywords() as $category => $keywords) {
            foreach ($keywords as $keyword) {
                if (str_contains($normalized, $this->normalizeSearchText($keyword))) {
                    $matchedCategories[$category] = true;
                    break;
                }
            }
        }

        $filters = [];
        foreach (array_keys($matchedCategories) as $category) {
            foreach ($this->getPoiCategoryFilters()[$category] ?? [] as $pair) {
                $filters[$pair[0] . ':' . $pair[1]] = $pair;
            }
        }

        return array_values($filters);
    }

    /**
     * Queries like "all", "كل حاجه", "كل حاجة" should return all indexed place categories in Fayoum.
     */
    private function isAllFayoumQuery(string $query): bool
    {
        $normalized = $this->normalizeSearchText($query);
        if ($normalized === '') {
            return false;
        }

        $keywords = [
            'all',
            'everything',
            'all places',
            'all in fayoum',
            'كل حاجه',
            'كل حاجة',
            'كل الاماكن',
            'جميع الاماكن',
            'اي مكان',
            'اي حاجه',
            'اي حاجة',
        ];

        foreach ($keywords as $kw) {
            if (str_contains($normalized, $this->normalizeSearchText($kw))) {
                return true;
            }
        }

        return false;
    }

    /**
     * @return list<array<string,mixed>>
     */
    private function fetchAllIndexedPlacesInFayoum(): array
    {
        return $this->fetchCategoryPoisInFayoum($this->getAllPoiFilters());
    }

    /**
     * @return list<array{0:string,1:string}>
     */
    private function getAllPoiFilters(): array
    {
        $unique = [];
        foreach ($this->getPoiCategoryFilters() as $pairs) {
            foreach ($pairs as $pair) {
                $unique[$pair[0] . ':' . $pair[1]] = $pair;
            }
        }

        return array_values($unique);
    }

    /**
     * @return array<string, list<string>>
     */
    private function getPoiCategoryKeywords(): array
    {
        return [
            'restaurant' => ['restaurant', 'restaurants', 'مطعم', 'مطاعم'],
            'cafe'        => ['cafe', 'cafes', 'coffee', 'coffee shop', 'قهوة', 'قهوه', 'كافيه', 'كافيهات', 'كوفي', 'كوفي شوب', 'كافية'],
            'hotel'       => ['hotel', 'hotels', 'فندق', 'فنادق', 'استراحة', 'شاليه'],
            'tourism'     => ['tourism', 'tourist', 'attraction', 'attractions', 'معلم', 'معالم', 'سياحي', 'سياحية', 'اماكن سياحية', 'أماكن سياحية', 'آثار', 'اثار'],
            'pharmacy'    => ['pharmacy', 'pharmacies', 'صيدلية', 'صيدليات', 'دواء', 'ادوية'],
            'school'      => ['school', 'schools', 'مدرسة', 'مدارس', 'تعليم', 'حضانة'],
            'supermarket' => ['supermarket', 'super market', 'grocery', 'market', 'سوبر ماركت', 'سوبرماركت', 'ماركت', 'بقالة'],
            'fuel'        => ['fuel', 'gas station', 'petrol station', 'محطة بنزين', 'محطات بنزين', 'بنزينة', 'وقود', 'بترول'],
            'club'        => ['club', 'clubs', 'sport club', 'نادي', 'نوادي', 'ملعب', 'رياضة'],
            'village'     => ['village', 'villages', 'قرية', 'قري', 'قرى', 'ناحية'],
            'gate'        => ['gate', 'gates', 'بوابة', 'بوابات', 'بوبة', 'بوبات'],
            'hospital'    => ['hospital', 'hospitals', 'clinic', 'مستشفى', 'مستشفيات', 'عيادة', 'عيادات', 'طوارئ'],
            'bank'        => ['bank', 'banks', 'atm', 'بنك', 'بنوك', 'صراف'],
            'mosque'      => ['mosque', 'mosques', 'مسجد', 'مساجد', 'جامع'],
            'park'        => ['park', 'garden', 'حديقة', 'حدايق', 'متنزه'],
            'parking'     => ['parking', 'car park', 'موقف', 'مواقف', 'جراج'],
        ];
    }

    /**
     * @return array<string, list<array{0:string,1:string}>>
     */
    private function getPoiCategoryFilters(): array
    {
        return [
            'restaurant' => [['amenity', 'restaurant'], ['amenity', 'fast_food'], ['amenity', 'food_court']],
            'cafe'        => [['amenity', 'cafe'], ['amenity', 'coffee_shop']],
            'hotel'       => [['tourism', 'hotel'], ['tourism', 'motel'], ['tourism', 'guest_house'], ['tourism', 'chalet']],
            'tourism'     => [['tourism', 'attraction'], ['tourism', 'museum'], ['tourism', 'viewpoint'], ['historic', 'monument'], ['historic', 'ruins']],
            'pharmacy'    => [['amenity', 'pharmacy'], ['shop', 'chemist']],
            'school'      => [['amenity', 'school'], ['amenity', 'college'], ['amenity', 'university'], ['amenity', 'kindergarten']],
            'supermarket' => [['shop', 'supermarket'], ['shop', 'convenience'], ['shop', 'grocery'], ['shop', 'general']],
            'fuel'        => [['amenity', 'fuel']],
            'club'        => [['leisure', 'sports_centre'], ['leisure', 'stadium'], ['leisure', 'fitness_centre'], ['leisure', 'pitch']],
            'village'     => [['place', 'village'], ['place', 'hamlet'], ['place', 'suburb'], ['place', 'town']],
            'gate'        => [['barrier', 'gate'], ['barrier', 'lift_gate']],
            'hospital'    => [['amenity', 'hospital'], ['amenity', 'clinic'], ['healthcare', 'hospital'], ['healthcare', 'clinic']],
            'bank'        => [['amenity', 'bank'], ['amenity', 'atm']],
            'mosque'      => [['amenity', 'place_of_worship']],
            'park'        => [['leisure', 'park'], ['leisure', 'garden']],
            'parking'     => [['amenity', 'parking']],
        ];
    }

    private function normalizeSearchText(string $value): string
    {
        $value = mb_strtolower(trim($value));
        $value = str_replace(['أ', 'إ', 'آ', 'ٱ'], 'ا', $value);
        $value = str_replace(['ى'], 'ي', $value);
        $value = preg_replace('/[^\p{L}\p{N}\s:_-]+/u', ' ', $value) ?? $value;
        $value = preg_replace('/\s+/u', ' ', $value) ?? $value;
        return trim($value);
    }

    private function extractNameFromSearchItem(array $item): string
    {
        $name = trim((string)($item['name'] ?? ''));
        if ($name !== '') {
            return $name;
        }

        $displayName = trim((string)($item['display_name'] ?? ''));
        if ($displayName === '') {
            return '';
        }

        $parts = explode(',', $displayName, 2);
        return trim((string)($parts[0] ?? ''));
    }

    /**
     * GET /api/reverse?lat=&lon=
     */
    public function reverse(array $query): void
    {
        $lat = $this->validateLat($query['lat'] ?? null);
        $lon = $this->validateLon($query['lon'] ?? null);

        $this->ensurePointIsInFayoum($lat, $lon);

        try {
            $result = $this->http->getJson(self::NOMINATIM_BASE . '/reverse', [
                'lat' => $lat,
                'lon' => $lon,
                'format' => 'jsonv2',
                'zoom' => 18,
                'addressdetails' => 1,
            ]);
        } catch (RuntimeException $e) {
            ApiResponse::error('Failed to fetch reverse geocoding data.', 502, [
                'upstream' => $e->getMessage(),
            ]);
        }

        $placeName = (string)($result['display_name'] ?? '');
        if ($placeName === '') {
            ApiResponse::error('No place found for these coordinates.', 404);
        }

        if (!$this->isFayoumSearchResult($result)) {
            ApiResponse::error(self::SERVICE_AREA_MESSAGE, 422, [
                'service_area' => 'Fayoum, Egypt',
            ]);
        }

        ApiResponse::success([
            'place_name' => $placeName,
            'latitude' => $lat,
            'longitude' => $lon,
        ]);
    }

    /**
     * GET /api/nearby?lat=&lon=&type=restaurant
     */
    public function nearby(array $query): void
    {
        $lat = $this->validateLat($query['lat'] ?? null);
        $lon = $this->validateLon($query['lon'] ?? null);
        $type = trim((string)($query['type'] ?? ''));
        $radius = $this->validateRadius($query['radius'] ?? 1500);

        $this->ensurePointIsInFayoum($lat, $lon);

        if ($type === '') {
            ApiResponse::error('Query parameter "type" is required.', 422);
        }

        if (!preg_match('/^[\p{L}\p{N}_:\-\s]{2,50}$/u', $type)) {
            ApiResponse::error('Query "type" format is invalid.', 422);
        }

        [$osmKey, $osmValue] = $this->parsePoiType($type);

        $overpassQuery = sprintf(
            '[out:json][timeout:20];(node["%s"="%s"](around:%d,%F,%F);way["%s"="%s"](around:%d,%F,%F);relation["%s"="%s"](around:%d,%F,%F););out center;',
            $osmKey,
            $osmValue,
            $radius,
            $lat,
            $lon,
            $osmKey,
            $osmValue,
            $radius,
            $lat,
            $lon,
            $osmKey,
            $osmValue,
            $radius,
            $lat,
            $lon
        );

        try {
            $result = $this->http->postFormJson(self::OVERPASS_BASE, [
                'data' => $overpassQuery,
            ]);
        } catch (RuntimeException $e) {
            ApiResponse::error('Failed to fetch nearby places.', 502, [
                'upstream' => $e->getMessage(),
            ]);
        }

        $elements = $result['elements'] ?? [];
        if (!is_array($elements)) {
            ApiResponse::error('Invalid response format from Overpass.', 502);
        }

        $places = [];
        foreach ($elements as $el) {
            if (!is_array($el)) {
                continue;
            }

            $name = (string)($el['tags']['name'] ?? 'Unnamed place');
            $placeLat = $el['lat'] ?? ($el['center']['lat'] ?? null);
            $placeLon = $el['lon'] ?? ($el['center']['lon'] ?? null);

            if (!is_numeric($placeLat) || !is_numeric($placeLon)) {
                continue;
            }

            if (!$this->isInFayoumBounds((float)$placeLat, (float)$placeLon)) {
                continue;
            }

            $places[] = [
                'id' => (string)($el['id'] ?? ''),
                'name' => $name,
                'latitude' => (float)$placeLat,
                'longitude' => (float)$placeLon,
                'category' => $osmKey,
                'type' => $osmValue,
                'osm_type' => (string)($el['type'] ?? ''),
            ];
        }

        ApiResponse::success([
            'center' => [
                'latitude' => $lat,
                'longitude' => $lon,
            ],
            'radius' => $radius,
            'type' => [
                'key' => $osmKey,
                'value' => $osmValue,
            ],
            'count' => count($places),
            'places' => $places,
        ]);
    }

    /**
     * Defaults to amenity when only a value is supplied (e.g. restaurant).
     * Accepts explicit key:value format too (e.g. shop:supermarket).
     *
     * @return array{0: string, 1: string}
     */
    private function parsePoiType(string $type): array
    {
        $detected = $this->detectPoiFilters($type);
        if (isset($detected[0])) {
            return $detected[0];
        }

        if (str_contains($type, ':')) {
            [$key, $value] = explode(':', $type, 2);
            $key = strtolower(trim($key));
            $value = strtolower(trim($value));
            if ($key !== '' && $value !== '') {
                return [$key, $value];
            }
        }

        return ['amenity', strtolower($type)];
    }

    private function ensurePointIsInFayoum(float $lat, float $lon): void
    {
        if (!$this->isInFayoumBounds($lat, $lon)) {
            ApiResponse::error(self::SERVICE_AREA_MESSAGE, 422, [
                'service_area' => 'Fayoum, Egypt',
            ]);
        }
    }

    private function isInFayoumBounds(float $lat, float $lon): bool
    {
        return $lat >= self::FAYOUM_MIN_LAT
            && $lat <= self::FAYOUM_MAX_LAT
            && $lon >= self::FAYOUM_MIN_LON
            && $lon <= self::FAYOUM_MAX_LON;
    }

    private function isFayoumSearchResult(array $item): bool
    {
        $lat = $item['lat'] ?? null;
        $lon = $item['lon'] ?? null;

        if (!is_numeric($lat) || !is_numeric($lon)) {
            return false;
        }

        if (!$this->isInFayoumBounds((float)$lat, (float)$lon)) {
            return false;
        }

        $address = $item['address'] ?? [];
        if (!is_array($address)) {
            $address = [];
        }

        $fields = [
            (string)($item['display_name'] ?? ''),
            (string)($address['state'] ?? ''),
            (string)($address['county'] ?? ''),
            (string)($address['city'] ?? ''),
            (string)($address['state_district'] ?? ''),
            (string)($address['municipality'] ?? ''),
        ];

        foreach ($fields as $field) {
            if ($this->containsOutsideGovernorateName($field)) {
                return false;
            }
        }

        foreach ($fields as $field) {
            if ($this->containsFayoumName($field)) {
                return true;
            }
        }

        // Some providers may omit governorate labels for valid coordinates.
        return true;
    }

    private function containsFayoumName(string $value): bool
    {
        $normalizedValue = mb_strtolower(trim($value));
        if ($normalizedValue === '') {
            return false;
        }

        foreach (['fayoum', 'fayyum', 'el fayoum', 'al fayyum', 'الفيوم'] as $label) {
            if (str_contains($normalizedValue, $label)) {
                return true;
            }
        }

        return false;
    }

    private function containsOutsideGovernorateName(string $value): bool
    {
        $normalizedValue = mb_strtolower(trim($value));
        if ($normalizedValue === '') {
            return false;
        }

        foreach ([
            'beni suef',
            'bani suef',
            'bani suwayf',
            'بني سويف',
            'giza',
            'el giza',
            'الجيزة',
            'minya',
            'el minya',
            'المنيا',
        ] as $label) {
            if (str_contains($normalizedValue, $label)) {
                return true;
            }
        }

        return false;
    }

    private function validateLat(mixed $value): float
    {
        if ($value === null || $value === '' || !is_numeric($value)) {
            ApiResponse::error('Valid numeric "lat" is required.', 422);
        }

        $lat = (float)$value;
        if ($lat < -90 || $lat > 90) {
            ApiResponse::error('"lat" must be between -90 and 90.', 422);
        }

        return $lat;
    }

    private function validateLon(mixed $value): float
    {
        if ($value === null || $value === '' || !is_numeric($value)) {
            ApiResponse::error('Valid numeric "lon" is required.', 422);
        }

        $lon = (float)$value;
        if ($lon < -180 || $lon > 180) {
            ApiResponse::error('"lon" must be between -180 and 180.', 422);
        }

        return $lon;
    }

    private function validateRadius(mixed $value): int
    {
        if (!is_numeric($value)) {
            return 1500;
        }

        $radius = (int)$value;
        if ($radius < 100 || $radius > 10000) {
            ApiResponse::error('"radius" must be between 100 and 10000 meters.', 422);
        }

        return $radius;
    }
}

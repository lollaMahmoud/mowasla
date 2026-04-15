<?php

declare(strict_types=1);

date_default_timezone_set('Africa/Cairo');

require_once __DIR__ . '/Response.php';
require_once __DIR__ . '/Database.php';

function app_config(): array
{
    $configFile = __DIR__ . '/config.php';
    if (file_exists($configFile)) {
        /** @var array<string, mixed> $config */
        $config = require $configFile;
        return $config;
    }

    return [
        'app' => [
            'base_url' => getenv('APP_BASE_URL') ?: 'http://127.0.0.1:8080/api',
            'environment' => getenv('APP_ENV') ?: 'production',
        ],
        'database' => [
            'host' => getenv('DB_HOST') ?: '127.0.0.1',
            'port' => (int) (getenv('DB_PORT') ?: 3306),
            'database' => getenv('DB_NAME') ?: 'mowasla',
            'username' => getenv('DB_USER') ?: 'root',
            'password' => getenv('DB_PASS') ?: '',
            'charset' => getenv('DB_CHARSET') ?: 'utf8mb4',
        ],
    ];
}

function database_config(): array
{
    $config = app_config();
    return $config['database'];
}

function bearer_token(): ?string
{
    $header = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (preg_match('/Bearer\s+(.+)/i', $header, $matches) !== 1) {
        return null;
    }

    return trim($matches[1]);
}

function auth_user(?string $role = null): array
{
    $token = bearer_token();
    if ($token === null || $token === '') {
        json_response(['success' => false, 'message' => 'Unauthorized.'], 401);
    }

    $pdo = Database::connection();
    $statement = $pdo->prepare('SELECT * FROM users WHERE token = :token LIMIT 1');
    $statement->execute([':token' => $token]);
    $user = $statement->fetch();

    if (!$user) {
        json_response(['success' => false, 'message' => 'Invalid token.'], 401);
    }

    if ($role !== null && $user['role'] !== $role) {
        json_response(['success' => false, 'message' => 'Forbidden.'], 403);
    }

    return $user;
}

function public_user(array $user): array
{
    return [
        'id' => (int) $user['id'],
        'role' => $user['role'],
        'name' => $user['name'],
        'phone' => $user['phone'],
        'email' => $user['email'],
        'city' => $user['city'],
        'wallet_balance' => (float) $user['wallet_balance'],
        'rating' => (float) $user['rating'],
        'vehicle_type' => $user['vehicle_type'],
        'plate_number' => $user['plate_number'],
        'vehicle_model' => $user['vehicle_model'],
        'vehicle_color' => $user['vehicle_color'],
        'women_only' => (bool) $user['women_only'],
    ];
}

function ride_payload(array $ride): array
{
    return [
        'id' => (int) $ride['id'],
        'rider_id' => (int) $ride['rider_id'],
        'driver_id' => $ride['driver_id'] !== null ? (int) $ride['driver_id'] : null,
        'pickup_name' => $ride['pickup_name'],
        'pickup_lat' => (float) $ride['pickup_lat'],
        'pickup_lng' => (float) $ride['pickup_lng'],
        'destination_name' => $ride['destination_name'],
        'destination_lat' => (float) $ride['destination_lat'],
        'destination_lng' => (float) $ride['destination_lng'],
        'inside_city' => (bool) $ride['inside_city'],
        'trip_type' => $ride['trip_type'],
        'vehicle_type' => $ride['vehicle_type'],
        'payment_method' => $ride['payment_method'],
        'trip_details' => $ride['trip_details'],
        'estimated_fare' => (float) $ride['estimated_fare'],
        'distance_km' => (float) $ride['distance_km'],
        'status' => $ride['status'],
        'requested_at' => $ride['requested_at'],
        'accepted_at' => $ride['accepted_at'],
        'completed_at' => $ride['completed_at'],
    ];
}

function estimate_fare(bool $insideCity, string $vehicleType, string $tripType, float $distanceKm): float
{
    $baseFare = $insideCity ? 24 : 45;
    $vehicleRate = $vehicleType === 'سكوتر' ? 3.0 : 4.5;
    $tripMultiplier = match ($tripType) {
        'ذهاب وعودة' => 1.8,
        'اكثر من جهه', 'اكثر من وجهة', 'أكثر من وجهة' => 1.55,
        default => 1.0,
    };

    return round(($baseFare + ($distanceKm * $vehicleRate)) * $tripMultiplier, 2);
}

function distance_between(float $lat1, float $lng1, float $lat2, float $lng2): float
{
    $earthRadiusKm = 6371;
    $latDelta = deg2rad($lat2 - $lat1);
    $lngDelta = deg2rad($lng2 - $lng1);
    $a = sin($latDelta / 2) ** 2 + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($lngDelta / 2) ** 2;
    $c = 2 * atan2(sqrt($a), sqrt(1 - $a));
    return round($earthRadiusKm * $c, 2);
}

function map_bounds_from_points(array $points): array
{
    $latitudes = array_column($points, 'lat');
    $longitudes = array_column($points, 'lng');

    return [
        'min_lat' => min($latitudes),
        'max_lat' => max($latitudes),
        'min_lng' => min($longitudes),
        'max_lng' => max($longitudes),
    ];
}

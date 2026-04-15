<?php

declare(strict_types=1);

require_once __DIR__ . '/src/ApiResponse.php';
require_once __DIR__ . '/src/HttpClient.php';
require_once __DIR__ . '/src/LocalPlaces.php';
require_once __DIR__ . '/src/MapController.php';

use MapBackend\ApiResponse;
use MapBackend\HttpClient;
use MapBackend\MapController;

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    ApiResponse::error('Method not allowed. Use GET.', 405);
}

$path = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?? '/';
$basePath = rtrim(dirname($_SERVER['SCRIPT_NAME'] ?? ''), '/');

if ($basePath !== '' && $basePath !== '/' && str_starts_with($path, $basePath)) {
    $path = substr($path, strlen($basePath));
}

$path = '/' . ltrim($path, '/');

$nominatimUserAgent = getenv('NOMINATIM_USER_AGENT') ?: 'MapBackEnd/1.0 (admin@gmail.com)';

$httpClient = new HttpClient($nominatimUserAgent);
$controller = new MapController($httpClient);

// Support both path-based (/api/search) and query-param-based (?route=search) routing
$route = $_GET['route'] ?? null;
if ($route !== null && ($path === '/' || $path === '/index.php')) {
    $path = '/api/' . ltrim($route, '/');
}

try {
    switch ($path) {
        case '/api/search':
            $controller->search($_GET);
            break;

        case '/api/reverse':
            $controller->reverse($_GET);
            break;

        case '/api/nearby':
            $controller->nearby($_GET);
            break;

        default:
            ApiResponse::error('Route not found.', 404);
    }
} catch (Throwable $e) {
    ApiResponse::error('Internal server error.', 500, [
        'details' => $e->getMessage(),
    ]);
}

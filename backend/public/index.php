<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/bootstrap.php';

$pdo = Database::connection();
$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
$path = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$path = preg_replace('#^/(public/index\.php|index\.php|public|api)#', '', $path);
$path = $path === '' ? '/' : $path;
$segments = array_values(array_filter(explode('/', trim($path, '/'))));
$body = read_json_body();

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, OPTIONS');

if ($method === 'OPTIONS') {
    exit;
}

if ($segments === []) {
    json_response(['success' => true, 'message' => 'Mowasla backend is running.']);
} 

if ($method === 'POST' && $segments === ['rider', 'login']) {
    require_fields($body, ['phone']);
    $phone = trim((string) $body['phone']);
    $statement = $pdo->prepare('SELECT * FROM users WHERE phone = :phone AND role = :role LIMIT 1');
    $statement->execute([':phone' => $phone, ':role' => 'rider']);
    $user = $statement->fetch();

    if (!$user) {
        $insert = $pdo->prepare(
            'INSERT INTO users (role, name, phone, email, city, wallet_balance, rating)
             VALUES (:role, :name, :phone, :email, :city, :wallet_balance, :rating)'
        );
        $insert->execute([
            ':role' => 'rider',
            ':name' => 'راكب ' . substr($phone, -4),
            ':phone' => $phone,
            ':email' => 'rider' . substr($phone, -4) . '@mowasla.local',
            ':city' => 'الفيوم',
            ':wallet_balance' => 100,
            ':rating' => 4.8,
        ]);
        $statement->execute([':phone' => $phone, ':role' => 'rider']);
        $user = $statement->fetch();
    }

    $token = bin2hex(random_bytes(24));
    $pdo->prepare('UPDATE users SET token = :token WHERE id = :id')->execute([
        ':token' => $token,
        ':id' => $user['id'],
    ]);
    $user['token'] = $token;

    json_response([
        'success' => true,
        'token' => $token,
        'user' => public_user($user),
    ]);
}

if ($method === 'POST' && $segments === ['driver', 'login']) {
    require_fields($body, ['phone']);
    $phone = trim((string) $body['phone']);
    $statement = $pdo->prepare('SELECT * FROM users WHERE phone = :phone AND role = :role LIMIT 1');
    $statement->execute([':phone' => $phone, ':role' => 'driver']);
    $user = $statement->fetch();

    if (!$user) {
        json_response(['success' => false, 'message' => 'Driver not found.'], 404);
    }

    $token = bin2hex(random_bytes(24));
    $pdo->prepare('UPDATE users SET token = :token WHERE id = :id')->execute([
        ':token' => $token,
        ':id' => $user['id'],
    ]);
    $user['token'] = $token;

    json_response([
        'success' => true,
        'token' => $token,
        'user' => public_user($user),
    ]);
}

if ($method === 'POST' && $segments === ['driver', 'verify']) {
    require_fields($body, ['phone', 'otp']);
    if (trim((string) $body['otp']) !== '1234') {
        json_response(['success' => false, 'message' => 'Invalid OTP code.'], 422);
    }

    $phone = trim((string) $body['phone']);
    $statement = $pdo->prepare('SELECT * FROM users WHERE phone = :phone AND role = :role LIMIT 1');
    $statement->execute([':phone' => $phone, ':role' => 'driver']);
    $user = $statement->fetch();

    if (!$user) {
        json_response(['success' => false, 'message' => 'Driver not found.'], 404);
    }

    $token = bin2hex(random_bytes(24));
    $pdo->prepare('UPDATE users SET token = :token WHERE id = :id')->execute([
        ':token' => $token,
        ':id' => $user['id'],
    ]);
    $user['token'] = $token;

    json_response([
        'success' => true,
        'token' => $token,
        'user' => public_user($user),
    ]);
}

if ($method === 'GET' && $segments === ['me']) {
    json_response(['success' => true, 'user' => public_user(auth_user())]);
}

if ($method === 'POST' && $segments === ['wallet', 'topup']) {
    $user = auth_user('rider');
    require_fields($body, ['amount']);
    $amount = (float) $body['amount'];
    if ($amount <= 0) {
        json_response(['success' => false, 'message' => 'Invalid amount.'], 422);
    }

    $pdo->prepare('UPDATE users SET wallet_balance = wallet_balance + :amount WHERE id = :id')->execute([
        ':amount' => $amount,
        ':id' => $user['id'],
    ]);

    $statement = $pdo->prepare('SELECT * FROM users WHERE id = :id');
    $statement->execute([':id' => $user['id']]);
    json_response(['success' => true, 'user' => public_user($statement->fetch())]);
}

if ($method === 'GET' && $segments === ['places', 'categories']) {
    $scope = $_GET['scope'] ?? 'inside';
    $statement = $pdo->prepare('SELECT DISTINCT category FROM places WHERE scope = :scope ORDER BY category');
    $statement->execute([':scope' => $scope]);
    $categories = array_map(static fn(array $row): array => ['name' => $row['category']], $statement->fetchAll());
    json_response(['success' => true, 'categories' => $categories]);
}

if ($method === 'GET' && $segments === ['places']) {
    $scope = $_GET['scope'] ?? 'inside';
    $category = trim((string) ($_GET['category'] ?? ''));
    $query = trim((string) ($_GET['query'] ?? ''));
    $sql = 'SELECT * FROM places WHERE scope = :scope';
    $params = [':scope' => $scope];

    if ($category !== '') {
        $sql .= ' AND category = :category';
        $params[':category'] = $category;
    }
    if ($query !== '') {
        $sql .= ' AND (name LIKE :query OR category LIKE :query)';
        $params[':query'] = '%' . $query . '%';
    }

    $sql .= ' ORDER BY category, name';
    $statement = $pdo->prepare($sql);
    $statement->execute($params);
    $places = array_map(static function (array $place): array {
        return [
            'id' => (int) $place['id'],
            'category' => $place['category'],
            'name' => $place['name'],
            'scope' => $place['scope'],
            'latitude' => (float) $place['latitude'],
            'longitude' => (float) $place['longitude'],
        ];
    }, $statement->fetchAll());
    json_response(['success' => true, 'places' => $places]);
}

if ($method === 'POST' && $segments === ['rides']) {
    $user = auth_user('rider');
    require_fields($body, [
        'pickup_name', 'pickup_lat', 'pickup_lng', 'destination_name', 'destination_lat',
        'destination_lng', 'trip_type', 'vehicle_type', 'payment_method'
    ]);

    $insideCity = (bool) ($body['inside_city'] ?? true);
    $distanceKm = distance_between(
        (float) $body['pickup_lat'],
        (float) $body['pickup_lng'],
        (float) $body['destination_lat'],
        (float) $body['destination_lng']
    );
    $estimatedFare = estimate_fare(
        $insideCity,
        (string) $body['vehicle_type'],
        (string) $body['trip_type'],
        $distanceKm
    );

    $insert = $pdo->prepare(
        'INSERT INTO rides (
            rider_id, pickup_name, pickup_lat, pickup_lng, destination_name, destination_lat, destination_lng,
            inside_city, trip_type, vehicle_type, payment_method, trip_details, estimated_fare, distance_km, status
        ) VALUES (
            :rider_id, :pickup_name, :pickup_lat, :pickup_lng, :destination_name, :destination_lat, :destination_lng,
            :inside_city, :trip_type, :vehicle_type, :payment_method, :trip_details, :estimated_fare, :distance_km, :status
        )'
    );
    $insert->execute([
        ':rider_id' => $user['id'],
        ':pickup_name' => trim((string) $body['pickup_name']),
        ':pickup_lat' => (float) $body['pickup_lat'],
        ':pickup_lng' => (float) $body['pickup_lng'],
        ':destination_name' => trim((string) $body['destination_name']),
        ':destination_lat' => (float) $body['destination_lat'],
        ':destination_lng' => (float) $body['destination_lng'],
        ':inside_city' => $insideCity ? 1 : 0,
        ':trip_type' => (string) $body['trip_type'],
        ':vehicle_type' => (string) $body['vehicle_type'],
        ':payment_method' => (string) $body['payment_method'],
        ':trip_details' => trim((string) ($body['trip_details'] ?? '')),
        ':estimated_fare' => $estimatedFare,
        ':distance_km' => $distanceKm,
        ':status' => 'pending',
    ]);

    $rideId = (int) $pdo->lastInsertId();
    $statement = $pdo->prepare('SELECT * FROM rides WHERE id = :id');
    $statement->execute([':id' => $rideId]);
    $ride = $statement->fetch();

    $driverStatement = $pdo->query('SELECT * FROM users WHERE role = "driver" ORDER BY rating DESC LIMIT 3');
    $drivers = array_map(static function (array $driver) use ($ride): array {
        return [
            'id' => (int) $driver['id'],
            'name' => $driver['name'],
            'rating' => (float) $driver['rating'],
            'vehicle_type' => $driver['vehicle_type'],
            'vehicle_model' => $driver['vehicle_model'],
            'plate_number' => $driver['plate_number'],
            'eta_minutes' => max(2, (int) round(((int) $driver['id'] + (float) $ride['distance_km']) % 8) + 1),
            'distance_km' => max(1.2, round((float) $ride['distance_km'] / 2.2, 1)),
            'fare' => (float) $ride['estimated_fare'],
        ];
    }, $driverStatement->fetchAll());

    json_response(['success' => true, 'ride' => ride_payload($ride), 'driver_offers' => $drivers], 201);
}

if ($method === 'GET' && count($segments) === 3 && $segments[0] === 'rides' && $segments[2] === 'offers') {
    auth_user('rider');
    $rideId = (int) $segments[1];
    $statement = $pdo->prepare('SELECT * FROM rides WHERE id = :id');
    $statement->execute([':id' => $rideId]);
    $ride = $statement->fetch();
    if (!$ride) {
        json_response(['success' => false, 'message' => 'Ride not found.'], 404);
    }

    $driverStatement = $pdo->query('SELECT * FROM users WHERE role = "driver" ORDER BY rating DESC LIMIT 3');
    $drivers = array_map(static function (array $driver) use ($ride): array {
        return [
            'id' => (int) $driver['id'],
            'name' => $driver['name'],
            'rating' => (float) $driver['rating'],
            'vehicle_type' => $driver['vehicle_type'],
            'vehicle_model' => $driver['vehicle_model'],
            'plate_number' => $driver['plate_number'],
            'eta_minutes' => max(2, (int) round(((int) $driver['id'] + (float) $ride['distance_km']) % 8) + 1),
            'distance_km' => max(1.2, round((float) $ride['distance_km'] / 2.2, 1)),
            'fare' => (float) $ride['estimated_fare'],
        ];
    }, $driverStatement->fetchAll());
    json_response(['success' => true, 'driver_offers' => $drivers]);
}

if ($method === 'POST' && count($segments) === 3 && $segments[0] === 'rides' && $segments[2] === 'assign-driver') {
    auth_user('rider');
    require_fields($body, ['driver_id']);
    $pdo->prepare(
        'UPDATE rides SET driver_id = :driver_id, status = :status, accepted_at = CURRENT_TIMESTAMP WHERE id = :id'
    )->execute([
        ':driver_id' => (int) $body['driver_id'],
        ':status' => 'driver_assigned',
        ':id' => (int) $segments[1],
    ]);

    $statement = $pdo->prepare('SELECT * FROM rides WHERE id = :id');
    $statement->execute([':id' => (int) $segments[1]]);
    json_response(['success' => true, 'ride' => ride_payload($statement->fetch())]);
}

if ($method === 'GET' && $segments === ['rides', 'available']) {
    $driver = auth_user('driver');
    $womenOnly = ($_GET['women_only'] ?? '0') === '1';
    $sql = 'SELECT rides.*, users.name AS rider_name, users.rating AS rider_rating FROM rides INNER JOIN users ON users.id = rides.rider_id WHERE rides.status = "pending"';
    if ($womenOnly) {
        $sql .= ' AND rides.vehicle_type = "ملاكي"';
    }
    $sql .= ' ORDER BY rides.requested_at DESC';
    $statement = $pdo->query($sql);
    $rides = array_map(static function (array $ride): array {
        return [
            'ride' => ride_payload($ride),
            'rider_name' => $ride['rider_name'],
            'rider_rating' => (float) $ride['rider_rating'],
            'payment_method_label' => $ride['payment_method'],
            'distance_label' => $ride['distance_km'] . ' كم',
            'trip_type_label' => $ride['trip_type'],
        ];
    }, $statement->fetchAll());
    json_response(['success' => true, 'driver' => public_user($driver), 'rides' => $rides]);
}

if ($method === 'POST' && count($segments) === 3 && $segments[0] === 'rides' && $segments[2] === 'accept') {
    $driver = auth_user('driver');
    $pdo->prepare(
        'UPDATE rides SET driver_id = COALESCE(driver_id, :driver_id), status = :status, accepted_at = CURRENT_TIMESTAMP WHERE id = :id AND status IN ("pending", "driver_assigned")'
    )->execute([
        ':driver_id' => $driver['id'],
        ':status' => 'accepted',
        ':id' => (int) $segments[1],
    ]);
    $statement = $pdo->prepare('SELECT * FROM rides WHERE id = :id');
    $statement->execute([':id' => (int) $segments[1]]);
    $ride = $statement->fetch();
    if (!$ride) {
        json_response(['success' => false, 'message' => 'Ride not found.'], 404);
    }
    json_response(['success' => true, 'ride' => ride_payload($ride)]);
}

if (($method === 'POST' || $method === 'PATCH') && count($segments) === 3 && $segments[0] === 'rides' && $segments[2] === 'status') {
    auth_user();
    require_fields($body, ['status']);
    $status = trim((string) $body['status']);
    $allowed = ['pending', 'driver_assigned', 'accepted', 'arrived', 'on_trip', 'completed', 'cancelled'];
    if (!in_array($status, $allowed, true)) {
        json_response(['success' => false, 'message' => 'Invalid status.'], 422);
    }

    $pdo->prepare('UPDATE rides SET status = :status, completed_at = COALESCE(:completed_at, completed_at) WHERE id = :id')->execute([
        ':status' => $status,
        ':completed_at' => $status === 'completed' ? date('Y-m-d H:i:s') : null,
        ':id' => (int) $segments[1],
    ]);
    $statement = $pdo->prepare('SELECT * FROM rides WHERE id = :id');
    $statement->execute([':id' => (int) $segments[1]]);
    json_response(['success' => true, 'ride' => ride_payload($statement->fetch())]);
}

if ($method === 'GET' && $segments === ['rides', 'history']) {
    $user = auth_user();
    $column = $user['role'] === 'driver' ? 'driver_id' : 'rider_id';
    $statement = $pdo->prepare("SELECT * FROM rides WHERE {$column} = :id ORDER BY requested_at DESC");
    $statement->execute([':id' => $user['id']]);
    json_response(['success' => true, 'rides' => array_map('ride_payload', $statement->fetchAll())]);
}

if ($method === 'GET' && $segments === ['deliveries']) {
    auth_user('driver');
    $status = trim((string) ($_GET['status'] ?? ''));
    $query = trim((string) ($_GET['query'] ?? ''));
    $sql = 'SELECT * FROM deliveries WHERE 1 = 1';
    $params = [];

    if ($status !== '') {
        $sql .= ' AND status = :status';
        $params[':status'] = $status;
    }
    if ($query !== '') {
        $sql .= ' AND (title LIKE :query OR pickup_name LIKE :query OR dropoff_name LIKE :query)';
        $params[':query'] = '%' . $query . '%';
    }

    $statement = $pdo->prepare($sql . ' ORDER BY id DESC');
    $statement->execute($params);
    $deliveries = array_map(static function (array $delivery): array {
        return [
            'id' => (int) $delivery['id'],
            'title' => $delivery['title'],
            'status' => $delivery['status'],
            'price' => (float) $delivery['price'],
            'pickup_name' => $delivery['pickup_name'],
            'pickup_lat' => (float) $delivery['pickup_lat'],
            'pickup_lng' => (float) $delivery['pickup_lng'],
            'dropoff_name' => $delivery['dropoff_name'],
            'dropoff_lat' => (float) $delivery['dropoff_lat'],
            'dropoff_lng' => (float) $delivery['dropoff_lng'],
            'weight_text' => $delivery['weight_text'],
            'distance_text' => $delivery['distance_text'],
            'icon_name' => $delivery['icon_name'],
        ];
    }, $statement->fetchAll());
    json_response(['success' => true, 'deliveries' => $deliveries]);
}

if ($method === 'GET' && $segments === ['notifications']) {
    $user = auth_user();
    $statement = $pdo->prepare('SELECT * FROM notifications WHERE role = :role ORDER BY created_at DESC');
    $statement->execute([':role' => $user['role']]);
    json_response(['success' => true, 'notifications' => $statement->fetchAll()]);
}

if ($method === 'GET' && count($segments) === 3 && $segments[0] === 'maps' && $segments[1] === 'ride') {
    auth_user();
    $statement = $pdo->prepare('SELECT * FROM rides WHERE id = :id');
    $statement->execute([':id' => (int) $segments[2]]);
    $ride = $statement->fetch();
    if (!$ride) {
        json_response(['success' => false, 'message' => 'Ride not found.'], 404);
    }

    $points = [
        ['type' => 'pickup', 'lat' => (float) $ride['pickup_lat'], 'lng' => (float) $ride['pickup_lng']],
        ['type' => 'destination', 'lat' => (float) $ride['destination_lat'], 'lng' => (float) $ride['destination_lng']],
    ];
    if ($ride['driver_id'] !== null) {
        $points[] = ['type' => 'driver', 'lat' => (float) $ride['pickup_lat'] + 0.006, 'lng' => (float) $ride['pickup_lng'] - 0.004];
    }

    json_response(['success' => true, 'bounds' => map_bounds_from_points($points), 'points' => $points]);
}

json_response(['success' => false, 'message' => 'Route not found.'], 404);

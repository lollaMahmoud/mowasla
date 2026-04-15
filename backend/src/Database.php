<?php

declare(strict_types=1);

final class Database
{
    private static ?PDO $connection = null;

    public static function connection(): PDO
    {
        if (self::$connection instanceof PDO) {
            return self::$connection;
        }

        $config = database_config();
        $dsn = sprintf(
            'mysql:host=%s;port=%d;dbname=%s;charset=%s',
            $config['host'],
            $config['port'],
            $config['database'],
            $config['charset']
        );

        self::$connection = new PDO(
            $dsn,
            $config['username'],
            $config['password'],
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]
        );

        self::migrate(self::$connection);
        self::seed(self::$connection);

        return self::$connection;
    }

    private static function migrate(PDO $pdo): void
    {
        $sql = <<<SQL
CREATE TABLE IF NOT EXISTS users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role VARCHAR(20) NOT NULL,
    name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(150) DEFAULT NULL,
    city VARCHAR(100) NOT NULL DEFAULT 'الفيوم',
    wallet_balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    rating DECIMAL(3,2) NOT NULL DEFAULT 4.80,
    vehicle_type VARCHAR(50) DEFAULT NULL,
    plate_number VARCHAR(50) DEFAULT NULL,
    vehicle_model VARCHAR(100) DEFAULT NULL,
    vehicle_color VARCHAR(50) DEFAULT NULL,
    women_only TINYINT(1) NOT NULL DEFAULT 0,
    token VARCHAR(128) DEFAULT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_users_role (role),
    INDEX idx_users_token (token)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS places (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category VARCHAR(100) NOT NULL,
    name VARCHAR(150) NOT NULL,
    scope VARCHAR(20) NOT NULL,
    latitude DECIMAL(10,6) NOT NULL,
    longitude DECIMAL(10,6) NOT NULL,
    INDEX idx_places_scope (scope),
    INDEX idx_places_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS rides (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    rider_id INT UNSIGNED NOT NULL,
    driver_id INT UNSIGNED DEFAULT NULL,
    pickup_name VARCHAR(255) NOT NULL,
    pickup_lat DECIMAL(10,6) NOT NULL,
    pickup_lng DECIMAL(10,6) NOT NULL,
    destination_name VARCHAR(255) NOT NULL,
    destination_lat DECIMAL(10,6) NOT NULL,
    destination_lng DECIMAL(10,6) NOT NULL,
    inside_city TINYINT(1) NOT NULL,
    trip_type VARCHAR(50) NOT NULL,
    vehicle_type VARCHAR(50) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    trip_details TEXT NOT NULL,
    estimated_fare DECIMAL(12,2) NOT NULL,
    distance_km DECIMAL(10,2) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'pending',
    requested_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    accepted_at DATETIME DEFAULT NULL,
    completed_at DATETIME DEFAULT NULL,
    CONSTRAINT fk_rides_rider FOREIGN KEY (rider_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_rides_driver FOREIGN KEY (driver_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_rides_status (status),
    INDEX idx_rides_rider (rider_id),
    INDEX idx_rides_driver (driver_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS deliveries (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    status VARCHAR(30) NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    pickup_name VARCHAR(255) NOT NULL,
    pickup_lat DECIMAL(10,6) NOT NULL,
    pickup_lng DECIMAL(10,6) NOT NULL,
    dropoff_name VARCHAR(255) NOT NULL,
    dropoff_lat DECIMAL(10,6) NOT NULL,
    dropoff_lng DECIMAL(10,6) NOT NULL,
    weight_text VARCHAR(100) NOT NULL,
    distance_text VARCHAR(100) NOT NULL,
    icon_name VARCHAR(50) NOT NULL,
    INDEX idx_deliveries_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS notifications (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role VARCHAR(20) NOT NULL,
    title VARCHAR(150) NOT NULL,
    body TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_notifications_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
SQL;

        $pdo->exec($sql);
    }

    private static function seed(PDO $pdo): void
    {
        if (self::tableHasRows($pdo, 'users')) {
            return;
        }

        $users = [
            ['driver', 'أحمد محمد', '01012345678', 'ahmed.driver@mowasla.com', 'القاهرة', 320.0, 4.9, 'ملاكي', 'أ ب ج 4321', 'تويوتا كورولا 2023', 'أبيض', 0],
            ['driver', 'سارة علي', '01055554444', 'sara.driver@mowasla.com', 'القاهرة', 410.0, 4.8, 'ملاكي', 'ر س ن 6543', 'نيسان صني 2022', 'فضي', 1],
            ['driver', 'محمد ربيع', '01077773333', 'mohamed.driver@mowasla.com', 'الفيوم', 275.0, 4.7, 'سكوتر', 'ف ي ل 3184', 'سكوتر SYM', 'أسود', 0],
            ['rider', 'مستخدم مواصلة', '01000000000', 'rider@mowasla.com', 'الفيوم', 150.0, 4.8, null, null, null, null, 0],
        ];

        $statement = $pdo->prepare(
            'INSERT INTO users (role, name, phone, email, city, wallet_balance, rating, vehicle_type, plate_number, vehicle_model, vehicle_color, women_only)
             VALUES (:role, :name, :phone, :email, :city, :wallet_balance, :rating, :vehicle_type, :plate_number, :vehicle_model, :vehicle_color, :women_only)'
        );

        foreach ($users as $user) {
            $statement->execute([
                ':role' => $user[0],
                ':name' => $user[1],
                ':phone' => $user[2],
                ':email' => $user[3],
                ':city' => $user[4],
                ':wallet_balance' => $user[5],
                ':rating' => $user[6],
                ':vehicle_type' => $user[7],
                ':plate_number' => $user[8],
                ':vehicle_model' => $user[9],
                ':vehicle_color' => $user[10],
                ':women_only' => $user[11],
            ]);
        }

        $places = [
            ['مقهي', 'قهوة الحرية', 'inside', 29.3081, 30.8428],
            ['مقهي', 'كافيه العميد', 'inside', 29.3092, 30.8451],
            ['مطعم', 'مطعم أبو شقرة', 'inside', 29.3114, 30.8419],
            ['مطعم', 'مطعم البرنس', 'inside', 29.3124, 30.8477],
            ['مدرسة', 'مدرسة الفيوم الثانوية للبنات', 'inside', 29.3150, 30.8437],
            ['صيدلية', 'صيدلية الرحمة', 'inside', 29.3070, 30.8491],
            ['بنك', 'البنك الأهلي المصري', 'inside', 29.3060, 30.8464],
            ['محطة', 'موقف الفيوم العمومي', 'inside', 29.3160, 30.8385],
            ['ماركت', 'مترو ماركت', 'inside', 29.3049, 30.8506],
            ['بوابة', 'بوابة الفيوم', 'outside', 29.2511, 30.7222],
            ['بوابة', 'مدخل سنورس', 'outside', 29.4045, 30.7071],
            ['مدينة', 'بحيرة قارون', 'outside', 29.5332, 30.6152],
            ['مدينة', 'وادي الريان', 'outside', 29.2665, 30.4484],
            ['مدينة', 'أبشواي', 'outside', 29.3587, 30.6811],
            ['مدينة', 'إطسا', 'outside', 29.2373, 30.7892],
        ];

        $placeStatement = $pdo->prepare(
            'INSERT INTO places (category, name, scope, latitude, longitude)
             VALUES (:category, :name, :scope, :latitude, :longitude)'
        );

        foreach ($places as $place) {
            $placeStatement->execute([
                ':category' => $place[0],
                ':name' => $place[1],
                ':scope' => $place[2],
                ':latitude' => $place[3],
                ':longitude' => $place[4],
            ]);
        }

        $deliveries = [
            ['توصيل طرد - أدوات منزلية', 'available', 75, 'حي الياسمين، طريق الملك عبدالعزيز', 29.3201, 30.8604, 'حي الملقا، شارع الأمير محمد بن سعد', 29.3290, 30.8710, 'الوزن 12 كجم', 'المسافة 8.5 كم', 'inventory'],
            ['شحنة ملابس - متجر إلكتروني', 'in_progress', 45, 'حي الصحافة، الرياض', 29.3120, 30.8401, 'حي الورود، الرياض', 29.3055, 30.8342, 'الوزن 3 كجم', 'عمولة عامل', 'shopping'],
            ['توصيل قطع غيار - صندوق متوسط', 'completed', 120, 'مخزن السنتر', 29.2975, 30.8521, 'الورشة الصناعية', 29.2864, 30.8618, 'الوزن 25 كجم', 'المسافة 5.2 كم', 'map'],
        ];

        $deliveryStatement = $pdo->prepare(
            'INSERT INTO deliveries (title, status, price, pickup_name, pickup_lat, pickup_lng, dropoff_name, dropoff_lat, dropoff_lng, weight_text, distance_text, icon_name)
             VALUES (:title, :status, :price, :pickup_name, :pickup_lat, :pickup_lng, :dropoff_name, :dropoff_lat, :dropoff_lng, :weight_text, :distance_text, :icon_name)'
        );

        foreach ($deliveries as $delivery) {
            $deliveryStatement->execute([
                ':title' => $delivery[0],
                ':status' => $delivery[1],
                ':price' => $delivery[2],
                ':pickup_name' => $delivery[3],
                ':pickup_lat' => $delivery[4],
                ':pickup_lng' => $delivery[5],
                ':dropoff_name' => $delivery[6],
                ':dropoff_lat' => $delivery[7],
                ':dropoff_lng' => $delivery[8],
                ':weight_text' => $delivery[9],
                ':distance_text' => $delivery[10],
                ':icon_name' => $delivery[11],
            ]);
        }

        $notifications = [
            ['rider', 'عرض اليوم', 'خصم 15% على أول رحلة داخل المدينة.'],
            ['driver', 'رحلات قريبة', 'هناك طلبات جديدة متاحة بالقرب منك.'],
            ['driver', 'تنبيه المحفظة', 'تم إضافة أرباح رحلة جديدة إلى حسابك.'],
        ];

        $notificationStatement = $pdo->prepare(
            'INSERT INTO notifications (role, title, body) VALUES (:role, :title, :body)'
        );

        foreach ($notifications as $notification) {
            $notificationStatement->execute([
                ':role' => $notification[0],
                ':title' => $notification[1],
                ':body' => $notification[2],
            ]);
        }
    }

    private static function tableHasRows(PDO $pdo, string $table): bool
    {
        $statement = $pdo->query("SELECT COUNT(*) AS count_rows FROM {$table}");
        $count = (int) $statement->fetchColumn();
        return $count > 0;
    }
}

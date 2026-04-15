<?php

declare(strict_types=1);

namespace MapBackend;

final class ApiResponse
{
    /**
     * Send a successful JSON response and stop execution.
     */
    public static function success(array $data, int $statusCode = 200): void
    {
        http_response_code($statusCode);
        echo json_encode([
            'success' => true,
            'data' => $data,
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

    /**
     * Send an error JSON response and stop execution.
     */
    public static function error(string $message, int $statusCode = 400, array $details = []): void
    {
        http_response_code($statusCode);
        echo json_encode([
            'success' => false,
            'error' => [
                'message' => $message,
                'details' => $details,
            ],
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }
}

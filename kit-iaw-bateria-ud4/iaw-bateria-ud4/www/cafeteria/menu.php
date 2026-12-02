<?php
declare(strict_types=1);
$platos = require __DIR__ . '/inc/platos.php';
header('Content-Type: application/json; charset=utf-8');
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    header('Allow: GET');
    echo json_encode(['error' => 'Solo se puede consultar (GET)'], JSON_UNESCAPED_UNICODE);
    exit;
}
if (($_GET['veg'] ?? '') === '1') {
    $platos = array_values(array_filter($platos, fn($p) => $p['vegetariano']));
}
echo json_encode(['platos' => $platos], JSON_UNESCAPED_UNICODE);

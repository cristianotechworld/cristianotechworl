<?php
header('Content-Type: application/json; charset=utf-8');
/* Ajuste conforme ambiente */
define('DB_HOST','127.0.0.1');
define('DB_NAME','erp_simple');
define('DB_USER','root');
define('DB_PASS',''); // sua senha

try {
    $pdo = new PDO("mysql:host=".DB_HOST.";dbname=".DB_NAME.";charset=utf8mb4", DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success'=>false,'error'=>'DB connection failed','msg'=>$e->getMessage()]);
    exit;
}

$method = $_SERVER['REQUEST_METHOD'];
$body = json_decode(file_get_contents('php://input'), true) ?: $_POST;
$action = $body['action'] ?? ($_GET['action'] ?? null);

function out($data){ echo json_encode($data); exit; }

if ($method === 'GET' && $action === 'list') {
    $stmt = $pdo->query("SELECT * FROM products ORDER BY id DESC");
    out(['success'=>true,'data'=>$stmt->fetchAll(PDO::FETCH_ASSOC)]);
}

/* Create */
if ($method === 'POST' && $action === 'create') {
    $name = trim($body['name'] ?? '');
    $sku = trim($body['sku'] ?? '');
    $price = floatval($body['price'] ?? 0);
    $quantity = intval($body['quantity'] ?? 0);

    if ($name === '') out(['success'=>false,'error'=>'Nome obrigatório']);

    $stmt = $pdo->prepare("INSERT INTO products (name, sku, price, quantity) VALUES (?, ?, ?, ?)");
    $stmt->execute([$name, $sku, $price, $quantity]);
    out(['success'=>true,'id'=>$pdo->lastInsertId()]);
}

/* Update */
if ($method === 'POST' && $action === 'update') {
    $id = intval($body['id'] ?? 0);
    $name = trim($body['name'] ?? '');
    $sku = trim($body['sku'] ?? '');
    $price = floatval($body['price'] ?? 0);
    $quantity = intval($body['quantity'] ?? 0);

    if ($id <= 0) out(['success'=>false,'error'=>'ID inválido']);
    if ($name === '') out(['success'=>false,'error'=>'Nome obrigatório']);

    $stmt = $pdo->prepare("UPDATE products SET name = ?, sku = ?, price = ?, quantity = ? WHERE id = ?");
    $stmt->execute([$name, $sku, $price, $quantity, $id]);
    out(['success'=>true]);
}

/* Delete */
if ($method === 'POST' && $action === 'delete') {
    $id = intval($body['id'] ?? 0);
    if ($id <= 0) out(['success'=>false,'error'=>'ID inválido']);

    $stmt = $pdo->prepare("DELETE FROM products WHERE id = ?");
    $stmt->execute([$id]);
    out(['success'=>true]);
}

out(['success'=>false,'error'=>'Ação inválida. Use action=list/create/update/delete.']);

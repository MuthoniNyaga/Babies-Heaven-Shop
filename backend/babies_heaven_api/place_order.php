<?php
// Checkout: body = { user_id, items: [{product_id, quantity}] }
require 'config.php';
$d = body();
$userId = (int)($d['user_id'] ?? 0);
$items = $d['items'] ?? [];
if ($userId <= 0 || !is_array($items) || count($items) === 0) { respond(false, "Cart is empty"); }

try {
    $pdo->beginTransaction();
    $total = 0;
    $lines = [];
    $get = $pdo->prepare("SELECT id,name,price FROM products WHERE id = ?");
    foreach ($items as $it) {
        $get->execute([(int)$it['product_id']]);
        $p = $get->fetch();
        $q = max(1, (int)$it['quantity']);
        if (!$p) { continue; }
        $total += $p['price'] * $q;
        $lines[] = [$p['id'], $p['name'], $p['price'], $q];
    }
    if (count($lines) === 0) { $pdo->rollBack(); respond(false, "Products no longer available"); }

    $o = $pdo->prepare("INSERT INTO orders (user_id,total,status) VALUES (?,?, 'pending')");
    $o->execute([$userId, $total]);
    $orderId = (int)$pdo->lastInsertId();
    $li = $pdo->prepare("INSERT INTO order_items (order_id,product_id,product_name,price,quantity) VALUES (?,?,?,?,?)");
    foreach ($lines as $l) { $li->execute([$orderId, $l[0], $l[1], $l[2], $l[3]]); }
    $pdo->commit();
    respond(true, "Order placed", ["order_id" => $orderId]);
} catch (Exception $e) {
    if ($pdo->inTransaction()) { $pdo->rollBack(); }
    respond(false, "Could not place order");
}

<?php
// ?user_id=ID            -> that customer's orders
// ?user_id=ID&admin=1    -> all orders (admin only)
require 'config.php';
$userId = (int)($_GET['user_id'] ?? 0);
$isAdmin = ($_GET['admin'] ?? '') === '1';

if ($isAdmin) {
    require_admin($pdo, $userId);
    $orders = $pdo->query("SELECT o.*, u.username FROM orders o JOIN users u ON u.id=o.user_id ORDER BY o.id DESC")->fetchAll();
} else {
    $s = $pdo->prepare("SELECT o.*, u.username FROM orders o JOIN users u ON u.id=o.user_id WHERE o.user_id = ? ORDER BY o.id DESC");
    $s->execute([$userId]);
    $orders = $s->fetchAll();
}

$it = $pdo->prepare("SELECT product_name, price, quantity FROM order_items WHERE order_id = ?");
foreach ($orders as &$o) {
    $o['id'] = (int)$o['id'];
    $o['total'] = (float)$o['total'];
    $it->execute([$o['id']]);
    $o['items'] = $it->fetchAll();
}
respond(true, "ok", ["orders" => $orders]);

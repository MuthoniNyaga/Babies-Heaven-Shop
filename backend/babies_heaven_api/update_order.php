<?php
// body = { user_id, order_id, status }
// admin: pending -> shipped, return_requested -> returned
// customer: shipped -> return_requested (own orders only)
require 'config.php';
$d = body();
$userId = (int)($d['user_id'] ?? 0);
$orderId = (int)($d['order_id'] ?? 0);
$status = $d['status'] ?? '';

$u = $pdo->prepare("SELECT role FROM users WHERE id = ?");
$u->execute([$userId]);
$user = $u->fetch();
if (!$user) { respond(false, "Unknown user"); }

$o = $pdo->prepare("SELECT * FROM orders WHERE id = ?");
$o->execute([$orderId]);
$order = $o->fetch();
if (!$order) { respond(false, "Order not found"); }

if ($user['role'] === 'admin') {
    $ok = ($status === 'shipped' && $order['status'] === 'pending')
       || ($status === 'returned' && $order['status'] === 'return_requested');
} else {
    $ok = ($status === 'return_requested' && $order['status'] === 'shipped'
           && (int)$order['user_id'] === $userId);
}
if (!$ok) { respond(false, "Not allowed"); }

$pdo->prepare("UPDATE orders SET status = ? WHERE id = ?")->execute([$status, $orderId]);
respond(true, "Order updated");

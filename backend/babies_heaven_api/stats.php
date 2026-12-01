<?php
// ?admin_id=ID -> dashboard numbers
require 'config.php';
$adminId = (int)($_GET['admin_id'] ?? 0);
require_admin($pdo, $adminId);

$revenue = $pdo->query("SELECT COALESCE(SUM(total),0) AS r FROM orders WHERE status IN ('shipped','return_requested')")->fetch()['r'];
$products = $pdo->query("SELECT COUNT(*) AS c FROM products")->fetch()['c'];
$pending = $pdo->query("SELECT COUNT(*) AS c FROM orders WHERE status='pending'")->fetch()['c'];
$orders = $pdo->query("SELECT COUNT(*) AS c FROM orders")->fetch()['c'];
$users = $pdo->query("SELECT COUNT(*) AS c FROM users WHERE role='user'")->fetch()['c'];

respond(true, "ok", ["stats" => [
    "revenue" => (float)$revenue,
    "products" => (int)$products,
    "pending_orders" => (int)$pending,
    "total_orders" => (int)$orders,
    "users" => (int)$users,
]]);

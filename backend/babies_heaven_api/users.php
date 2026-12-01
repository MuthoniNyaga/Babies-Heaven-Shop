<?php
// ?admin_id=ID -> list of registered users (admin only)
require 'config.php';
require_admin($pdo, (int)($_GET['admin_id'] ?? 0));
$rows = $pdo->query("SELECT id, username, email, role, created_at FROM users ORDER BY id DESC")->fetchAll();
respond(true, "ok", ["users" => $rows]);

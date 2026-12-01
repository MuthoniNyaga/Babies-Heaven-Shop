<?php
require 'config.php';
$d = body();
$username = trim($d['username'] ?? '');
$password = $d['password'] ?? '';

$s = $pdo->prepare("SELECT * FROM users WHERE username = ?");
$s->execute([$username]);
$u = $s->fetch();
if (!$u || !password_verify($password, $u['password'])) {
    respond(false, "Wrong username or password");
}
respond(true, "Login successful", ["user" => [
    "id" => (int)$u['id'], "username" => $u['username'],
    "email" => $u['email'], "role" => $u['role']
]]);

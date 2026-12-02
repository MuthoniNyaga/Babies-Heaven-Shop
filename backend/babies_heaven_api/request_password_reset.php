<?php
require 'config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    respond(false, "Method not allowed");
}

$d = body();
$email = trim($d['email'] ?? '');
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    respond(false, "Enter a valid email address");
}

$resetUrl = getenv('PASSWORD_RESET_URL');
$fromAddress = getenv('PASSWORD_RESET_FROM');
$urlParts = $resetUrl ? parse_url($resetUrl) : false;
if (!$urlParts || !filter_var($resetUrl, FILTER_VALIDATE_URL) ||
    ($urlParts['scheme'] ?? '') !== 'https' ||
    !filter_var($fromAddress, FILTER_VALIDATE_EMAIL)) {
    error_log("Password reset is unavailable: configure PASSWORD_RESET_URL and PASSWORD_RESET_FROM.");
    respond(false, "Password recovery is not configured. Please contact support.");
}

$s = $pdo->prepare("SELECT id FROM users WHERE email = ?");
$s->execute([$email]);
$user = $s->fetch();
$message = "If an account exists for this email, a reset link may arrive shortly. "
    . "If you do not receive one, contact support.";
if (!$user) { respond(true, $message); }

$userId = (int)$user['id'];
$recent = $pdo->prepare(
    "SELECT user_id FROM password_reset_tokens
     WHERE user_id = ? AND created_at > DATE_SUB(NOW(), INTERVAL 1 MINUTE)"
);
$recent->execute([$userId]);
if ($recent->fetch()) { respond(true, $message); }

$token = bin2hex(random_bytes(32));
$tokenHash = hash('sha256', $token);
$save = $pdo->prepare(
    "INSERT INTO password_reset_tokens (user_id, token_hash, expires_at, created_at)
     VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 1 HOUR), NOW())
     ON DUPLICATE KEY UPDATE token_hash = VALUES(token_hash),
         expires_at = VALUES(expires_at), created_at = NOW()"
);
$save->execute([$userId, $tokenHash]);

$separator = strpos($resetUrl, '?') === false ? '?' : '&';
$link = $resetUrl . $separator . http_build_query(['token' => $token]);
$subject = "Reset your Babies Heaven password";
$bodyText = "A password reset was requested for your Babies Heaven account.\n\n"
    . "Use this link within one hour to choose a new password:\n$link\n\n"
    . "If you did not request this, you can ignore this email.";
$headers = "From: Babies Heaven <$fromAddress>\r\n"
    . "Content-Type: text/plain; charset=UTF-8";

if (!mail($email, $subject, $bodyText, $headers)) {
    error_log("Password reset email could not be sent for user ID $userId.");
    $remove = $pdo->prepare(
        "DELETE FROM password_reset_tokens WHERE user_id = ? AND token_hash = ?"
    );
    $remove->execute([$userId, $tokenHash]);
    respond(true, $message);
}

respond(true, $message);

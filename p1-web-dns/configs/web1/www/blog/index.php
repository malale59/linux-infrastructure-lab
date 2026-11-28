<?php
$config = require __DIR__ . '/config.php';
$pdo = new PDO(
  "mysql:host={$config['db_host']};dbname={$config['db_name']};charset=utf8mb4",
  $config['db_user'],
  $config['db_pass'],
  [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
);
$pdo->exec("CREATE TABLE IF NOT EXISTS posts (id INT AUTO_INCREMENT PRIMARY KEY, title VARCHAR(255) NOT NULL, body TEXT NOT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
  $title = trim($_POST['title'] ?? '');
  $body = trim($_POST['body'] ?? '');
  if ($title !== '' && $body !== '') {
    $stmt = $pdo->prepare("INSERT INTO posts (title, body) VALUES (?, ?)");
    $stmt->execute([$title, $body]);
    header("Location: /");
    exit;
  }
}
$posts = $pdo->query("SELECT id, title, body, created_at FROM posts ORDER BY id DESC")->fetchAll();
?>
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>Blog - AngaSpace Lab</title></head>
<body>
  <h1>blog.angaspace.lan</h1>
  <p>Simple M6 blog app (PHP + MySQL).</p>
  <form method="post">
    <p><label>Title<br><input name="title" required maxlength="255"></label></p>
    <p><label>Body<br><textarea name="body" required rows="5" cols="60"></textarea></label></p>
    <button type="submit">Create post</button>
  </form>
  <hr>
  <h2>Posts</h2>
  <?php if (!$posts): ?><p>No posts yet.</p><?php endif; ?>
  <?php foreach ($posts as $p): ?>
    <article>
      <h3><?php echo htmlspecialchars($p['title'], ENT_QUOTES, 'UTF-8'); ?></h3>
      <p><small><?php echo htmlspecialchars($p['created_at'], ENT_QUOTES, 'UTF-8'); ?></small></p>
      <p><?php echo nl2br(htmlspecialchars($p['body'], ENT_QUOTES, 'UTF-8')); ?></p>
    </article>
  <?php endforeach; ?>
</body></html>
